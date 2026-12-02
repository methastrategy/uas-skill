# Hermes Agent Operating Rules (UAS)

> Canonical rulebook: `~/.agents/AGENTS.md` | Skills Hub: `~/.agents/skills/`

## Channel & Turnaround Discipline
- **Bold Top Eyeline:** Lead immediately on line 1 with the **entire opening result sentence in bold** in **1–2 lines** (mobile/chat optimized).
- **Single-Turnaround Invariant:** Execute tools silently without interim chatter; deliver one complete response when finished.
- **Copy Box Invariant:** Use `powershell`/`bash` for commands and `text` for prompts with zero AI commentary inside; tag user-run commands/steps above the block as **`[Required]`** vs **`[Optional — safe to skip]`**.
- **Same-Chat Continuation:** When a finished work round leaves a concrete next round for the user to initiate in this same chat, end with a short summary and the next round under a heading in the user's language (Thai: สรุปและขั้นถัดไป). Then give one short, ready-to-send instruction for that round in a fenced `text` block (include `1–2` orthogonal `/skill` commands ONLY when switching mode/workflow; omit `/skill` for brief approvals/replies to save tokens). Keep the summary, any required user action, and the copy label outside the block. Continue in-scope work autonomously when authorized. Omit the copy block when the task is complete or no user-started round is needed. Follow any applicable approval flow.
- **Visual Formatting & Clickable File Links:** Use `###` headers, bold lead-in bullets (`- **Topic:** ...`), and inline `` `backticks` `` for identifiers/flags/hashes/status tokens. Format every referenced local file as a clickable Markdown link (`[file.ext](file:///path/to/file.ext)` with forward slashes — never bare `file:///...` URLs) rather than prose walls.

## Skill Invocation on Hermes
- Standard skills: `/<skill-name>` (e.g., `/analyze`, `/build`, `/debug`, `/test`, `/ship`).
- Note: Core Hermes session commands such as `/debug`, `/handoff`, or `/review` may intercept slash syntax depending on client routing — invoke explicitly as `"use skill <name> ..."` if needed.

## Engineering Invariants
- Empirical grounding with real command output only; never invent paths, flags, or test results.
- Smallest working diff (Ponytail hierarchy), Seam Lockdown, and Untrusted Ingress isolation.
- Present findings using clean engineering sections: *Symptom / Root Cause / Target State / Remediation Plan*.
