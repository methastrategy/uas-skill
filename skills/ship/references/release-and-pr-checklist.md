# Pre-Release & Pull Request Checklist

## 1. Pre-Commit / Pre-Push Gate
- [ ] `git status` shows zero unintended `.env`, `.bak`, `.tmp`, or build artifacts
- [ ] Diff contains no API keys, bearer tokens, passwords, or machine-specific private paths
- [ ] Typecheck, linter, and automated test suite ran **after the last edit** and passed 100%
- [ ] Branch is isolated (`feature/<slug>` or `fix/<slug>`) or explicitly intended for `main`

## 2. Conventional Commit Format
```text
<type>(<optional-scope>): <imperative concise summary>

<optional body: why this change exists and any breaking/migration notes>
```
Types: `feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `build`, `ci`, `chore`.

## 3. High-Signal PR Description Template
```markdown
## Summary
- <1-3 bullets describing the core problem solved and architectural approach>

## Changes
- `<path/file>`: <what changed>

## Verification
- `<exact command run>`: <observed result, e.g. 42/42 tests passed>

## Risks & Rollback
- <Blast radius note and reversible rollback command if needed>
```
