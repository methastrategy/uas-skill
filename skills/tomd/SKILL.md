---
name: tomd
description: "Extract source code and documents in a folder into clean, full-fidelity Markdown (.md) files with pre-flight token estimation and INDEX.md navigation — use for Obsidian vaults or LLM ingestion (แปลงเป็น Markdown)"
---

# Full-Fidelity Folder to Markdown Extractor (`/tomd`)

Convert source files, technical docs, and structured folders into clean, self-contained Markdown (`.md`) knowledge bases (e.g., for Obsidian vaults, documentation portals, or LLM context packs) with zero content truncation.

---

## Invariants

1. **Full Raw Extraction (Zero Truncation):** Preserve 100% of code, equations, comments, and data tables. Format mathematical expressions in LaTeX (`$...$` / `$$...$$`) and structured data in GitHub-Flavored Markdown tables.
2. **Output Isolation (Zero Clutter):** Never write generated `.md` files mixed into original source directories. Write outputs to an isolated target directory such as `<target>/_docs_md/` or a user-specified output folder (`--out <dest>`).
3. **Smart Ignore:** Automatically skip `.git`, `node_modules`, `__pycache__`, `.venv`, `dist`, `build`, and binary/archive files (`.exe`, `.dll`, `.zip`, `.bin`, images).
4. **Pre-Flight Token & Size Audit:** Before converting large folders, scan and report supported file count, total bytes, estimated token budget, and target output path.

---

## Execution Lifecycle

### Step 1: Pre-Flight Scan
Report folder scope before extraction:
- Supported files count
- Total size (KB/MB) & estimated token count
- Output destination (`<folder>/_docs_md/` or `--out <dest>`)

### Step 2: Per-File Markdown Generation
Emit one `.md` file per source file using clean YAML frontmatter:
```markdown
---
title: "<Filename or Document Title>"
source_file: "<relative/path/to/file.ext>"
converted_at: "YYYY-MM-DD HH:mm:ss"
type: "code | documentation | data | specification"
tags:
  - knowledge-base
---
```
Preserve full syntax-highlighted fenced code blocks for source files and clean GFM headings/tables for documents.

### Step 3: Generate `INDEX.md`
Create `<out>/INDEX.md` linking every generated Markdown file, grouped by directory/category, along with final file counts and conversion status.

## Supported Options
- `/tomd <folder>` -> outputs to `<folder>/_docs_md/`
- `/tomd <folder> --out <dest_folder>` -> outputs to custom destination (e.g., Obsidian vault)
- `/tomd <folder> --web` -> clean GFM without proprietary vault callouts
