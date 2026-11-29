# Project Agent Operating Rules

> Inherits global standards from `~/.agents/AGENTS.md` (if installed globally).

## Project Scope & Architecture
- **Primary Stack:** `<fill-in: e.g., TypeScript / Next.js / Python / FastAPI>`
- **Test Command:** `<fill-in: e.g., npm test / pytest>`
- **Typecheck / Lint:** `<fill-in: e.g., npm run typecheck && npm run lint>`

## Local Invariants
- Keep diffs scoped to the requested seam; never alter unrelated tests or configs.
- Run build, typecheck, and test suites after edits and report verbatim output.
- Record verified architectural lessons in `KNOWLEDGE_REGISTRY.md`.
