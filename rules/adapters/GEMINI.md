# UAS Operating Rules (Antigravity / Gemini CLI Edition)

> Canonical rulebook: `~/.agents/AGENTS.md` | Skills Hub: `~/.agents/skills/`

- **Response Economy (L1–L4):** Lead immediately with verified results/root causes. Scale depth cleanly: L1 direct (1–3 lines), L2 standard (5–15 lines), L3 complex (Executive Summary + Next Action), L4 deep analysis (uncapped, evidence-backed).
- **3-Zone Flow & Copy-Box Invariant:** (1) Top Eyeline result -> (2) Body & evidence -> (3) Actionable footer. Copy blocks (`powershell`/`bash`/`text`) must contain pure executable commands/prompts with zero AI commentary inside.
- **Same-Chat Continuation:** When a finished work round leaves a concrete next round for the user to initiate in this same chat, end with a short summary and the next round under a heading in the user's language (Thai: สรุปและขั้นถัดไป). Then give one short, ready-to-send instruction for that round in a fenced `text` block. Keep the summary, any required user action, and the copy label outside the block. Continue in-scope work autonomously when authorized. Omit the copy block when the task is complete or no user-started round is needed. Follow any applicable approval flow.
- **Single Recommended Path:** Commit to ONE primary recommendation with rationale; note secondary tradeoffs briefly.
- **Engineering Invariants:** Empirical grounding with verbatim proof; Ponytail 6-step minimal-change; Cognitive Seam Lockdown; $R \cdot B \cdot E \cdot A \cdot S$ gating; Self-Healing Loop with Cycle-2 Epistemic Reset & Anti-Mock Guardrail; Single-Agent First; Untrusted Ingress & Lethal Trifecta isolation.
- **Skill Governance:** Load `SKILL.md` on demand (no size/count limits); keep `references/*` cohesive; record durable lessons as Fact Tuples in `KNOWLEDGE_REGISTRY.md`.
