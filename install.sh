#!/usr/bin/env sh
# Install the fused rule globally for Claude Code and Antigravity.
# Usage: sh ./install.sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
SRC="$SCRIPT_DIR/rule.md"
if [ ! -f "$SRC" ]; then
  echo "Missing rule file: $SRC" >&2
  exit 1
fi

install_one() {
  dst="$1"
  mkdir -p "$(dirname "$dst")"
  if [ -f "$dst" ]; then
    if cmp -s "$SRC" "$dst"; then
      echo "OK    already up to date: $dst"
      return
    fi
    cp "$dst" "$dst.bak"
    echo "INFO  backed up previous file to $dst.bak"
  fi
  cp "$SRC" "$dst"
  echo "OK    installed $dst"
}

install_one "$HOME/.claude/CLAUDE.md"
install_one "$HOME/.gemini/AGENTS.md"
