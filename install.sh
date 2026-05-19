#!/usr/bin/env bash
# install.sh — append ship-worktree/bin to PATH in the user's shell rc.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LINE="export PATH=\"$REPO_DIR/bin:\$PATH\""

shell_name="$(basename "${SHELL:-/bin/bash}")"
case "$shell_name" in
  zsh)  rc="$HOME/.zshrc" ;;
  bash) rc="$HOME/.bashrc" ;;
  *)    echo "install: unsupported shell '$shell_name' — add this line to your rc manually:"; echo "  $LINE"; exit 0 ;;
esac

if [[ -f "$rc" ]] && grep -Fq "$REPO_DIR/bin" "$rc"; then
  echo "install: $rc already references $REPO_DIR/bin — nothing to do"
  exit 0
fi

{
  echo ""
  echo "# ship-worktree"
  echo "$LINE"
} >> "$rc"

echo "install: appended PATH entry to $rc"
echo "         reload with 'exec $shell_name' or open a new terminal"
