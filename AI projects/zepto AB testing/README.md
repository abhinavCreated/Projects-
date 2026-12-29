# Raising Basket Value Without Losing the Order
**A Simulated Checkout A/B Test & Product Case Study for Quick Commerce**  
*Dec 9, 2026 · @abhinavCreated* : Abhinav Kotar

> **Disclaimer:** All behavioral and funnel data in this project is synthetically generated (`seed = 2026`) for an independent product analytics portfolio project. It uses no proprietary Zepto data and makes no claims about Zepto's internal funnel. Publicly reported industry metrics are cited solely to motivate the experiment.

---

## Executive Summary

* **Pre-Registered Verdict:** **Iterate — Do Not Ship.**
* **Headline Result (All Users / ITT):** Across all 186,000 randomized checkout sessions, Net Order Value Per Session (NOVPS) rose **+₹0.49 (+0.18%)** with a 95% bootstrap confidence interval of **[−₹2.61, +₹3.52]**, failing the primary check against a 1.5% Minimum Detectable Effect (MDE).
* **Root Cause (Power Dilution):** Only **17.6%** of checkout starters (non-members with carts under ₹199) were eligible to see the nudge. Among eligible users, conversion rose **+3.88pp** and NOVPS jumped **+₹15.15 (+16.8%)**, but the 82.4% unexposed majority diluted the all-user lift to ~1.0%—below our 1.5% detection threshold.
* **Guardrails:** Conversion non-inferiority (**+0.67pp**, lower bound **+0.23pp** > −1pp), payment failure rate (**−0.02pp**), and 7-day repeat rate (**−0.22pp**) all passed.
* **Next Step:** Re-run the test with **eligible users as the pre-registered primary population** (~6,400 users per arm to detect a 5% lift), introduce a softer nudge arm for carts under ₹99, and replace NOVPS with **Contribution Margin Per Session** to account for ₹30 delivery-fee cannibalization.

---

## 1. Business Context & Product Tension

Quick-commerce platforms in India face a structural unit-economics challenge around basket size:

* **Stagnant Basket Size:** Zepto reported an average order value (AOV) of **₹387** in FY26 (the year to March 2026), compared to **₹665–₹669** for Blinkit (Inc42). Its IPO filing implies **~₹387.7** per order, a figure that *"has remained broadly unchanged over three years"* (BrokerChooser).
* **The Threshold Gap:** Delivery on Zepto is free above **₹99**, with a flat **₹30** fee below that and no handling, rain, surge, or small-cart fees (BW Retail World). DAM Capital notes Zepto's net order value sits **26% below Blinkit** and **23% below Instamart**, linking it to the low free-delivery threshold and flagging a move from **₹99 to ₹199** as a key lever to watch (Business Today).

**The Product Tension:** Raising the free-delivery threshold to ₹199 increases potential order value, but confronting a shopper with an unexpected ₹30 fee at checkout risks cart abandonment. **Checkout is where basket value and conversion pull against each other.**

> **Core Question:** *If the free-delivery threshold were ₹199, would showing a dynamic progress nudge at checkout raise net order value per session without costing orders?*

