#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="peer-review"
TARGET_DIR="$HOME/.claude/skills/$SKILL_NAME"

if [ ! -e "$TARGET_DIR" ]; then
  echo "Skill '$SKILL_NAME' is not installed."
  exit 0
fi

rm "$TARGET_DIR"
echo "Uninstalled '$SKILL_NAME' skill."
