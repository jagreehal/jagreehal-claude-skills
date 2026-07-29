# Session setup and anti-patterns

## Setup ("create a plan" / "setup tasks")

Ask for task list, verification commands, constraints. Create:

**.claude/tasks.md**

```markdown
- [ ] Task 1: [exact user wording]
- [ ] Task 2: [exact user wording]
```

**.claude/requirements.md**

```markdown
## Verification
Before marking complete:
- `npm test` - all pass
- `npm run lint` - no errors
- `npm run build` - succeeds

## Task 1: [name]
- [specs]
- [constraints]
```

**.claude/session.md**

```markdown
**Current:** Task 1
**Status:** in progress

## Done
(none yet)

## Notes
- [context for resume]
```

## Anti-patterns

| Wrong | Right |
|-------|-------|
| Investigate codebase to discover progress | Read `session.md` first |
| Claim complete without VERIFY | Run all verification commands |
| `git commit` on behalf of user | Hand off; ask to mark complete |
| Auto-advance to next task | Wait for approval in AWAITING_COMMIT |
| TodoWrite / internal todos | `.claude/tasks.md` files |
| Read from skill directory | Project root `./.claude/session.md` after `pwd` |

## Path troubleshooting

"File not found" on continue → `pwd`, then read `./.claude/session.md` from project root.
