---
name: handoff
description: "Capture verified session progress, live Git state, pending work, and exact next actions into a portable handoff packet across chats, models, or machines — use when pausing or switching context (ส่งต่องาน, handoff)"
---

# Cross-Session & Cross-Model Handoff (`/handoff`)

Generate a self-contained, evidence-backed handoff packet so another session, model, or workstation can resume cleanly without losing context or repeating failed paths.

## Reference Map
- `references/handoff-format.md` — Canonical handoff schema shared with `/continue`

---

## Handoff Protocol

1. **Verify Live Workspace State (Read-Only):**
   - Inspect workspace path, repository identity, active branch, `HEAD` SHA, and `git status` / `git diff --stat` using read-only commands.
2. **Capture Verified Progress & Blockers:**
   - Record completed edits with exact file paths and observed verification outputs (never claim unverified passes).
   - Offload bulky intermediate discovery/research notes into a separate `findings.md` scratchpad (when active) rather than bloating the handoff summary.
   - List remaining work, active constraints, and **approaches already tried and rejected** so the next session does not loop.
   - Strip all secrets, tokens, `.env` values, and extraneous noise.
3. **Deliver Cleanly:**
   - Format strictly per `references/handoff-format.md`.
   - Include a **Progress-Delta & Iteration-Cap** note (`max` retry cap + observable state change required per cycle) for autonomous continuations.
   - Write to the workspace's designated handoff path if specified, or output as a clean, copy-ready Markdown block in chat. Preserve existing plans and uncommitted diffs intact.
