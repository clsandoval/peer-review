#!/usr/bin/env bash
set -euo pipefail

SKILL_NAME="peer-review"
SOURCE_DIR="$(cd "$(dirname "$0")" && pwd)/skills/$SKILL_NAME"
TARGET_DIR="$HOME/.claude/skills/$SKILL_NAME"

if [ ! -d "$SOURCE_DIR" ]; then
  echo "Error: skill source not found at $SOURCE_DIR"
  exit 1
fi

if [ -e "$TARGET_DIR" ]; then
  echo "Skill '$SKILL_NAME' is already installed at $TARGET_DIR"
  echo "Run uninstall.sh first to reinstall."
  exit 1
fi

mkdir -p "$(dirname "$TARGET_DIR")"
ln -s "$SOURCE_DIR" "$TARGET_DIR"

echo "Installed '$SKILL_NAME' skill."
echo "Use /peer-review in Claude Code to run a peer review."
