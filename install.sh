#!/usr/bin/env bash
#
# install.sh - Install the Garry assistant into the local Jan.ai app folder.
#
# Locates the Jan data folder on macOS, creates a 'Garry' directory inside
# its 'assistants' folder and copies assistant.json into it.
#
# Usage:  ./install.sh
#         JAN_DATA_FOLDER=/path/to/Jan ./install.sh   # explicit location

set -euo pipefail

ASSISTANT_ID="Garry"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_JSON="$SCRIPT_DIR/assistant.json"

log()  { printf '%s\n' "$*"; }
fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }

[[ -f "$SOURCE_JSON" ]] || fail "assistant.json not found in $SCRIPT_DIR"

locate_jan_folder() {
  # 1. JAN_DATA_FOLDER environment override (honoured by the Jan app itself)
  if [[ -n "${JAN_DATA_FOLDER:-}" && -d "$JAN_DATA_FOLDER" ]]; then
    printf '%s' "$JAN_DATA_FOLDER"
    return 0
  fi

  # 2. Default location on macOS
  local default="$HOME/Library/Application Support/Jan"
  if [[ -d "$default" ]]; then
    printf '%s' "$default"
    return 0
  fi

  # 3. Common alternate locations
  local candidate
  for candidate in "$HOME/Jan" "$HOME/.jan"; do
    if [[ -d "$candidate" ]]; then
      printf '%s' "$candidate"
      return 0
    fi
  done

  # 4. Last resort: Spotlight search for any 'Jan' folder containing 'assistants'
  local hit
  hit="$(mdfind -onlyin "$HOME" 'kMDItemFSName == "Jan"' 2>/dev/null |
    while IFS= read -r dir; do
      if [[ -d "$dir/assistants" ]]; then
        printf '%s' "$dir"
        break
      fi
    done)"
  if [[ -n "$hit" ]]; then
    printf '%s' "$hit"
    return 0
  fi

  return 1
}

if ! JAN_HOME="$(locate_jan_folder)"; then
  fail "Could not locate the Jan folder. Set JAN_DATA_FOLDER=/path/to/Jan and re-run."
fi

TARGET_DIR="$JAN_HOME/assistants/$ASSISTANT_ID"

log "Jan folder found:    $JAN_HOME"
mkdir -p "$TARGET_DIR"
cp "$SOURCE_JSON" "$TARGET_DIR/assistant.json"
log "Garry installed to:  $TARGET_DIR/assistant.json"
