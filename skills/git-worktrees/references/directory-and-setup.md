# Worktree directory selection and manual steps

## Directory priority

1. Existing `.worktrees/` (preferred if both exist)
2. Existing `worktrees/`
3. Preference in `CLAUDE.md` (`worktree` + `director`)
4. Ask user: `.worktrees/` vs `~/worktrees/<project-name>/`

## Gitignore safety

For project-local dirs:

```bash
git check-ignore -q .worktrees
```

If not ignored: add to `.gitignore`, commit, then proceed.

## Manual steps (when not using the script)

```bash
project=$(basename "$(git rev-parse --show-toplevel)")
git worktree add "$path" -b "$BRANCH_NAME"
cd "$path"
# setup: npm install / cargo build / pip install -r requirements.txt / go mod download
npm test  # or cargo test / pytest / go test ./...
```

If baseline tests fail: report and ask whether to proceed.
If pass: report path and readiness.

## Cleanup (from main repo)

```bash
git worktree remove <worktree-path>
git branch -d <feature-branch>  # if merged
```

Prefer `branch-completion` for structured land/discard.

## Quick reference

| Situation | Action |
|-----------|--------|
| `.worktrees/` exists | Use it (verify ignored) |
| `worktrees/` exists | Use it (verify ignored) |
| Both | Prefer `.worktrees/` |
| Neither | CLAUDE.md → ask |
| Not ignored | Add to `.gitignore` + commit |
| Baseline fail | Report + ask |