*(Methodological Note: The ₹199 threshold is a hypothetical scenario used to stress-test checkout UX—not a Zepto roadmap claim. At today's ₹99 threshold, only **2.5%** of simulated checkouts ever incur a delivery fee, making an experiment underpowered at realistic traffic levels.)*

---

## 2. Experiment Design & Instrumentation

All behavioral assumptions, sample sizes, and ship/iterate/kill rules were fixed prior to running the simulation.

### Variant Architecture & Checkout Wireframes
Users are randomized 50/50 on their first checkout in the test window, running for **14 days** (2 full weeks, rounded up from 9.3 days at 20,000 daily new checkout users) to capture weekday and weekend shopping behavior.

| Dimension | Control (`C1`) | Treatment (`T1–T4`) |
| :--- | :--- | :--- |
| **Checkout UI** | Displays flat ₹30 delivery fee when cart `< ₹199` | Same screen, plus dashed progress nudge (*"Add ₹X more for FREE delivery"*) and 1-tap add-on chips/sheet |
| **Eligibility Rule** | No one sees the nudge | Non-members with initial cart `< ₹199` (members never pay delivery fees) |

![Checkout Nudge A/B Test Wireframes](assets/checkout_nudge_wireframes.jpg)

#### User Flow Breakdown (Wireframe Reference)
* **Control (`C1` — Cart ₹149):** Shopper enters checkout with a ₹149 cart, sees the `₹30` delivery fee (`To pay: ₹179`), and proceeds directly to `Pay ₹179` (`checkout_started → address_completed → payment_initiated → order_confirmed`).
* **Treatment Entry (`T1` — Nudge Viewed, Cart ₹149):** Eligible non-member sees the dashed blue nudge card (`Add ₹50 more for FREE delivery` · *"₹149 of ₹199 · saves the ₹30 delivery fee"*) with quick-add chips (`Bananas +₹56`, `Eggs +₹60`, `Curd +₹35`), firing `nudge_viewed`.
* **Treatment Add-On Sheet (`T2` — Add-On Selection):** Tapping the nudge opens a bottom sheet displaying high-frequency staples (`Bananas ₹56`, `Eggs ₹60`, `Curd ₹35`, `Paneer ₹90`, `Coriander ₹25`) with one-tap `Add` buttons (`nudge_addon_added`).
* **Treatment Unlocked (`T3` — Free Delivery Unlocked, Cart ₹205):** Adding Bananas pushes the item total to `₹205`, crossing the ₹199 threshold. The ₹30 fee strikes through (`₹0`), keeping total payable at `₹205` (`₹26` extra GMV for `₹0` extra out-of-pocket spend after the ₹30 fee waiver).
* **Treatment Unexposed (`T4` — Cart ₹249 ≥ ₹199):** Shoppers entering checkout at or above ₹199 receive free delivery automatically and never see the nudge.

### Metric Hierarchy & Pre-Registered Decision Rule
| Role | Metric | Definition | Ship Threshold |
| :--- | :--- | :--- | :--- |
| **Primary** | Net Order Value Per Session (NOVPS) | `(Item Value + Delivery Fee)` for confirmed orders; `₹0` otherwise | 95% bootstrap CI excludes `0` (powered for 1.5% MDE) |
| **Co-Primary** | Checkout Conversion | `order_confirmed / checkout_started` | Non-inferior: 95% CI lower bound `> -1.0pp` |
| **Guardrail** | Payment Failure Rate | `payment_failed / payment_initiated` | Upper bound `< +0.5pp` |
| **Guardrail** | 7-Day Repeat Rate | Users ordering again within 7 days / confirmed buyers | Lower bound `> -1.0pp` |
| **Durability** | Week-2 NOVPS Lift | Treatment vs. Control NOVPS in Days 8–14 | Point estimate `> ₹0` (rules out pure novelty) |
| **Diagnostic** | Fee Revenue Per Session | Delivery fees collected per checkout started | Quantifies ₹30 fee revenue traded away via top-ups |

* **Ship (Staged Rollout):** All 5 checks pass (`5% → 25% → 100%`).
* **Kill:** Conversion non-inferiority fails.
* **Iterate:** Conversion holds, but primary lift or another check fails.

### Event Tracking Schema (`funnel_queries.sql`)
Seven events instrument the checkout funnel, logging payment failures separately from voluntary abandonment so technical errors never distort UX drop-off:

| Event | Fires When | Analytical Purpose |
| :--- | :--- | :--- |
| `checkout_started` | Shopper opens checkout | Denominator for all funnel rates |
| `nudge_viewed` | *(Treatment only)* Nudge card renders (`T1`) | Isolates true exposure and the eligible population |
| `nudge_addon_added` | *(Treatment only)* One-tap add-on is tapped (`T2`) | Measures top-up rate and delivery-fee revenue given up |
| `address_completed` | Delivery address is confirmed | Measures address-step UI clutter drop-off |
| `payment_initiated` | Shopper taps `Pay` | Captures ₹30 fee-shock abandonment prior to gateway handoff |
| `payment_failed` | Gateway/UPI/card attempt fails | Payment failure guardrail |
| `order_confirmed` | Order is successfully placed | Conversion and Net Order Value attribution |

*Payload metadata on every event:* `user_id`, `variant`, `day`, `cart_value`, `cart_band`, `payment_mode`, `device`, and `is_new`. Without `nudge_viewed`, the eligible population cannot be separated from unexposed shoppers—the exact cut that explains the headline result.

---

## 3. Results & Statistical Verification

### Randomization & Trust Checks
* **Sample Ratio Mismatch (SRM):** Control `93,302` vs. Treatment `92,698` users (`χ² p = 0.161`, well above the `p < 0.001` alert threshold).
* **Covariate Balance:** Baseline cart value (`p = 0.116`) and eligibility share (`p = 0.375`) balanced cleanly. New-user share showed minor variance (`p = 0.015`), acceptable across three simultaneous checks.

### Primary & Guardrail Outcomes (All Users — Intention-to-Treat)
| Check | Control | Treatment | Difference (95% CI) | Result |
| :--- | :---: | :---: | :---: | :---: |
| **Conversion** | 62.85% | 63.51% | **+0.67pp** (+0.23 to +1.11) | **Pass:** non-inferior |
| **NOVPS (Primary)** | ₹272.62 | ₹273.11 | **+₹0.49 / +0.18%** (bootstrap −2.61 to +3.52) | **Fail:** interval includes zero |
| **Payment Failure Rate** | 7.66% | 7.63% | **−0.02pp** (−0.32 to +0.27) | **Pass** |
| **7-Day Repeat Rate** | 64.72% | 64.50% | **−0.22pp** (−0.77 to +0.33) | **Pass** |
| **Week-2 NOVPS Lift** | — | — | **−₹1.79** (−5.87 to +2.29) | **Fail:** not positive |

![Checkout Funnel by Arm](assets/funnel_by_variant.png)

### Revenue Decomposition (Fee Cannibalization)
When shoppers top up to reach ₹199, they avoid paying the ₹30 delivery fee—trading fee income for higher item GMV:
* **Item Value Per Session:** `+₹1.26` (`₹269.87 → ₹271.13`)
* **Delivery-Fee Revenue Per Session:** `−₹0.77` (`₹2.75 → ₹1.98`)
* **Net Order Value Per Session:** `+₹0.49` (`₹272.62 → ₹273.11`)

*(Note: Gross product margin and last-mile delivery cost are not modeled in this simulation.)*

---

## 4. Segment Analysis & Dilution Diagnosis

Seven pre-specified cuts were evaluated. To control false-positive risk across multiple comparisons, NOVPS p-values were adjusted using the **Holm-Bonferroni** method.

| Segment | Users | Conversion Diff (95% CI) | NOVPS Diff (95% CI) | Holm-Adjusted *p* |
| :--- | :---: | :---: | :---: | :---: |
| **Cart ₹99–₹198 (Near Threshold)** | 33,076 | **+4.27pp** (+3.20 to +5.34) | **+₹14.52** (+12.47 to +16.56) | **< 0.001** |
| **Cart Under ₹99 (Far Threshold)** | 5,527 | **−2.07pp** (−4.70 to +0.56) | **+₹5.14** (+1.94 to +8.34) | **0.010** |
| **Cart ₹199+ (Unexposed)** | 147,397 | −0.07pp (−0.55 to +0.42) | −₹3.46 (−6.92 to +0.00) | 0.251 |
| **New Users** | 56,128 | +0.21pp (−0.61 to +1.03) | −₹3.27 (−8.44 to +1.89) | 0.857 |
| **Returning Users** | 129,872 | +0.80pp (+0.28 to +1.31) | +₹1.81 (−1.67 to +5.29) | 0.925 |
| **Android** | 152,529 | +0.59pp (+0.11 to +1.08) | +₹0.36 (−2.84 to +3.56) | 1.000 |
| **iOS** | 33,471 | +1.02pp (−0.02 to +2.05) | +₹1.06 (−5.69 to +7.81) | 1.000 |

![Primary-Metric Lift by Segment](assets/segment_lift.png)

* **Noise Filtering:** The `₹199+` segment reads `−₹3.46`, but those shoppers never see the nudge—confirming it as random noise (`Holm p = 0.251`).
* **Threshold Gap Friction (`< ₹99`):** Shoppers starting below ₹99 gain basket value (`+₹5.14`) but show a **−2.07pp** conversion point-estimate drop (`−4.70 to +0.56`), suggesting that asking a `< ₹99` cart to jump to ₹199 feels too pushy.

### Why the Primary Metric Did Not Move (Post-Hoc Diagnosis)
Because eligibility (`cart < ₹199` and non-member) is determined **before** treatment assignment, comparing eligible users across arms remains a valid, unconfounded comparison:

| Population | Share of Users | NOVPS Lift | 95% Interval | Conversion Lift |
| :--- | :---: | :---: | :---: | :---: |
| **All Users (Pre-Registered ITT)** | 100.0% | +₹0.49 (+0.18%) | −₹2.40 to +₹3.38 | +0.67pp (+0.23 to +1.11) |
| **Eligible Users Only** | 17.6% | **+₹15.15 (+16.8%)** | **+₹13.09 to +₹17.21** | **+3.88pp (+2.80 to +4.96)** |
| **Expected All-User Lift** | 100.0% | ~+₹2.67 (~+1.0%) | — | — |

1. **Power Dilution:** The experiment was powered to detect a **1.5%** lift across all users. An eligible-user lift of **+16.8%** across **17.6%** of traffic translates to **~+1.0%** overall—sitting below our MDE. The observed `+0.18%` is consistent with that diluted signal, and the Week-2 check failed on the same wide all-user interval (`−₹5.87 to +₹2.29`).
2. **Durability Holds Where Exposed:** Inside the eligible slice, NOVPS lift was **+17.4%** in Week 1 and **+16.3%** in Week 2, arguing against a pure novelty decay.
3. **Core Design Lesson:** *Always power an experiment on the population the intervention can actually affect.*

---

## 5. Recommendation & Iteration Plan

**Decision: Iterate — do not ship as designed.** Re-run the experiment targeting the exposed population:

1. **Pre-Register on Eligible Users Only:** Randomize at `checkout_started` exclusively for non-members with carts below the ₹199 threshold. **~6,400 eligible users per arm** detects a **5% lift** (~3.6 days of traffic); run for **14 days** (2 full weeks) to capture weekday/weekend cycles.
2. **Test a Softer Nudge Arm for Carts Under ₹99:** Separate `< ₹99` carts into a dedicated treatment arm with lower-friction messaging or smaller milestone increments to prevent the `−2.07pp` conversion drop.
3. **Switch Primary Metric to Contribution Margin Per Session:** Evaluate `Product Margin − Delivery Cost + Fee Revenue` so ₹30 fee waivers are measured on true unit economics rather than top-line order value.
4. **Staged Rollout Guardrails:** If the V2 re-test passes, roll out `5% → 25% → 100%` while monitoring payment failures, order cancellations, customer support contacts, and 30-day retention.

---

## 6. Limitations & Reproducibility

### Limitations
* **Simulated Baselines:** Every behavioral rate is an explicit assumption fixed in Section 3 of the notebook before the first run—not observed Zepto telemetry.
* **Single-Session Scope:** Each simulated user contributes one first checkout; repeat-exposure learning and multi-session fatigue are not modeled.
* **Operational & Downstream Guardrails:** Rider supply, dark-store slot load, cancellations, support contacts, and 30-day retention are omitted and would be mandatory guardrails in production.
* **Post-Hoc Framing:** Eligible-user and cart-band cuts are exploratory diagnoses that motivate the V2 re-test rather than overturning the pre-registered ITT verdict.

### How to Reproduce
```text
├── README.md                              # Experimentation readout & product case study
├── Zepto_Checkout_Nudge_AB_Test.ipynb     # Simulation engine, power analysis, SQL runner & statistical tests
├── funnel_queries.sql                     # Parameterized SQLite queries for funnel & cohort analysis
└── media/
    ├── wireframes.jpg      # Low-fidelity Control vs. Treatment checkout flows
    └── segment_lift.png                   # Exported Holm-adjusted segment forest plot (Notebook Section 11)
