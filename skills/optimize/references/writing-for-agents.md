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

## 4. Skill Evaluation & Trigger Hygiene (`skill-creator`)

Before finalizing major `SKILL.md` rewrites or new skills:
1. **Built-In Command Collision Guard:** When authoring *new* skills for cross-agent hubs (`~/.claude/skills/`), never use bare built-in command names (`status`, `init`, `resume`, `config`, `help`, `review`); use namespaced leaves instead, and **explain WHY** rather than writing rigid rule walls.
2. **Trigger Eval:** Test the `description` against realistic plain-language positive prompts (`>= 2`) and near-miss negative prompts (`>= 1`) to confirm accurate routing without false-positive trigger collisions.
3. **Grader Assertions:** Evaluate outputs against objective assertions (schema validity, invariant adherence, verification pass) rather than subjective impressions.
4. **Blind A/B Comparison:** When benchmarking two skill versions, strip version labels and compare candidate outputs blind against the same task contract before promoting changes.
