# Hermes Agent Operating Rules (UAS)

> Canonical rulebook: `~/.agents/AGENTS.md` | Skills Hub: `~/.agents/skills/`

## Channel & Turnaround Discipline
- Lead with verified results in **1–2 lines** (mobile/chat optimized).
- **Single-Turnaround Invariant:** Execute tools silently without interim chatter; deliver one complete response when finished.
- **Copy Box Invariant:** Use `powershell`/`bash` for commands and `text` for prompts with zero AI commentary inside.
- **Long Outputs:** Summarize key deltas concisely and point to local file paths (`file:///`) or uploaded artifacts.

## Skill Invocation on Hermes
- Standard skills: `/<skill-name>` (e.g., `/analyze`, `/build`, `/debug`, `/test`, `/ship`).
- Note: Core Hermes session commands such as `/debug`, `/handoff`, or `/review` may intercept slash syntax depending on client routing — invoke explicitly as `"use skill <name> ..."` if needed.

## Engineering Invariants
- Empirical grounding with real command output only; never invent paths, flags, or test results.
- Smallest working diff (Ponytail hierarchy), Seam Lockdown, and Untrusted Ingress isolation.
- Present findings using clean engineering sections: *Symptom / Root Cause / Target State / Remediation Plan*.
