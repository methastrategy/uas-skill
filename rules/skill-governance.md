# Skill & Knowledge Governance (Cohesion-First Standard)

1. **Agentskills.io Standard:** Each skill lives in `skills/<name>/SKILL.md` with YAML frontmatter (`name`, `description`) and optional `references/`, `scripts/`, and `assets/` directories.
2. **Frontmatter Index Hygiene:** Keep `description` concise and single-line (recommended <= 250 chars) with clear activation symptoms and bilingual/domain trigger keywords so routers match accurately at minimal base-context cost.
3. **Uncapped Body Depth, Cohesive Disclosure:** There are **no artificial byte, character, or skill-count limits**. Keep core workflows, invariants, decision matrices, and verification checklists complete inside `SKILL.md` (target `< 18,000` chars in `SKILL.md` to stay safe under `20,000`-char post-compaction truncation windows). Offload optional language-specific guides, large catalogs, and deep reference tables into `references/*.md` so agents load only relevant branches on demand.
4. **Self-Contained Links:** Every `references/*` and `scripts/*` path referenced in `SKILL.md` must exist inside that skill directory (no dangling links or fragile cross-skill `../` paths).
5. **Portable Public Hygiene:** Universal skills must never hardcode machine-local paths (`C:\Users\...`, `/Users/...`), private handles, or single-user project directories.
6. **Fact-Tuple Distillation:** Record durable, empirically verified architectural lessons in `KNOWLEDGE_REGISTRY.md` (`What | Why | How | Scope`).
