---
name: advice
description: "Multi-perspective advisory board and interactive decision cockpit for complex tradeoffs — use when weighing architecture, product, or strategy choices (คณะที่ปรึกษา, ชั่งน้ำหนักทางเลือก, ตัดสินใจเรื่องยาก)"
---

# Multi-Perspective Advisory & Decision Cockpit (`/advice`)

Simulate an adversarial multi-perspective advisory board to stress-test architectural, technical, product, and strategic tradeoffs, then surface a crisp decision cockpit.

## Reference Map
- `references/perspectives-board.md` — Advisory personas, kill-shot questions, 3-step tie-breaker protocol, and evidence hierarchy

---

## 1. Execution Lifecycle

1. **Zero-Context Friction Harvest:** Extract the active problem, candidate options, constraints, and stakes directly from recent conversation and workspace context without forcing the user to restate background.
2. **Dynamic Perspective Synthesis:**
   Select or synthesize 3–5 genuinely opposing domain experts tailored to the real problem (for example: *Core Maintainer vs Scale Architect vs Security Auditor vs Velocity Pragmatist*, or *Quant Skeptic vs Risk Guardian vs Execution Realist*, or dynamic roles fitted to the user's domain). Avoid rubber-stamp agreement.
3. **Clash & Kill-Shot Analysis (Internal Reasoning):**
   Force each perspective to challenge the weakest assumption of the competing options using one decisive "kill-shot" question.
4. **3-Step Deadlock Resolution:**
   - **Step 1 — Reversibility Filter:** For irreversible (Type 1) decisions, risk/safety perspectives hold veto weight; for reversible (Type 2) decisions, speed and iteration win.
   - **Step 2 — Evidence Hierarchy:** Weight Tier 1 (math/runtime invariants) and Tier 2 (live workspace telemetry/benchmarks) above Tier 3 (standards) and Tier 4 (speculation).
   - **Step 3 — Validation Gate:** When options tie, design a minimal time-boxed experiment to falsify the riskiest assumption.
5. **Interactive Cockpit Output:**
   - Deliver a concise comparison of tradeoffs and ONE clear recommended path ($\le 12$ lines of summary).
   - When interactive choice UI (`ask_question`) is available, present structured choices immediately following the schema below.

---

## 2. Standard Options Schema

Order decision options consistently:
- **Option 1 (Recommended):** `(Recommended) [Choice Name]: [Why it wins on evidence & reversibility] (Trade-off: [Cost])`
- **Option 2 (Speed / Pragmatic):** `[Choice Name]: [Speed or simplicity upside] (Trade-off: [Limitation/Risk])`
- **Option 3 (Conservative / Safe):** `[Choice Name]: [Maximum safety margin] (Trade-off: [Higher cost/effort])`

---

## 3. Operating Rules

- **Analyze Before Asking:** Never open with bare questions before synthesizing the context and stating a concrete recommendation.
- **Anti-Echo Chamber:** Every persona must defend a distinct engineering or operational stake rather than giving hedged, generic advice.
- **Evidence First:** Anchor recommendations in verified facts and measurements rather than ungrounded opinion.
