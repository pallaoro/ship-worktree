#!/usr/bin/env bats

load helpers

@test "ship creates a worktree off origin/main" {
  run ship feature-x
  [ "$status" -eq 0 ]
  [ -d "$TMPROOT/clone/.worktrees/feature-x" ]
  pushd "$TMPROOT/clone/.worktrees/feature-x" >/dev/null
  [ "$(git rev-parse --abbrev-ref HEAD)" = "feature-x" ]
  popd >/dev/null
}

@test "ship uses a per-repo tmux session name" {
  run ship feature-x
  [ "$status" -eq 0 ]
  grep -q 'tmux new -s clone-feature-x' "$TMPROOT/tmux.log"
}

@test "second ship of same name attaches existing session" {
  run ship feature-x
  [ "$status" -eq 0 ]
  run ship feature-x
  [ "$status" -eq 0 ]
  grep -q 'tmux attach -t clone-feature-x' "$TMPROOT/tmux.log"
}

@test "land removes the named worktree, branch, and session" {
  run ship feature-x
  [ "$status" -eq 0 ]
  run land feature-x
  [ "$status" -eq 0 ]
  [ ! -d "$TMPROOT/clone/.worktrees/feature-x" ]
  ! git -C "$TMPROOT/clone" show-ref --verify --quiet refs/heads/feature-x
}

@test "ship refuses when origin fetch fails" {
  # Break the remote URL.
  git -C "$TMPROOT/clone" remote set-url origin "$TMPROOT/does-not-exist.git"
  run ship feature-y
  [ "$status" -ne 0 ]
  [[ "$output" == *"refusing to create a worktree from stale state"* ]]
}

@test "SHIP_WORKTREE_DIR overrides the worktree location" {
  SHIP_WORKTREE_DIR=custom-wt run ship feature-z
  [ "$status" -eq 0 ]
  [ -d "$TMPROOT/clone/custom-wt/feature-z" ]
}
