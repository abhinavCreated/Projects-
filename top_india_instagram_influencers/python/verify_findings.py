"""Independent cross-check of the SQL analysis, using only the Python standard library.

It applies the same cleaning rules as sql/02_create_view.sql, runs the same data quality tests as
sql/03_data_quality_tests.sql, and prints every table used in the README (sql/04_analysis_queries.sql).
If your SQL Server results differ from this output, one of the two has a bug, so investigate before publishing.

Usage (from the project folder):
    python python/verify_findings.py
    python python/verify_findings.py --csv data/raw/instagram_data_india.csv
"""

from __future__ import annotations

import argparse
import csv
import sys
from decimal import Decimal
from pathlib import Path

DEFAULT_CSV = Path(__file__).resolve().parent.parent / "data" / "raw" / "instagram_data_india.csv"

# Assumptions inherited from the original project. They are placeholders, not facts.
CONVERSION_RATE = 0.02
PRODUCT_COST = 5.0
CAMPAIGN_COST_PLACEMENT = 50_000.0
CAMPAIGN_COST_PER_POST = 5_000.0
POSTS_IN_SERIES = 11
CAMPAIGN_COST_CONTRACT = 130_000.0

# Accounts of people who have passed away. Kept in the findings, excluded from campaign scenarios.
NOT_CAMPAIGN_CANDIDATES = {"sidhu_moosewala", "sushantsinghrajput"}


def millions_to_int(text: str) -> int:
    """'267.1M' -> 267100000 (same as CAST(REPLACE(x,'M','') AS DECIMAL(10,2)) * 1000000)."""
    assert text.endswith("M"), f"unexpected unit in {text!r}"
    return int(Decimal(text[:-1]) * 1_000_000)


def clean(row: dict) -> dict:
    """Mirror of the SQL view: split 'Name @handle', convert text numbers."""
    raw = row["NAME"]
    at = raw.find("@")  # SQL CHARINDEX is 1-based, so CHARINDEX > 1 here means find() > 0
    handle = raw[at + 1 :]
    name = raw[:at].strip() if at > 0 else handle
    return {
        "influencer_name": name,
        "instagram_handle": handle,
        "total_followers": millions_to_int(row["FOLLOWERS"]),
        "engagement_rate_pct": float(Decimal(row["ER"].rstrip("%"))),
        "potential_reach": millions_to_int(row["POTENTIAL REACH"]),
        "topic_of_influence": row["TOPIC OF INFLUENCE"],
    }


def load(path: Path) -> tuple[list[dict], list[dict]]:
    with path.open(encoding="utf-8", newline="") as fh:
        raw_rows = list(csv.DictReader(fh))
    return raw_rows, [clean(r) for r in raw_rows]


def engagements(r: dict) -> float:
    """Estimated engagements per post = followers x engagement rate."""
    return r["total_followers"] * r["engagement_rate_pct"] / 100


def table(headers: list[str], rows: list[list]) -> str:
    out = ["| " + " | ".join(headers) + " |", "|" + "|".join("---" for _ in headers) + "|"]
    out += ["| " + " | ".join(str(c) for c in row) + " |" for row in rows]
    return "\n".join(out)


def run_tests(raw_rows: list[dict], rows: list[dict]) -> None:
    names = [r["influencer_name"] for r in rows]
    handles = [r["instagram_handle"] for r in rows]
    checks = [
        ("Row count is 100", len(rows) == 100),
        ("Column count is 6", len(rows[0]) == 6),
        ("No blank influencer names", all(n.strip() for n in names)),
        ("No blank handles", all(h.strip() for h in handles)),
        ("No duplicate influencer names", len(set(names)) == len(names)),
        ("No duplicate handles", len(set(handles)) == len(handles)),
        ("All followers are given in millions (suffix M)", all(r["FOLLOWERS"].endswith("M") for r in raw_rows)),
        ("All engagement rates end in %", all(r["ER"].endswith("%") for r in raw_rows)),
        ("All followers are positive", all(r["total_followers"] > 0 for r in rows)),
        ("All engagement rates are between 0 and 100", all(0 <= r["engagement_rate_pct"] <= 100 for r in rows)),
    ]
    print("## Data quality tests\n")
    for label, ok in checks:
        print(f"- {'PASS' if ok else 'FAIL'}: {label}")
    print()


def pick(rows: list[dict], key, n: int, reverse: bool = True) -> list[dict]:
    """Sort with the same tie-break as the SQL (value, then name)."""
    return sorted(rows, key=lambda r: ((-key(r) if reverse else key(r)), r["influencer_name"]))[:n]


