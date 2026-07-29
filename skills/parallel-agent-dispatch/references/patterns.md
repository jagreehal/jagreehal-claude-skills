# Parallel dispatch patterns

## When to parallelize

Dispatch concurrent agents only when work is independent: no shared mutable state, no ordering dependency, no agent needing another's output.

| Safe to parallelize | Keep sequential |
|---|---|
| Independent bugs in separate modules | Steps where one's output feeds the next |
| Unrelated research questions | Edits to the same file or shared state |
| Per-package monorepo work | Migrations that assume earlier steps landed |

When mutating files in parallel, isolate with `git-worktrees`.

## Agent brief template

```markdown
Fix the 3 failing tests in src/auth/user-auth.test.ts:

1. "should validate JWT token" — expects valid token, gets null
2. "should reject expired token" — not rejecting expired
3. "should refresh token" — refresh returns old token

Your task:
1. Read the test file; understand what each test verifies
2. Identify root cause — timing, logic, or configuration?
3. Fix the actual issue, not just make tests pass

Do NOT increase timeouts.

Return: summary of root cause and what you fixed.
```

Each brief needs: Goal, Scope (and what NOT to touch), Inputs, Return contract.

## Trust but verify

A sub-agent "done" is a claim. Confirm with `verification-before-completion` before integrating.

## Mistakes

| Mistake | Fix |
|---------|-----|
| Scope too broad | One file/subsystem, not "all tests" |
| No context | Include error messages |
| No constraints | Specify what NOT to change |
| Vague output | Request a specific summary format |
| Related failures split | Investigate as one first |
