# Changelog

## 0.1.0 — initial release

- `ship NAME`: create or attach a worktree off latest `origin/main`, in a tmux session named `<repo>-<NAME>`.
- `ships`: list every worktree of the current repo.
- `land [NAME]`: remove the named worktree (or the current one if no arg), its branch, and its tmux session.
- Configurable via `SHIP_SPAWN`, `SHIP_BASE_BRANCH`, `SHIP_REMOTE`, `SHIP_WORKTREE_DIR`.
- POSIX-ish bash; requires `git`, `tmux`, `bash` ≥ 4.
