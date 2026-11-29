---
name: jev
description: "High-velocity System 1 decision triaging, calibrated confidence gating, speculative fan-out, and 6-vector pre-flight bug radar — use for fast risk assessment or dispatch (ตัดสินใจเร็ว, คัดกรองความเสี่ยง, ตรวจบั๊กด่วน)"
---

# High-Velocity Decision Triaging & Execution Gating (`/jev`)

Replace slow, ambiguous reasoning loops with atomic, typed engineering judgments (`Choice`, `Score`, `Noul`), parallel hypothesis probing, and calibrated confidence gating.

## Reference Map
- `references/local-kev-runner.md` — Optional offline local System 1 runner (`jaredpalmer/kev` on port 8009)
- `references/six-vector-bug-radar.md` — 6-Vector Pre-Flight Bug Radar & closed-loop repair protocol
- `references/swarm-dispatch.md` — 3-tier cognitive budget routing & scope manifests for parallel subagents

---

## 1. Cognitive Partitioning (System 1 vs System 2)

| Dimension | System 1 (`/jev` Fast Triaging) | System 2 (`/analyze` / `/architect`) |
| :--- | :--- | :--- |
| **Use For** | Routing, safety gating, triage, pre-flight bug scan | Novel architecture, elusive root causes, migrations |
| **Output** | Typed primitives (`Choice`, `Score`, `Noul`) | Deep trade-off matrices, ADRs, system blueprints |
| **Cost** | Minimal latency & token overhead | High deliberation depth |

Never spend System 2 cycles on decisions resolvable by an atomic System 1 check.

---

## 2. Three Cognitive Primitives

1. **`Choice` (Mutually Exclusive Routing):** Pick one bounded action (e.g., `[REPAIR_INLINE | EXTRACT_MODULE | REVERT_CHANGE | REQUEST_CLARIFICATION]`) with confidence $P \in [0, 1]$.
2. **`Score` (0–3 Ordinal Rubric):**
   - **Blast Radius:** `0` (Isolated) -> `3` (Critical shared data/infra)
   - **Cognitive Complexity:** `0` (Trivial one-liner) -> `3` (Interdependent cross-module logic)
   - **Reversibility:** `0` (Instant revert) -> `3` (Irreversible state/data mutation)
3. **`Noul` (Calibrated Boolean Proposition):** True/False assertion with probability $P \in [0.0, 1.0]$ (e.g., `is_root_cause_isolated: P=0.95`, `introduces_regression: P=0.05`).

---

## 3. Speculative Fan-Out & Confidence-Gated Matrix

1. **Freeze Live State:** Capture the exact error, diff, or filesystem probe.
2. **Parallel 4-Probe Fan-Out:** Evaluate orthogonal failure vectors simultaneously (Environment/Path, Boundary/Nil, Concurrency/Lifecycle, Cache/Drift).
3. **Gate Execution ($R \cdot B \cdot E \cdot A \cdot S$):**
   - `FAST_PATH_EXECUTE`: Confidence $> 0.85$ **AND** Blast Radius $\le 1$ -> Execute immediately.
   - `SYSTEM_2_DELIBERATE`: Confidence $< 0.85$ with moderate uncertainty -> Escalate to `/analyze` or `/architect`.
   - `ESCALATE_TO_USER`: Blast Radius $\ge 2$ with destructive/data-loss/credential risk -> Stop and request explicit confirmation.

---

## 4. 6-Vector Pre-Flight Bug Radar

Before running heavy integration suites or finishing code changes, scan across 6 risk dimensions (`references/six-vector-bug-radar.md`):
- `bug_logic_edge`, `bug_null_exception`, `bug_memory_resource`, `bug_concurrency_race`, `bug_security`, `bug_regression`
- If rated `CRITICAL_FIX_REQUIRED` (Severity $\ge 1.50$ or flagged suspect locations), repair in place and re-scan until `APPROVED (clean)` before running final verification.