def findings(rows: list[dict]) -> dict:
    out = {}
    out["q1"] = pick(rows, lambda r: r["total_followers"], 10)
    out["q2"] = pick(rows, lambda r: r["engagement_rate_pct"], 3)
    out["q3"] = pick(rows, engagements, 3)
    top10 = out["q1"]
    out["q4"] = pick(top10, lambda r: r["engagement_rate_pct"], 3, reverse=False)

    def band(r):
        f = r["total_followers"]
        if f >= 60_000_000:
            return "4. 60M and above"
        if f >= 30_000_000:
            return "3. 30M to 60M"
        if f >= 15_000_000:
            return "2. 15M to 30M"
        return "1. Under 15M"

    bands: dict[str, list[float]] = {}
    for r in rows:
        bands.setdefault(band(r), []).append(r["engagement_rate_pct"])
    out["q5"] = sorted((b, len(v), sum(v) / len(v)) for b, v in bands.items())

    eligible = [r for r in rows if r["instagram_handle"] not in NOT_CAMPAIGN_CANDIDATES]
    out["scenario_a"] = pick(rows, lambda r: r["total_followers"], 3)
    out["scenario_b"] = pick(eligible, lambda r: r["engagement_rate_pct"], 3)
    out["scenario_c"] = pick(eligible, engagements, 3)
    return out


def roi(r: dict, cost: float) -> tuple[float, float, float]:
    units = r["potential_reach"] * CONVERSION_RATE
    revenue = units * PRODUCT_COST
    return units, revenue, revenue - cost


def print_findings(rows: list[dict]) -> None:
    f = findings(rows)
    m = lambda v: f"{v / 1e6:.1f}"

    print("## Q1. Top 10 by followers\n")
    print(table(["Rank", "Influencer", "Handle", "Followers (M)"],
                [[i, r["influencer_name"], "@" + r["instagram_handle"], m(r["total_followers"])]
                 for i, r in enumerate(f["q1"], 1)]), "\n")

    print("## Q2. Top 3 by engagement rate\n")
    print(table(["Rank", "Influencer", "Handle", "Engagement rate (%)", "Followers (M)"],
                [[i, r["influencer_name"], "@" + r["instagram_handle"], f"{r['engagement_rate_pct']:.2f}",
                  m(r["total_followers"])] for i, r in enumerate(f["q2"], 1)]), "\n")

    print("## Q3. Top 3 by estimated engagements per post\n")
    print(table(["Rank", "Influencer", "Handle", "Est. engagements per post (M)", "Followers (M)", "Engagement rate (%)"],
                [[i, r["influencer_name"], "@" + r["instagram_handle"], f"{engagements(r) / 1e6:.2f}",
                  m(r["total_followers"]), f"{r['engagement_rate_pct']:.2f}"] for i, r in enumerate(f["q3"], 1)]), "\n")

    print("## Q4. Lowest engagement rate among the 10 most-followed\n")
    print(table(["Influencer", "Handle", "Followers (M)", "Engagement rate (%)"],
                [[r["influencer_name"], "@" + r["instagram_handle"], m(r["total_followers"]),
                  f"{r['engagement_rate_pct']:.2f}"] for r in f["q4"]]), "\n")

    print("## Q5. Engagement rate by follower band\n")
    print(table(["Follower band", "Influencers", "Average engagement rate (%)"],
                [[b, n, f"{avg:.2f}"] for b, n, avg in f["q5"]]), "\n")

    print("## Validation: campaign scenarios (assumption-based)\n")
    for title, key, cost, label in [
        ("A. Product placement, one-off fee $50,000 (top 3 by followers)", "scenario_a", CAMPAIGN_COST_PLACEMENT, "post"),
        ("B. Sponsored series, 11 posts at $5,000 each = $55,000 (top 3 eligible by engagement rate)", "scenario_b",
         CAMPAIGN_COST_PER_POST * POSTS_IN_SERIES, "post"),
        ("C. Influencer contract, 3 months at $130,000 (top 3 eligible by estimated engagements per post)", "scenario_c",
         CAMPAIGN_COST_CONTRACT, "post"),
    ]:
        print(f"### {title}\n")
        trows = []
        for r in sorted(f[key], key=lambda r: -roi(r, cost)[2]):
            units, revenue, net = roi(r, cost)
            trows.append([r["influencer_name"], "@" + r["instagram_handle"], f"{r['potential_reach'] / 1e6:.1f}M",
                          f"{units:,.0f}", f"${revenue:,.0f}", f"${net:,.0f}"])
        print(table(["Influencer", "Handle", "Potential reach", "Units sold", "Revenue", "Net profit"], trows), "\n")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--csv", type=Path, default=DEFAULT_CSV)
    args = ap.parse_args()

    raw_rows, rows = load(args.csv)
    run_tests(raw_rows, rows)
    print_findings(rows)
    return 0


if __name__ == "__main__":
    sys.exit(main())
