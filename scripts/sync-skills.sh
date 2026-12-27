#!/usr/bin/env bash
set -euo pipefail

# Sync a single canonical skills directory across multiple AI coding agent skill roots.
# Usage:
#   bash scripts/sync-skills.sh --source "$HOME/.codex/skills" --dry-run
#   bash scripts/sync-skills.sh --source "$HOME/.codex/skills" --mode copy

SOURCE_DIR=""
MODE="symlink"
FORCE=0
DRY_RUN=0
TARGETS=(
  "$HOME/.agents/skills"
  "$HOME/.claude/skills"
  "$HOME/.codex/skills"
  "$HOME/.gemini/config/skills"
)
CUSTOM_TARGETS=()

while [[ $# -gt 0 ]]; do
  case "$1" in
    --source) SOURCE_DIR="${2:?missing value for --source}"; shift 2 ;;
    --target) CUSTOM_TARGETS+=("${2:?missing value for --target}"); shift 2 ;;
    --mode) MODE="${2:?missing value for --mode}"; shift 2 ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help)
      sed -n '3,8p' "$0"
      exit 0
      ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [[ -z "$SOURCE_DIR" || ! -d "$SOURCE_DIR" ]]; then
  echo "Error: --source must point to an existing skills directory." >&2
  exit 1
fi

if [[ "$MODE" != "symlink" && "$MODE" != "copy" ]]; then
  echo "Error: --mode must be 'symlink' or 'copy'." >&2
  exit 1
fi

if [[ ${#CUSTOM_TARGETS[@]} -gt 0 ]]; then
  TARGETS=("${CUSTOM_TARGETS[@]}")
fi

SOURCE_ABS="$(cd "$SOURCE_DIR" && pwd -P)"
mapfile -t SKILL_DIRS < <(find "$SOURCE_ABS" -mindepth 1 -maxdepth 1 -type d | sort)

VALID_SKILLS=()
for dir in "${SKILL_DIRS[@]}"; do
  if [[ -f "$dir/SKILL.md" ]]; then
    VALID_SKILLS+=("$dir")
  fi
done

if [[ ${#VALID_SKILLS[@]} -eq 0 ]]; then
  echo "No skill directories containing SKILL.md found under $SOURCE_ABS"
  exit 0
fi

echo "Source: $SOURCE_ABS (${#VALID_SKILLS[@]} skills, mode=$MODE, dry_run=$DRY_RUN)"

for target in "${TARGETS[@]}"; do
  mkdir_needed=0
  if [[ ! -d "$target" ]]; then
    mkdir_needed=1
  else
    target_abs="$(cd "$target" && pwd -P)"
    if [[ "$target_abs" == "$SOURCE_ABS" ]]; then
      echo "[SKIP] Target equals source: $target_abs"
      continue
    fi
  fi

  if [[ $mkdir_needed -eq 1 ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
      echo "[DRY] mkdir -p $target"
    else
      mkdir -p "$target"
    fi
  fi

  for skill in "${VALID_SKILLS[@]}"; do
    name="$(basename "$skill")"
    dest="$target/$name"
    if [[ -e "$dest" || -L "$dest" ]]; then
      if [[ $FORCE -eq 0 ]]; then
        echo "[KEEP] Exists (use --force to replace): $dest"
        continue
      fi
      if [[ $DRY_RUN -eq 1 ]]; then
        echo "[DRY] rm -rf $dest"
      else
        rm -rf "$dest"
      fi
    fi

    if [[ $DRY_RUN -eq 1 ]]; then
      echo "[DRY] $MODE $skill -> $dest"
      continue
    fi

    if [[ "$MODE" == "symlink" ]]; then
      ln -s "$skill" "$dest"
    else
      cp -R "$skill" "$dest"
    fi
    echo "[SYNC] $name -> $dest"
  done
done
