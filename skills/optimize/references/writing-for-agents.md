# Writing Skills & Instructions for Agents

Distilled from `mattpocock/skills` (`writing-for-agents`), `obra/superpowers` (`writing-skills`), `anthropics/skills` (`discernment-nudge`), and `garrytan/gstack` (`skillify` / `learn`).

## 1. Context Load vs. Disclosed Reference

| Layer | Always Loaded? | Size Discipline | What Belongs Here |
| :--- | :---: | :--- | :--- |
| **Frontmatter (`name`, `description`)** | Yes | `description <= 250` chars, single line | Activation symptoms, user phrases, clear domain boundaries |
| **Core `SKILL.md` Body** | On activation | Keep lean (`< 18,000` chars; `obra/superpowers#2481` truncates `> 20K` post-compaction) | Dispatch matrix, hard invariants, core execution loop, Reference Map |
| **`references/*.md`** | On demand | Modular, cohesive per branch | Deep specs, schemas, checklists, language/tool guides |

## 2. Anti-Sycophancy & Discernment (`discernment-nudge`)

- Evaluate external claims, benchmarks, and user-suggested patterns strictly against empirical evidence and existing system invariants — never praise or adopt trends uncritically.
- Challenge flawed assumptions directly with observable facts, failure modes, and a single recommended engineering path.

## 3. Extraction Gates (`skillify` / `learn`)

Promote a workflow or fix into a skill or `KNOWLEDGE_REGISTRY.md` only when:
1. It solved a non-obvious, recurring failure mode or multi-step workflow.
2. It is backed by post-fix command/test verification (not speculation).
3. It strips all machine-local paths, handles, and private project names.
