#!/usr/bin/env bash
# Shared test setup.
# Each test creates a throwaway bare "remote" + a clone, and shims tmux so we
# don't actually attach to a session during CI.

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  TMPROOT="$(mktemp -d)"
  export TMPROOT REPO_ROOT

  # Bare remote.
  git init --bare --initial-branch=main "$TMPROOT/remote.git" >/dev/null

  # Clone + initial commit on main.
  git clone "$TMPROOT/remote.git" "$TMPROOT/clone" >/dev/null 2>&1
  pushd "$TMPROOT/clone" >/dev/null
  echo "hello" > README.md
  git add README.md
  git commit -m "initial" >/dev/null
  git push -u origin main >/dev/null 2>&1
  popd >/dev/null

  # Fake tmux: write each invocation to a log and exit 0 instead of attaching.
  mkdir -p "$TMPROOT/shims"
  cat > "$TMPROOT/shims/tmux" <<'EOF'
#!/usr/bin/env bash
echo "tmux $*" >> "$TMPROOT/tmux.log"
# `has-session` should return non-zero unless the log already records a `new -s NAME`
if [[ "${1:-}" == "has-session" ]]; then
  name="$3"
  grep -q "new -s $name " "$TMPROOT/tmux.log" 2>/dev/null && exit 0 || exit 1
fi
exit 0
EOF
  chmod +x "$TMPROOT/shims/tmux"

  export PATH="$TMPROOT/shims:$REPO_ROOT/bin:$PATH"
  cd "$TMPROOT/clone"
}

teardown() {
  rm -rf "$TMPROOT"
}
