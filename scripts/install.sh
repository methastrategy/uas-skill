#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SKILLS_SOURCE="$REPO_ROOT/skills"
RULES_SOURCE="$REPO_ROOT/rules"
TEMPLATES_SOURCE="$REPO_ROOT/templates"

TARGET="all"
SCOPE="global"
UPDATE=0
RULES_ONLY=0
DRY_RUN=0
EXTRA_SKILLS=()
SKIP_SKILLS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target|-t) TARGET="$2"; shift 2 ;;
    --scope|-s) SCOPE="$2"; shift 2 ;;
    --extra-skill) EXTRA_SKILLS+=("$2"); shift 2 ;;
    --skip-skills)
      IFS=',' read -r -a _skip_parts <<< "$2"
      for _s in "${_skip_parts[@]}"; do
        [[ -n "$_s" ]] && SKIP_SKILLS+=("$_s")
      done
      shift 2
      ;;
    --update|-u) UPDATE=1; shift ;;
    --rules-only) RULES_ONLY=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    *) echo "Unknown arg: $1" >&2; exit 1 ;;
  esac
done

is_skipped_skill() {
  local name="${1,,}" s
  for s in "${SKIP_SKILLS[@]:-}"; do
    [[ -n "$s" && "${s,,}" == "$name" ]] && return 0
  done
  return 1
}

HOME_BASE="${UAS_TEST_HOME:-$HOME}"

link_item() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -L "$dst" ]]; then
    if [[ "$(readlink "$dst")" == "$src" ]]; then
      echo "[OK-LINK] $dst -> $src"
      return
    fi
    [[ "$UPDATE" -eq 1 ]] || { echo "[KEEP-LINK] $dst"; return; }
    [[ "$DRY_RUN" -eq 1 ]] && { echo "[DRY] relink $dst -> $src"; return; }
    rm -f "$dst"
  elif [[ -e "$dst" ]]; then
    [[ "$UPDATE" -eq 1 ]] || { echo "[KEEP] $dst"; return; }
    local bak="${dst}.bak.$(date +%Y%m%d-%H%M%S)"
    [[ "$DRY_RUN" -eq 1 ]] && { echo "[DRY] backup $dst -> $bak"; return; }
    mv "$dst" "$bak"
  fi
  [[ "$DRY_RUN" -eq 1 ]] && { echo "[DRY] ln -s $src $dst"; return; }
  ln -s "$src" "$dst"
  echo "[LINK] $dst -> $src"
}

copy_file() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -f "$dst" && "$UPDATE" -eq 0 ]]; then
    echo "[KEEP] $dst"
    return
  fi
  [[ "$DRY_RUN" -eq 1 ]] && { echo "[DRY] copy $src -> $dst"; return; }
  cp "$src" "$dst"
  echo "[SYNC] $dst"
}

