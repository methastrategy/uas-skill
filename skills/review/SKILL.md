---
name: review
description: "Comprehensive QA/QC audit across logic integrity, OWASP security, SAST taint paths, UI accessibility, and architectural health — use before merging or releasing code (ตรวจรับงาน QA/QC, ความปลอดภัย, รีวิวโค้ด)"
---

# Unified QA, Security & Architecture Review (`/review`)

Execute a comprehensive, evidence-backed inspection across correctness, security compliance, UI accessibility, and architectural integrity before merging or releasing.

---

## Operational Modes

| Mode | Trigger | Behavior |
| :--- | :--- | :--- |
| **Comprehensive QA (Default)** | `/review` | 4-dimensional audit: Logic, OWASP Security, UI Accessibility, Architecture |
| **Unified Deep Audit** | `/review --audit` | Combines 4-dimensional QA with `/analyze` root-cause & dependency teardown |

---

## Reference Map

- `references/adversarial-code-review.md` — Adversarial reviewer mindset & 5-vector attack checklist
- `references/adversarial-pr-smells.md` — PR smell detection, anti-mock drills, concurrency yield points
- `references/web-security-owasp.md` — OWASP Top 10, WSTG v4.2, JWT, IDOR/BOLA
- `references/ast-taint-sast-rules.md` — Source-to-sink SAST taint rules
- `references/entropy-secret-scanning.md` — Secret & high-entropy credential scanning
- `references/compliance-scorecard.md` — Deterministic grep verification & accessible auth rules
- `references/ui-review.md` — Contrast ratios, typography & spacing audit
- `references/frontend-checklist.md` — Core Web Vitals, responsive layout & meta tags
- `references/e2e-playwright-testing.md` — Resilient E2E Playwright inspection
- `references/architectural-scan.md` — Shallow modules & visual diff reporting
- `references/HTML-REPORT.md` — Interactive HTML audit report template
- `references/claimed-remediation-verification.md` — Empirical re-verification of claimed fixes

---

## 4-Dimensional Audit Protocol

### 1. Logic & Defect Integrity
- **Risk-First Diff & 1-Axis Variant Sweep:** Classify PRs/diffs by security and invariant impact rather than line count (changes to auth, crypto, external calls, or validation removal are `HIGH` risk regardless of size); inspect `git blame`/history for regressions and count transitive callers. Whenever a real defect is confirmed, sweep the codebase across one abstraction axis at a time to locate sibling variants of the same root cause.
- Inspect off-by-one boundaries, `null`/`undefined` handling, empty-object shadowing, and unhandled edge cases.
- Check concurrency hazards, race conditions, stale state, and resource/listener leaks.
- Reject silent `catch` blocks that swallow errors without logging or surfacing recovery state.
- **Anti-Mock & Assertion Integrity:** Verify no test assertions were weakened and no hollow mocks mask failing production seams.
- **Dual-Implementation Oracle:** For complex math/transforms, verify outputs against a simple reference oracle within tolerance $\le \epsilon$; preserve unrelated structured config blocks byte-for-byte.

### 2. Security, Taint Analysis & Privacy Compliance
- Check OWASP Top 10 vectors: SQL/NoSQL injection, XSS, CSRF, SSRF, path traversal, unsafe deserialization.
- **Sharp-Edges & Zero-Default Audit:** Flag API or config designs where untrusted inputs select algorithms/modes or zero/empty/null defaults (`timeout=0`, `lifetime=0`, `key=""`, `rejectUnauthorized=false`) silently disable protection instead of failing closed.
- **Deterministic Scan:** Check for dangerous sinks (`eval`, `pickle.loads`, `rejectUnauthorized: false`, `verify=False`, raw string SQL interpolation).
- **Source-to-Sink Taint:** Ensure every untrusted input passes validation/sanitization before reaching DB, shell, filesystem, or DOM sinks.
- **Access Control, Secrets & Supply-Chain Epistemics:** Verify IDOR/BOLA ownership checks on every resource route, strict CORS, and zero secrets/PII leaked into client bundles, logs, or commits. For dependency/supply-chain audits, separate `assessed-clean`, `assessed-flagged`, and `unassessable-with-reason` (never report an unmeasured check as clean).

### 3. UI/UX, Accessibility & Accessible Auth
- Verify WCAG contrast (`>= 4.5:1` normal text, `>= 3:1` large text; aim for AAA `>= 7:1` where feasible), responsive breakpoints, `>= 44px` touch targets, and keyboard navigation.
- **Accessible Auth (WCAG 2.2 §3.3.8):** Never block password/OTP paste (`onpaste="return false"`); include proper `autocomplete` attributes (`username`, `current-password`, `new-password`, `one-time-code`).
- Check complete surface states: Loading, Error, Empty, and Disabled.

### 4. Architectural Health
- Flag shallow modules, circular dependencies, leaky abstractions, and unnecessary third-party bloat (`ponytail-review`).
- **Destructive Boundary Guard (`careful`/`guard`):** Verify irreversible operations (deletions, schema drops, force pushes, external writes) require explicit confirmation or dry-run gates.
- Verify release-blocking compliance artifacts (manifests, permissions, environment config separation) before shipping.

---

## Output & Post-Flight Reflection

1. **False-Positive Elimination & Refutation Gate:** Before reporting `Critical` or `High` findings, restate the exact claim, root cause, trigger, and privilege boundary; trace the complete path including upstream callers/validators; attempt active refutation; and label each finding `TRUE POSITIVE`, `FALSE POSITIVE`, or `UNDECIDABLE` (attach exact searched patterns whenever claiming a check is `absent`).
2. Present confirmed findings ranked by severity (**Critical / Warning / Improvement**) with exact `file:line` references, empirical command output, and concrete fix diffs.
3. **Receiving Review Feedback (`receiving-code-review`):** Treat external/reviewer suggestions technically rather than performatively — verify claims against live code and tests before accepting or pushing back with evidence.
4. When a non-obvious defect pattern is confirmed, distill the lesson as a Fact Tuple into `KNOWLEDGE_REGISTRY.md`.
