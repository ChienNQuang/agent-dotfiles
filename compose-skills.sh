#!/usr/bin/env bash
# Compose agent skills from modular area repositories using GNU Stow.
# Usage: ./compose-skills.sh <profile-name-or-path> [--no-pull] [--dry-run]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_ROOT="${AGENT_SKILLS_DIR:-$HOME/.config/agent-skills}"
NO_PULL=0
DRY_RUN=0
PROFILE_ARG=""

for arg in "$@"; do
  case "$arg" in
    --no-pull) NO_PULL=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      cat <<'USAGE'
Usage: compose-skills.sh <profile-name-or-path> [--no-pull] [--dry-run]

Examples:
  ./compose-skills.sh ezarp
  ./compose-skills.sh astrixion
  ./compose-skills.sh ~/.config/holistics-profile.conf --no-pull

Environment:
  AGENT_SKILLS_DIR   Directory where area repos are cloned (default: ~/.config/agent-skills)
USAGE
      exit 0
      ;;
    *)
      if [ -z "$PROFILE_ARG" ]; then
        PROFILE_ARG="$arg"
      else
        echo "Unexpected argument: $arg" >&2
        exit 2
      fi
      ;;
  esac
done

if [ -z "$PROFILE_ARG" ]; then
  echo "Usage: $0 <profile-name-or-path> [--no-pull] [--dry-run]" >&2
  exit 2
fi

if [ -f "$PROFILE_ARG" ]; then
  PROFILE_FILE="$PROFILE_ARG"
elif [ -f "$SCRIPT_DIR/profiles/$PROFILE_ARG.conf" ]; then
  PROFILE_FILE="$SCRIPT_DIR/profiles/$PROFILE_ARG.conf"
else
  echo "Profile not found: $PROFILE_ARG (checked $SCRIPT_DIR/profiles/$PROFILE_ARG.conf)" >&2
  exit 1
fi

HARNESSES=""
REPOS=""
APPLY_BB_INSTRUCTIONS=0
# shellcheck source=/dev/null
source "$PROFILE_FILE"

command -v stow >/dev/null 2>&1 || { echo "GNU Stow is required (brew install stow / apt install stow)" >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "git is required" >&2; exit 1; }

harness_target() {
  case "$1" in
    bb)     echo "$HOME/.bb/skills" ;;
    agents) echo "$HOME/.agents/skills" ;;
    claude) echo "$HOME/.claude/skills" ;;
    *)
      echo "Unknown harness: $1 (supported: bb, agents, claude)" >&2
      return 1
      ;;
  esac
}

run_cmd() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

mkdir -p "$SKILLS_ROOT"

# 1. Clone or update each area repo listed in the profile
AREA_NAMES=()
while IFS= read -r line; do
  line="${line%%#*}"
  # trim whitespace
  line="$(printf '%s' "$line" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
  [ -z "$line" ] && continue
  area="${line%%[[:space:]]*}"
  url="$(printf '%s' "${line#"$area"}" | sed -e 's/^[[:space:]]*//')"
  if [ -z "$area" ] || [ -z "$url" ]; then
    echo "Malformed REPOS entry: $line" >&2
    exit 1
  fi
  AREA_NAMES+=("$area")
  dest="$SKILLS_ROOT/$area"
  if [ ! -d "$dest/.git" ]; then
    echo "==> Cloning $area ($url)"
    run_cmd git clone "$url" "$dest"
  elif [ "$NO_PULL" -eq 0 ]; then
    echo "==> Updating $area"
    run_cmd git -C "$dest" pull --ff-only
  else
    echo "==> Keeping $area (--no-pull)"
  fi
done <<< "$REPOS"

# 2. Clean previous symlinks managed by compose-skills (only those pointing into $SKILLS_ROOT)
for h in $HARNESSES; do
  target="$(harness_target "$h")"
  run_cmd mkdir -p "$target"
  if [ -d "$target" ]; then
    for entry in "$target"/*; do
      [ -L "$entry" ] || continue
      link_dest="$(readlink "$entry")"
      case "$link_dest" in
        *"$SKILLS_ROOT/"*|*"/.config/agent-skills/"*)
          run_cmd rm -f "$entry"
          ;;
      esac
    done
  fi
done

# 3. Stow each area repo's skills/ directory into every configured harness target
for area in "${AREA_NAMES[@]}"; do
  repo_dir="$SKILLS_ROOT/$area"
  if [ "$DRY_RUN" -eq 0 ] && [ ! -d "$repo_dir/skills" ]; then
    echo "Skipping $area: no skills/ directory"
    continue
  fi
  for h in $HARNESSES; do
    target="$(harness_target "$h")"
    echo "==> Stowing $area -> $target"
    run_cmd stow --dir="$repo_dir" --target="$target" skills
  done
done

# 4. Optionally apply bb/instructions.md from composed area repos
if [ "${APPLY_BB_INSTRUCTIONS:-0}" -eq 1 ]; then
  BB_BIN="$(command -v bb || true)"
  if [ -z "$BB_BIN" ] && [ -x "$HOME/.bb/bin/bb" ]; then
    BB_BIN="$HOME/.bb/bin/bb"
  fi
  if [ -n "$BB_BIN" ]; then
    tmp_inst="$(mktemp)"
    trap 'rm -f "$tmp_inst"' EXIT
    found_inst=0
    for area in "${AREA_NAMES[@]}"; do
      inst_file="$SKILLS_ROOT/$area/bb/instructions.md"
      if [ -f "$inst_file" ]; then
        if [ "$found_inst" -eq 1 ]; then
          printf '\n\n' >> "$tmp_inst"
        fi
        cat "$inst_file" >> "$tmp_inst"
        found_inst=1
      fi
    done
    if [ "$found_inst" -eq 1 ]; then
      echo "==> Applying bb instructions ($(wc -c < "$tmp_inst" | tr -d ' ') bytes)"
      if [ "$DRY_RUN" -eq 1 ]; then
        echo "[dry-run] $BB_BIN instructions set <combined bb/instructions.md>"
      else
        "$BB_BIN" instructions set "$(cat "$tmp_inst")"
      fi
    fi
  else
    echo "Warning: APPLY_BB_INSTRUCTIONS=1 but 'bb' CLI not found; skipping instructions." >&2
  fi
fi

echo "Done composing profile: $PROFILE_ARG"
