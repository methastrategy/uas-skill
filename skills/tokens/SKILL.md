---
name: tokens
description: "Measure codebase token budgets (--scan) and inspect live AI session token usage, cache hit rates, and context growth from transcripts — use to audit token cost or context size (เช็คโทเค็น, นับ token, cache hit)"
---

# Context Budget & Token Telemetry (`/tokens`)

Estimate token footprints for any codebase/directory and inspect empirical token telemetry (input, cache hits, output) from supported session transcripts.

---

## Operational Modes

| Mode | Command / Context | Behavior |
| :--- | :--- | :--- |
| **Directory / File Token Audit** | `/tokens <path>` or `"count tokens in ..."` | Run `python <skill_dir>/scripts/telemetry.py --scan <path>` (add `--json` for raw output) |
| **Session Log Telemetry** | `/tokens` or `"check session tokens"` | Run `python <skill_dir>/scripts/telemetry.py` (reads latest active Antigravity transcript or `--conv <id>`) |

---

## Execution Protocol

1. **Resolve Script Path:** Locate `scripts/telemetry.py` inside this skill folder and invoke it via Python (read-only execution).
2. **Directory Budget Scan (`--scan`):**
   - Reports total scanned files (automatically skipping `.git`, `node_modules`, `__pycache__`, `.venv`, and binary files), total bytes, UTF-8 multibyte ratio, estimated tokens, and the top largest files consuming context budget.
3. **Session Telemetry Report:**
   - Reports `status` (`ok`, `partial`, `no_usage`, `empty`), `observed_metrics`, `steps` / `turns`, `base_input`, `fresh_input`, `cache_read` + **Cache Hit Rate (%)**, `output_tokens`, and `last_step` breakdown.

---

## Operating Rules

- **Pure Empirical Numbers:** Report only observed counts and explicit estimation formulas from `telemetry.py` output — never fabricate token counts.
- **Strictly Read-Only:** Never modify logs, transcripts, or scanned repository files.
