---
name: test
description: "Design and run unit, integration, characterization (inputs.jsonl), and E2E browser tests with strict anti-mock invariants — use when adding tests, locking legacy behavior, or verifying regressions (สร้างเทสต์, ทดสอบระบบ, TDD, E2E)"
---

# Verification & Test Engineering (`/test`)

Build reliable, deterministic test suites that lock real system behavior at seams, prevent regressions, and expose defects without shallow mock illusions.

---

## 1. Zero-Flag Intuitive Dispatch

| Context / Signal | Selected Mode | Focus |
| :--- | :--- | :--- |
| New feature or bug fix | **Seam Contract & F2P Tests** | Fail-to-Pass unit/integration tests at public boundaries |
| Refactoring or migrating legacy code | **Characterization & Golden Fixtures** | Record `inputs.jsonl` / snapshots before touching production code |
| API / DB / Multi-service flow | **Integration & Schema Tests** | Real serialization, validation, transaction, and error-path checks |
| Web UI / User workflow | **Resilient E2E Tests** | Role-based locators, auto-wait assertions, zero console/network errors |

When invoked bare (`/test`), ask the user which suite to target:
1. `(Recommended) Seam Unit & Integration Tests for recent changes`
2. `Characterization / Golden Fixture Harness (before refactoring legacy code)`
3. `End-to-End (E2E) Browser Workflow Suite`
4. `Audit Existing Tests for Weak Assertions & Coverage Gaps`

---

## 2. Test Pyramid & Seam Strategy

1. **Test Behavior Through Public Seams, Not Private Internals:** Assert on observable outputs, persisted state, emitted events, and error contracts — not private helper call counts.
2. **Boundary & Edge Matrix:** Every seam test covers at minimum:
   - Happy path with realistic data
   - Empty / zero-value / null / missing-key inputs (`{}`, `[]`, `0`, `""`, `null`)
   - Boundary values (off-by-one, max lengths, UTF-8 / multibyte / Unicode strings)
   - Failure & error propagation (invalid schema, upstream timeout, permission denied)
3. **Characterization Before Mutation:** Before refactoring undocumented or legacy code, capture real I/O pairs into a deterministic fixture (`inputs.jsonl` or golden snapshot) using `references/characterization-and-parity.md`.
4. **Property-Based Strength Ladder & Anti-Tautology/Vacuity:** For serializers, parsers, normalizers, or numeric transforms, climb the property ladder (`roundtrip / oracle > idempotence > invariant > type preservation > no crash`). Never mirror buggy implementation formulas inside assertions (tautology), and push constraints into generators rather than `assume()` filters that discard nearly all cases (vacuity).

---

## 3. E2E & Async Determinism Rules

- **Zero Arbitrary Sleeps:** Never use fixed `sleep(2000)` / `waitForTimeout` in tests; await deterministic DOM states, network responses, or event signals.
- **Resilient Locators:** Target accessible roles, labels, and explicit test IDs (`getByRole`, `getByLabel`, `getByTestId`) rather than brittle CSS classes or deep XPaths.
- **Clean Isolation:** Each test creates and cleans up its own state/temp directory so suites pass in any order and under parallel workers.

---

## 4. Anti-Mock & Integrity Guardrails

- **Never Weaken Assertions:** Do not relax `toEqual` -> `toBeTruthy` or skip failing cases to force a green exit code.
- **No Hollow Mocks:** Mock only external network/clock/hardware boundaries; never mock the module under test or return hardcoded success for broken downstream logic.
- **Empirical Verification:** Always execute the test runner after the final edit and report exact passed/failed/skipped counts from verbatim output.

## Reference Map
- `references/characterization-and-parity.md` — Golden fixture capture (`inputs.jsonl`), differential replay, and anti-mock audit checklist
