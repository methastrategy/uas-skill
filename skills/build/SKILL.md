---
name: build
description: "Implement features and fixes using Vertical-Slice TDD at seams, Deep Modules, Ponytail minimal-diff selection, and self-healing verification — use when ready to write code from a spec (สร้างและเขียนโค้ด, พัฒนาฟีเจอร์, TDD)"
---

# Implementation & Verification Hub (`/build`)

Turn specifications, architectural plans, or tickets into verified, production-ready code with minimal diff bloat, seam-level TDD, and autonomous verification.

## Reference Map

Read only the guide matching the active task:
- `references/vertical-slices.md` — Tracer-bullet vertical-slice decomposition
- `references/tdd-seams.md` — Test-Driven Development at public seams
- `references/deep-module-implementation.md` — Deep modules over shallow wrappers
- `references/react-modern-engineering.md` — Full-stack React / Server Actions / Zod contracts
- `references/server-cache-optimistic-state.md` — Caching, optimistic UI, and state consistency
- `references/surgical-diff-protocol.md` — Single mutable surface & surgical edits
- `references/fast-toolchain-uv-ruff.md` — High-speed Python/JS toolchains (`uv`, `ruff`, `biome`, `bun`)
- `references/zero-dependency-patterns.md` — Standard-library-first, zero-bloat patterns
- `references/branch-finishing-protocol.md` — Clean branch verification before shipping
- `references/judge-scorecard-template.md` — Final delivery verification scorecard
- `references/quant-trading-dashboard-patterns.md` — Manifest-driven analytics patterns

---

## Implementation Protocol

### 0. Ponytail Pre-Code Selection & Seam Lockdown
Evaluate the 6-step code hierarchy in order and stop at the first viable tier:
1. **Skip it:** Omit unrequested features; note any deliberate omission in one line.
2. **Reuse codebase helpers:** Check existing utilities, components, and services first.
3. **Standard library:** Prefer built-in language/platform APIs.
4. **Installed dependencies:** Reuse existing packages; never add dependencies for trivial logic.
5. **Clean one-liner:** Use clear, idiomatic expressions when concise.
6. **Minimum working code:** Write the smallest complete diff that satisfies the contract.

Before mutating files, lock three boundaries internally:
- **Target Seam:** The isolated file/module/interface being implemented.
- **Forbidden Surfaces:** Unrelated tests, configs, and sibling modules — leave untouched.
- **Evaluation Harness Separation:** Never weaken or bypass existing tests to make new code pass.

### 0.5. Pre-Ship Surface Expansion (Zero Drip-Feeding)
Deliver complete vertical slices for the requested scope:
- **UI Components:** Include Loading, Error, Empty, and Disabled states, responsive breakpoints, keyboard navigation, and `aria-label` attributes where interactive.
- **Data & Boundaries:** Guard external inputs with explicit schema validation (`safeParse` / typed validators) and surface actionable error messages rather than silent `catch` blocks.

### 1. Inspect Target Seams & Contracts
- Read the spec (`plan.md`) or user requirement and inspect existing interfaces and types around the seam.
- Align request/response contracts (`{ success: true, data } | { success: false, error }`) end-to-end.

### 2. Vertical-Slice Red-Green-Refactor Loop
1. **Red:** Write or update unit/integration tests at the public seam and run them to confirm the expected failure.
2. **Green:** Implement the minimal production code required to pass the seam tests.
3. **Refactor & Net-Complexity Check (`ponytail-gain`):** Encapsulate internal complexity behind a clean, narrow public interface (Deep Module), prefer net-zero or negative LOC growth where helpers already exist, and re-run tests. When independent seams must be built in parallel, isolate each subagent to disjoint target files and verify integration at the boundary.

### 3. Pre-Flight Radar & Verification Gate
Before concluding work:
1. **6-Vector Pre-Flight Radar:** Check logic edges, null/undefined paths, resource cleanup, concurrency/race conditions, security/injection sinks, and regression risk. Fix any high-severity defect immediately.
2. **Stripped-Reasoning Doubt Gate (High-Stakes Seams):** For non-trivial branching, concurrency, auth, or irreversible migrations, isolate ONLY the Artifact + Contract (strip prior reasoning) and cross-examine in a fresh-context review (or explicit adversarial self-check if nested) before finalizing.
3. **Suppression-Diff Guard:** Inspect the diff and reject silent quality-bar erosion (new `@ts-ignore`, `eslint-disable`, skipped/deleted tests, or lowered thresholds in `CONSTRAINTS.md`).
4. **Workspace & Syntax Check:** Run `git status`, typechecker (`tsc --noEmit` / `mypy` / compiler), and linter (`ruff` / `eslint` / `biome`).
5. **Full Relevant Test Suite:** Run unit/integration tests (`vitest` / `pytest` / `npm test`) after the final edit and observe verbatim passing output.

### 4. Self-Healing Loop
If any verification step fails, do not report partial success:
1. Read the full error trace and isolate the root cause.
2. Fix the underlying defect directly (never weaken assertions or stub broken production seams).
3. If Cycle 1 fails, perform an **Epistemic Reset** in Cycle 2 across Environment/Encoding, Null/Boundary, Concurrency/Lifecycle, and Cache/Build Drift. Escalate with Root Cause Analysis after 3 failed cycles.

FINAL STEP: Summarize changes with verified test/build output (using `references/judge-scorecard-template.md` for major milestones) and recommend `/review` or `/ship` next.
