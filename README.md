# UAS (`uas-skill`) — Universal AI Skills & Engineering Operating Rules

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Spec: agentskills.io](https://img.shields.io/badge/Spec-agentskills.io-4285F4)](https://agentskills.io)
[![Standard: AGENTS.md](https://img.shields.io/badge/Standard-AGENTS.md-10B981)](https://agents.md)

**Universal AI Skills (`uas-skill`)** is a clean, cross-agent suite of **19 foundational software engineering skills** and **`AGENTS.md` operating rules** designed so anyone setting up an AI coding assistant immediately has a complete, disciplined engineering lifecycle — from architecture and research to TDD implementation, debugging, refactoring, security review, and Git shipping.

---

## Why UAS?

- **Cross-Agent Open Standards:** Built natively on **`AGENTS.md`** and the **`agentskills.io`** specification (`skills/<name>/SKILL.md`), compatible out of the box with **Antigravity / Gemini CLI, OpenAI Codex, Claude Code, Cursor, Windsurf, Hermes, and OpenClaw**.
- **Zero-Duplication Canonical Hub (`~/.agents/`):** On Windows, the installer uses **Per-Skill Directory Junctions** (no Admin required) and on macOS/Linux uses symlinks, so you can combine `uas-skill` with your own standalone domain skills without Git repository collisions or stale file copies.
- **Cohesion-First Progressive Disclosure:** No artificial file-size or skill-count ceilings truncate instructions. Frontmatter indexes stay concise at startup, full `SKILL.md` protocols load on demand, and optional deep guides live in `references/`.
- **Zero Personal Leakage:** Every rule, skill, and template is strictly portable and verified by CI (`npm test`).

---

## 19 Universal Engineering Skills

| Category | Skills | Core Capability |
| :--- | :--- | :--- |
| **Architecture & Diagnostics** | `architect`, `analyze` | Deep modules, clean backend/DB design, ADRs, AST mapping, 4-Stage Root-Cause diagnostics |
| **Build, Test, Fix & Ship** | `build`, `test`, `debug`, `refactor`, `review`, `ship` | Vertical-slice TDD at seams, characterization fixtures (`inputs.jsonl`), 4-probe debugging, differential parity, OWASP/SAST/a11y QA, Conventional Commits & PR synthesis |
| **Decision & Triage** | `jev`, `advice` | System 1 confidence gating ($R \cdot B \cdot E \cdot A \cdot S$), 6-vector bug radar, multi-perspective tradeoff cockpit |
| **Research & Knowledge** | `research`, `merea`, `optimize`, `summarize`, `explain` | Primary-source verification, reverse engineering & clean-room `SPEC.md`, evidence-based intake, Dual-Partition summaries, first-principles teaching |
| **Session & Context Ops** | `handoff`, `continue`, `tokens`, `tomd` | Cross-model session handoff, live-state recovery, codebase token budgeting & transcript telemetry, full-fidelity folder-to-Markdown extraction |

---

## Quick Start Installation

### Option 1: Universal CLI (`npx skills`)
```bash
npx skills add methastrategy/uas-skill
```

### Option 2: Full Canonical Hub Setup (`~/.agents/`)

**Windows (PowerShell):**
```powershell
git clone https://github.com/methastrategy/uas-skill.git
cd uas-skill
.\scripts\install.ps1 -Scope global -Target all -Update
```

**macOS / Linux / WSL (Bash):**
```bash
git clone https://github.com/methastrategy/uas-skill.git
cd uas-skill
chmod +x scripts/install.sh
./scripts/install.sh --scope global --target all --update
```

To attach standalone external skill folders (kept in separate repos) into the same `~/.agents/skills/` hub:
```powershell
.\scripts\install.ps1 -Scope global -Target all -Update -ExtraSkillDirs "D:\path\to\my-custom-skill"
```

---

## Verification

```bash
npm test
```

Runs `scripts/verify.cjs` (frontmatter schema, zero dangling `references/` or `scripts/`, JSON validity, anti-personal-leak scan) and `tests/test_installer.cjs` (isolated end-to-end hub installation and token telemetry check).
