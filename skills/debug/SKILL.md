---
name: debug
description: "Isolate, reproduce, and permanently fix bugs, crashes, race conditions, and logic flaws using 4-probe speculative triage — use when code fails or misbehaves (แก้บั๊ก, ล่าต้นตอ, Error, พัง)"
---

# Systematic Defect Isolation & Bug Eradication (`/debug`)

Isolate, trace, and permanently eradicate defects, race conditions, resource leaks, and boundary failures without resorting to temporary band-aid patches or assertion weakening.

## Reference Map
- `references/systematic-defect-investigation.md` — 4-phase scientific hypothesis & single-variable falsification
- `references/regression-pinning-protocol.md` — Fail-to-Pass (F2P) regression pinning & zero Pass-to-Pass (P2P) drift
- `references/telemetry-spans-and-breadcrumbs.md` — Tracing telemetry spans and failure breadcrumbs
- `references/postmortem-harness.md` — Epistemic reset & invariant pinning

---

## Step 0: Speculative Fan-Out (Parallel 4-Probe Triage)

Before linear line-by-line stepping, evaluate four orthogonal failure hypotheses simultaneously:
- **Probe A (Environment & Encoding):** Path separator mismatch (`\` vs `/`), missing env vars, file encoding (BOM, UTF-8 vs UTF-16LE NUL-bytes), or permission failures.
- **Probe B (Boundary & Null/Empty Shadowing):** `null`/`undefined`, missing keys, type coercion, off-by-one indexing, or truthy empty objects (`{}` / `{ total: 0 }`) masking fallbacks.
- **Probe C (Lifecycle & Concurrency):** Race conditions, unhandled async rejections, stale closures, unawaited I/O, or missing cleanup on teardown.
- **Probe D (Cache & Build Drift):** Stale build artifacts, lockfile desync, wrong interpreter/runtime path, or outdated cached state.

Prioritize the highest-probability probe ($P \ge 0.80$) at the exact seam where state diverges.

---

## Execution Protocol

1. **Isolate & Reproduce:** Establish a minimal, deterministic failing test or reproduction command before editing production code.
2. **Trace Execution (`systematic-debugging`):** Inspect actual inputs, intermediate state, and outputs across each component/process boundary to locate the exact point of divergence before proposing fixes.
3. **Identify Root Cause:** Explain the structural, logical, or data condition causing the defect.
4. **Apply Permanent Fix:** Fix the root cause cleanly at the source with the smallest complete diff.
5. **Verify & Pin Regression:** Run the reproduction test (now passing) plus surrounding regression tests and report verbatim output.

---

## Operating Rules

- Zero temporary workarounds: no blind `try/catch` swallowing, arbitrary `sleep` delays, or weakened test assertions.
- If a first fix attempt fails, perform an **Epistemic Reset** across Probes A–D before writing a second patch.
- Ground every claim in observed logs, code lines, and post-fix command execution output.
