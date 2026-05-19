#!/usr/bin/env bash
# Shared helpers for ship-worktree.

ship_check_deps() {
  local cmd
  for cmd in "$@"; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      echo "ship: missing dependency '$cmd'" >&2
      exit 127
    fi
  done
}

# Tmux session name = "<repo-dir>-<worktree-name>".
# Keeps `ship NAME` in two repos from colliding on a shared session.
ship_session_name() {
  printf '%s-%s' "$(basename "$1")" "$2"
}

# Resolve the main repo directory (the parent of .git when in the primary
# checkout, or the original primary's parent when called from a worktree).
ship_main_repo() {
  local common
  common="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" || return 1
  dirname "$common"
}

ship_worktree_dir() {
  printf '%s/%s' "$1" "${SHIP_WORKTREE_DIR:-.worktrees}"
}