sync_skill_dir() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -L "$dst" ]]; then
    [[ "$UPDATE" -eq 1 ]] || { echo "[KEEP-LINK] $dst"; return; }
    [[ "$DRY_RUN" -eq 1 ]] && { echo "[DRY] replace symlink with dir $dst"; return; }
    rm -f "$dst"
  elif [[ -d "$dst" && "$UPDATE" -eq 0 ]]; then
    echo "[PRESENT-DIR] $dst"
    return
  fi
  [[ "$DRY_RUN" -eq 1 ]] && { echo "[DRY] sync skill $dst <- $src"; return; }
  mkdir -p "$dst"
  # Keep plugin manifests in their source repositories so Codex can scan plain skills.
  if [[ -e "$dst/.claude-plugin" || -L "$dst/.claude-plugin" ]]; then
    local backup_parent="$(dirname "$(dirname "$dst")")/.plugin-metadata"
    mkdir -p "$backup_parent"
    local backup
    backup="$(mktemp -d "$backup_parent/$(basename "$dst").XXXXXXXX")"
    mv "$dst/.claude-plugin" "$backup/"
  fi
  if command -v rsync >/dev/null 2>&1; then
    rsync -a --delete --exclude='.git' --exclude='.claude-plugin' --exclude='node_modules' --exclude='.venv' --exclude='__pycache__' --exclude='.tmp' "$src/" "$dst/"
  else
    rm -rf "$dst"
    mkdir -p "$dst"
    (
      shopt -s dotglob nullglob
      for entry in "$src"/*; do
        case "$(basename "$entry")" in .git|.claude-plugin|node_modules|.venv|__pycache__|.tmp) continue;; esac
        cp -R "$entry" "$dst/"
      done
    )
  fi
  echo "[SYNC-SKILL] $dst <- $src"
}

if [[ "$SCOPE" == "project" ]]; then
  if [[ "$RULES_ONLY" -eq 0 ]]; then
    mkdir -p ".agents/skills"
    for d in "$SKILLS_SOURCE"/*; do
      if [[ -f "$d/SKILL.md" ]]; then
        name="$(basename "$d")"
        if is_skipped_skill "$name"; then
          [[ -e ".agents/skills/$name" ]] && echo "[SKIP-PRESERVE] .agents/skills/$name"
        else
          sync_skill_dir "$d" ".agents/skills/$name"
        fi
      fi
    done
    for extra in "${EXTRA_SKILLS[@]:-}"; do
      if [[ -n "$extra" && -f "$extra/SKILL.md" ]]; then
        name="$(basename "$extra")"
        if is_skipped_skill "$name"; then
          [[ -e ".agents/skills/$name" ]] && echo "[SKIP-PRESERVE] .agents/skills/$name"
        else
          sync_skill_dir "$(cd "$extra" && pwd)" ".agents/skills/$name"
        fi
      fi
    done
  fi
  [[ -f "AGENTS.md" ]] || copy_file "$TEMPLATES_SOURCE/workspace-AGENTS.md" "AGENTS.md"
  exit 0
fi

HUB_ROOT="$HOME_BASE/.agents"
HUB_SKILLS="$HUB_ROOT/skills"
mkdir -p "$HUB_SKILLS"

if [[ "$RULES_ONLY" -eq 0 ]]; then
  for d in "$SKILLS_SOURCE"/*; do
    if [[ -f "$d/SKILL.md" ]]; then
      name="$(basename "$d")"
      if is_skipped_skill "$name"; then
        [[ -e "$HUB_SKILLS/$name" ]] && echo "[SKIP-PRESERVE] $HUB_SKILLS/$name"
      else
        sync_skill_dir "$d" "$HUB_SKILLS/$name"
      fi
    fi
  done
  for extra in "${EXTRA_SKILLS[@]:-}"; do
    if [[ -n "$extra" && -f "$extra/SKILL.md" ]]; then
      name="$(basename "$extra")"
      if is_skipped_skill "$name"; then
        [[ -e "$HUB_SKILLS/$name" ]] && echo "[SKIP-PRESERVE] $HUB_SKILLS/$name"
      else
        sync_skill_dir "$(cd "$extra" && pwd)" "$HUB_SKILLS/$name"
      fi
    fi
  done
fi
link_item "$RULES_SOURCE" "$HUB_ROOT/rules"
copy_file "$REPO_ROOT/AGENTS.md" "$HUB_ROOT/AGENTS.md"

targets=("$TARGET")
if [[ "$TARGET" == "all" ]]; then
  targets=(antigravity codex claude hermes openclaw cursor windsurf)
fi

for t in "${targets[@]}"; do
  case "$t" in
    antigravity)
      link_item "$HUB_SKILLS" "$HOME_BASE/.gemini/config/skills"
      copy_file "$HUB_ROOT/AGENTS.md" "$HOME_BASE/AGENTS.md"
      copy_file "$HUB_ROOT/AGENTS.md" "$HOME_BASE/.gemini/AGENTS.md"
      copy_file "$RULES_SOURCE/adapters/GEMINI.md" "$HOME_BASE/.gemini/GEMINI.md"
      ;;
    codex)
      copy_file "$HUB_ROOT/AGENTS.md" "$HOME_BASE/.codex/AGENTS.md"
      ;;
    claude)
      link_item "$HUB_SKILLS" "$HOME_BASE/.claude/skills"
      copy_file "$RULES_SOURCE/adapters/CLAUDE.md" "$HOME_BASE/.claude/CLAUDE.md"
      ;;
    hermes)
      [[ -d "$HOME_BASE/.hermes" || "$TARGET" == "hermes" ]] && copy_file "$RULES_SOURCE/adapters/HERMES.md" "$HOME_BASE/.hermes/RULES.md"
      [[ -d "$HOME_BASE/.hermes/skills" ]] && link_item "$HUB_SKILLS" "$HOME_BASE/.hermes/skills/antigravity_skills"
      ;;
    openclaw)
      copy_file "$RULES_SOURCE/adapters/OPENCLAW.md" "$HUB_ROOT/OPENCLAW.md"
      ;;
    cursor)
      [[ -d "$HOME_BASE/.cursor" || "$TARGET" == "cursor" ]] && link_item "$HUB_SKILLS" "$HOME_BASE/.cursor/skills"
      ;;
    windsurf)
      [[ -d "$HOME_BASE/.windsurf" || "$TARGET" == "windsurf" ]] && link_item "$HUB_SKILLS" "$HOME_BASE/.windsurf/skills"
      ;;
  esac
done

echo "[DONE] UAS Hub configured at $HUB_ROOT"
