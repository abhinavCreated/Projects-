# 📘 Math RAG Agent — Your Step-by-Step JEE Math Tutor

*An AI math tutor that explains JEE-level problems step by step, checks its own work, and learns from your feedback.*

---

## 🚀 Overview

This project is an AI tutor designed to behave like a **JEE mathematics professor**. Instead of just guessing an answer, it first checks that your question is about math, looks up similar solved problems in its built-in library, searches the web if it doesn't have a good match, and walks you through the solution step by step. It also lets you rate answers so it can keep getting better over time.

---

## ✨ Key Features

- **🔒 Topic Safety Checks (Input Guardrails):** Makes sure the tutor only answers academic math questions and blocks off-topic, irrelevant, or unsafe prompts before doing any work.
- **📚 Built-In Problem Library (Knowledge Base):** Stores math questions and worked solutions from the **JEEBench (Math)** dataset so the tutor can quickly find similar problems and learn from trusted examples.
- **🌐 Smart Web Search Backup:** If the tutor isn't confident it has a similar problem in its library, it automatically searches the web for relevant math explanations and turns them into a clear, readable answer.
- **🧠 Step-by-Step Tutor (GPT-4o):** Breaks down every problem like a teacher—using numbered steps, plain explanations, a clear boxed final answer, and source links when available. Settings are kept steady so answers stay consistent and reliable.
- **🛡️ Answer Double-Check (Output Guardrails):** Reviews every answer before you see it to reduce made-up mistakes, keep things focused on math, and filter out anything unwanted.
- **👍 Feedback Loop:** Lets students give answers a quick 👍 or 👎. All ratings are saved locally (`feedback.json` or a lightweight database), and helpful or corrected answers can be added back into the library so the tutor improves over time.
- **📊 Tested Accuracy:** Tried out on **50 random JEEBench math questions**, scoring **66% accuracy**, with full results saved to `benchmark/results.csv`.
- **🖥️ Simple Web App (Streamlit):** Clean multi-tab interface where you can ask questions, check sources, rate responses, browse the problem library, and run accuracy tests.

---

## 🏗️ How It's Organized

```text
Your Question
   → Safety Check (Is this a math question?)
   → Smart Router
       → Good match in library? → Pull similar problem
       → No good match?         → Search the web
   → Write Step-by-Step Answer
   → Final Double-Check (Keep it accurate & on-topic)
   → Your Feedback (👍 / 👎) → Save good answers back to the library
