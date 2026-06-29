#!/bin/bash
# Install the weekly-update skill for Claude Code
set -e

SKILL_DIR="$HOME/.claude/skills/weekly-update"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ -d "$SKILL_DIR" ] || [ -L "$SKILL_DIR" ]; then
  echo "Warning: $SKILL_DIR already exists."
  echo "Back it up or remove it first, then re-run this script."
  exit 1
fi

mkdir -p "$HOME/.claude/skills"
ln -s "$SCRIPT_DIR" "$SKILL_DIR"

if [ ! -f "$SCRIPT_DIR/config.yaml" ]; then
  cp "$SCRIPT_DIR/config.example.yaml" "$SCRIPT_DIR/config.yaml"
  echo "Created config.yaml from template."
  echo "Edit $SKILL_DIR/config.yaml with your details before using the skill."
else
  echo "config.yaml already exists, skipping."
fi

echo ""
echo "Installed! The skill is now available as /weekly-update in Claude Code."
echo ""
echo "Next steps:"
echo "  1. Edit $SKILL_DIR/config.yaml with your username, team, and projects"
echo "  2. Run /weekly-update in Claude Code"
