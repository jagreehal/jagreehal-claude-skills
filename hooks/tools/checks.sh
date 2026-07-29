#!/usr/bin/env bash
#
# Stop hook: when Claude finishes a turn, typecheck + lint the project once.
# On failure, print the errors on stderr and exit 2 so Claude sees them and
# fixes the code before it's allowed to stop. On success, exit 0 silently.
#
# Why a Stop hook (not PostToolUse): PostToolUse fires after *every* edit, so a
# multi-file change re-runs the whole toolchain N times — slow, and it surfaces
# spurious "errors" mid-refactor before related edits land. Stop runs once, when
# the work is actually in a should-be-consistent state.
#
# Opt-in: set HOOK_RUN_TESTS=1 to also run the test suite (skipped by default
# because suites are slow and you rarely want them on every turn).

set -uo pipefail

# Read the Stop event payload once (JSON on stdin).
payload="$(cat)"

# Loop guard: if we're already inside a stop-hook continuation, don't block
# again — otherwise an unfixable failure would trap Claude forever.
if printf '%s' "$payload" | grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

# Run against the user's project, not the plugin dir.
cd "${CLAUDE_PROJECT_DIR:-$PWD}" || exit 0

# Only act on TypeScript projects.
[ -f package.json ] || exit 0
[ -f tsconfig.json ] || exit 0

# Precise script detection (no grep false-positives on package.json substrings).
has_script() {
  node -e 'const s=(require("./package.json").scripts)||{};process.exit(s[process.argv[1]]?0:1)' "$1" 2>/dev/null
}

errors=""

# run <label> <command...> — capture combined output; record last 40 lines on failure.
run() {
  local label="$1"; shift
  local out
  if ! out="$("$@" 2>&1)"; then
    errors+=$'\n'"### ${label} failed"$'\n'"$(printf '%s' "$out" | tail -40)"$'\n'
  fi
}

# Typecheck: prefer the project's script, else fall back to the locally-installed tsc.
if has_script typecheck; then
  run "typecheck (npm run typecheck)" npm --silent run typecheck
elif [ -x node_modules/.bin/tsc ]; then
  run "typecheck (tsc --noEmit)" node_modules/.bin/tsc --noEmit
fi

# Lint: only if the project defines a lint script.
if has_script lint; then
  run "lint (npm run lint)" npm --silent run lint
fi

# Tests: opt-in only.
if [ "${HOOK_RUN_TESTS:-0}" = "1" ] && has_script test; then
  run "tests (npm run test)" npm --silent run test
fi

if [ -n "$errors" ]; then
  {
    echo "🔴 Project checks failed — fix these before finishing:"
    printf '%s\n' "$errors"
  } >&2
  exit 2
fi

exit 0
