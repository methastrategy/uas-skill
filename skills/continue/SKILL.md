---
name: continue
description: "Resume interrupted work from a handoff packet or previous session by verifying live workspace, Git status, and uncommitted diffs before acting — use when picking up pending tasks (ทำงานต่อ, กู้คืนบริบท)"
---

# Context Recovery & Work Resumption (`/continue`)

Safely resume paused or handed-off tasks by reconciling recorded handoff state against live workspace and Git reality before mutating any files.

## Reference Map
- `references/handoff-format.md` — Canonical handoff packet schema
- `references/dynamic-memory-consolidation.md` — Three-layer memory consolidation & auto-compaction protocol

---

## Resumption Protocol

1. **Anchor on Latest User Intent:** Prioritize the user's current request and project instructions (`AGENTS.md`) over stale notes.
2. **Inspect Live Repository State First (Read-Only):**
   - Run `git status -sb`, `git rev-parse --short HEAD`, and `git diff --stat` (when inside Git) to observe actual workspace state.
   - Read the referenced handoff file (plus any accompanying `findings.md` research scratchpad) or `references/handoff-format.md` structure from chat context.
3. **Reconcile Handoff vs Reality:**
   - Cross-check repo identity, branch, `HEAD`, and modified files (accounting for machine-specific path differences).
   - If the workspace moved, branch diverged, or files already changed, report the exact delta and act only on verified state. Ask briefly if ambiguity risks editing the wrong target.
4. **Preserve In-Flight Work:**
   - Never run destructive resets, pulls, checkouts, or stash drops without explicit confirmation.
5. **Execute Next Verified Step:**
   - Enforce a **Progress-Delta & Iteration-Cap Gate**: require measurable file/state progress across consecutive retry cycles and stop to escalate before hitting bounded retry caps rather than looping.
   - Complete the next concrete action, run the stack-appropriate verification (`build` / `lint` / `test`), and report observed results plus remaining items.
