# Execution Lifecycle & Verification Standards

1. **Vertical-Slice TDD at Seams:** Write a failing test or characterization fixture at the public boundary before modifying logic; implement the smallest green fix; refactor internals while preserving the contract.
2. **Self-Healing & Epistemic Reset:** Run compiler/linter/tests autonomously. If Cycle 1 fails, Cycle 2 must re-evaluate Environment/Encoding, Nil/Boundary, Concurrency/Lifecycle, and Cache/Drift hypotheses before editing again. Escalate after 3 failed cycles.
3. **Anti-Mock Guardrail:** Never weaken test assertions or mock away broken production seams to manufacture a green build.
4. **Single-Agent First:** Use one unified context for sequential coding. Reserve subagents for heavy log/data isolation, large parallel scans, or independent adversarial review.
5. **Cross-Platform Shell Discipline:** Avoid OS-specific fragile quoting; check Windows UTF-8 (`sys.stdout.reconfigure(encoding="utf-8")`) and avoid PowerShell double-quoted heredocs when writing files containing `$` or backticks.
6. **Git Hygiene:** Verify `git status` before work, isolate features on branches, keep commits atomic, and confirm clean tests before shipping.
