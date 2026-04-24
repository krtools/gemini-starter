#!/usr/bin/env bash

# Installs the user-level Gemini CLI config into ~/.gemini/.
# Safe by default: backs up anything it would overwrite, never deletes.

set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
DEST_DIR="${HOME}/.gemini"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"

echo "Installing Gemini CLI user config"
echo "  from: $SRC_DIR"
echo "  to:   $DEST_DIR"
echo

mkdir -p "$DEST_DIR/agents" "$DEST_DIR/skills"

# Back up a file if it exists, then copy the source in its place.
install_file() {
  local src="$1"
  local dest="$2"
  if [ -f "$dest" ]; then
    local backup="${dest}.backup.${TIMESTAMP}"
    cp "$dest" "$backup"
    echo "  backed up existing: $dest → $backup"
  fi
  cp "$src" "$dest"
  echo "  installed: $dest"
}

# settings.json needs special handling — user may have auth config in theirs.
# We don't merge JSON; we just back up and leave ours. User decides whether to merge.
if [ -f "$DEST_DIR/settings.json" ]; then
  echo "Existing settings.json found."
  echo "Backing up to settings.json.backup.${TIMESTAMP}; merge manually if needed."
  cp "$DEST_DIR/settings.json" "$DEST_DIR/settings.json.backup.${TIMESTAMP}"
fi
install_file "$SRC_DIR/settings.json" "$DEST_DIR/settings.json"

install_file "$SRC_DIR/GEMINI.md" "$DEST_DIR/GEMINI.md"

# Agents: each agent file gets individual backup handling.
echo "Installing agents..."
for agent in "$SRC_DIR/agents"/*.md; do
  name="$(basename "$agent")"
  install_file "$agent" "$DEST_DIR/agents/$name"
done

# Skills: copy whole directories. Back up any existing same-named skill dir.
echo "Installing skills..."
for skill_dir in "$SRC_DIR/skills"/*/; do
  skill_name="$(basename "$skill_dir")"
  target="$DEST_DIR/skills/$skill_name"
  if [ -d "$target" ]; then
    backup="${target}.backup.${TIMESTAMP}"
    mv "$target" "$backup"
    echo "  backed up existing skill: $target → $backup"
  fi
  cp -R "$skill_dir" "$target"
  echo "  installed skill: $target"
done

echo
echo "Done. If you had existing files, backups are timestamped with: $TIMESTAMP"
echo "Start a new Gemini CLI session for changes to take effect."
