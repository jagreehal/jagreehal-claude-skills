# Branch completion options

## Option table

| Option | Merge | Push | Keep worktree | Cleanup branch |
|--------|-------|------|---------------|----------------|
| 1. Merge locally | yes | — | — | yes |
| 2. Create PR | — | yes | yes | — |
| 3. Keep as-is | — | — | yes | — |
| 4. Discard | — | — | — | yes (force) |

## Option 1: Merge locally

```bash
git checkout <base-branch>
git pull
git merge <feature-branch>
npm test   # verify on merged result
git branch -d <feature-branch>
git worktree remove <worktree-path>
```

## Option 2: Push and create PR

```bash
git push -u origin <feature-branch>
gh pr create --title "<title>" --body "$(cat <<'EOF'
## Summary
- [Changes]

## Test Plan
- [ ] [Verification steps]
EOF
)"
```

Keep worktree for PR iteration. Report the PR URL.

## Option 3: Keep as-is

Report: "Keeping branch \<name\>. Worktree preserved at \<path\>." Do not remove the worktree.

## Option 4: Discard

Confirm first:

```
This will permanently delete:
- Branch <name>
- All commits: <commit-list>
- Worktree at <path>

Type 'discard' to confirm.
```

Wait for the exact word `discard`. Then:

```bash
git checkout <base-branch>
git branch -D <feature-branch>
git worktree remove <worktree-path>
```

## Presentation template

```
Implementation complete. What would you like to do?

1. Merge back to <base-branch> locally
2. Push and create a Pull Request
3. Keep the branch as-is (handle later)
4. Discard this work

Which option?
```
