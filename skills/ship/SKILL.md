---
name: ship
description: "Prepare, verify, commit, and ship changes cleanly with pre-flight secret checks, test proof, atomic Conventional Commits, and PR synthesis — use when finishing work or releasing (ส่งงาน Git, คอมมิต, สร้าง PR, ปล่อยโค้ด)"
---

# Release Hygiene, Git Delivery & PR Synthesis (`/ship`)

Turn verified workspace changes into clean branches, secret-free atomic commits, and high-signal pull requests or release summaries.

---

## 1. Zero-Flag Intuitive Dispatch

| Context / Signal | Selected Mode | Action |
| :--- | :--- | :--- |
| `"commit"`, `"save"`, `"คอมมิต"` | **Atomic Commit Flow** | Inspect diff, verify build/tests, stage scoped files, write Conventional Commit |
| `"pr"`, `"pull request"`, `"merge"` | **PR Synthesis Flow** | Verify branch vs base, summarize commits & verification proof into PR body |
| `"release"`, `"tag"`, `"publish"`, `"ปล่อย"` | **Pre-Release Gate** | Run `references/release-and-pr-checklist.md`, verify version/changelog & clean tree |
| Default (`/ship`) | **Full Delivery Preflight** | Run audit -> verification gate -> atomic commit -> recommend next push/PR step |

---

## 2. 5-Step Delivery Protocol

1. **Inspect Live Git & Workspace State:**
   - Run `git status -sb` and `git diff --stat`.
   - Flag untracked temp files (`.tmp`, `.bak`, debug logs, build caches) so they are cleaned or `.gitignore`d before staging.
   - Verify branch safety: if on `main`/`master` with new feature work, recommend or create `feature/<topic>` before committing.
2. **Secret & Artifact Hygiene Gate:**
   - Scan staged/unstaged diffs for API keys, `.env` files, private tokens, hardcoded machine paths, or credentials. Abort staging immediately if any secret appears.
3. **Empirical Verification Proof (`verification-before-completion`):**
   - Run the repository's real build, typecheck, lint, and test commands **fresh after the final edit** and inspect exit code `0` + verbatim output. Never claim passing checks from memory or prior runs.
4. **Atomic Conventional Commits:**
   - Group unrelated changes into logical commits using Conventional Commits:
     - `feat:` new capability | `fix:` bug fix | `refactor:` zero-regression restructure | `test:` test additions | `docs:` documentation | `chore:` tooling/config
   - Write concise, high-signal commit subjects explaining *what* changed and *why*.
5. **Push & PR Gate (Confirmation Boundary):**
   - Never run `git push --force`, delete remote branches, or publish packages without explicit user authorization.
   - Generate a ready-to-use PR summary (`Summary / Changes / Verification Output / Rollback Plan`).

## Reference Map
- `references/release-and-pr-checklist.md` — Pre-release checklist, Conventional Commit spec, and PR description template
