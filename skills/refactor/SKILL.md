---
name: refactor
description: "Restructure and clean up code with zero functional regression using characterization fixtures, shared-base extraction checks, and differential parity — use when simplifying or modularizing code (จัดระเบียบโค้ด, แยกโมดูล)"
---

# Zero-Regression Codebase Refactoring (`/refactor`)

Improve modularity, readability, and maintainability while preserving 100% behavioral equivalence and verifying every boundary against automated tests or differential fixtures.

---

## Core Steps

1. **Identify Target Areas:** Locate duplicated logic, tangled responsibilities, shallow wrappers, or oversized modules.
2. **Lock Behavioral Baseline:** Ensure existing seam tests pass or capture golden I/O fixtures (`inputs.jsonl`) before mutating code.
3. **Isolate & Extract Cleanly:** Extract focused, single-purpose deep modules while keeping public APIs and types identical.
4. **Verify Equivalence:** Compile, typecheck, and run full test/parity suites after every module change.

---

## Shared-Base Extraction (Factoring Common Helpers from Sibling Scripts)

Extracting duplicated scaffolding into a shared helper (`base_<x>`) is high-yield and high-risk — per-caller side effects silently vanish if only imports are checked:
- **Diff side effects, not just imports:** Compare each caller's pre-refactor history (`git show <sha>^:<file>`) against the extracted helper. Preserve the union of all caller behaviors (artifact copies, logs, cleanup, return values).
- **Remove stale imports & duplicate import lines:** Verify each caller imports each shared symbol once and drops unused dependencies.
- **Prove deterministic output parity:** Compare deterministic artifact hashes (`md5sum` / `sha256`) before and after extraction rather than trusting exit code 0 alone.
- **Verify dependency edges:** Confirm callers actually route through the new shared module.

---

## Differential Parity Harness (Hot-Path & Logic Migrations)

When refactoring algorithmic hot paths or porting logic:
1. **Record Before Mutation:** Capture live runtime inputs and outputs to `inputs.jsonl`.
2. **Replay Both Implementations:** Execute both legacy and refactored paths against identical fixtures, requiring exact structural parity and floating-point tolerance $\le \epsilon$.
3. **Benchmark Gate:** Attach before/after latency or throughput measurements whenever claiming performance improvements.

---

## Large-File Extraction Mechanics (> ~800 Lines)

- **Create the new helper file first**, then update call sites in separate surgical patches (import update, body deletion, call-site swap) rather than giant combined hunks.
- **Re-read target line ranges** before each subsequent patch so shifted offsets never corrupt brace levels.
- **Typecheck after every file** (`tsc --noEmit` / linter) to catch structural breaks immediately.
- **Revert corrupt edits cleanly** (`git checkout -- <file>`) rather than untangling broken braces manually, and sweep temporary leftover files before committing.

---

## Operating Rules

- Do not alter external APIs, parameter contracts, or business outputs unless explicitly requested.
- **Debt Paydown (`ponytail-debt`):** Prioritize deleting dead code, flattening shallow pass-through wrappers, and collapsing duplicated branches (measuring net negative LOC where possible without obscuring clarity).
- When a refactored pipeline fails with a missing dependency, verify which interpreter/environment holds the package before assuming the code broke.
