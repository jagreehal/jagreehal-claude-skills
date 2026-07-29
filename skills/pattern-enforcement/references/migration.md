# Pattern Enforcement Migration and Rationale

## Migrating existing codebases

`prefer-object-params` reports but does not auto-fix (call sites must update).

1. **Incremental:** start `'warn'`, fix file-by-file, then `'error'`.
2. **Codemod:** jscodeshift transforms for 2+ positional params → object pattern.
3. **Agents:** batch-refactor with clear rules once the lint rule is on for new code.

Keep the rule enabled so new violations cannot land while old ones are tracked.

## Why rules matter for AI

Prompting is probabilistic. A failing lint rule is deterministic: lint fails, agent fixes. Constrain agents with linters, types, tests, and CI.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "Docs in CLAUDE.md are enough" | Opt-in; agents skip without consequence. Rules are mandatory. |
| "`'warn'` so it doesn't block" | Warnings are ignored. Mandatory patterns are `'error'`. |
| "Boundaries are too strict" | Unclear layering — define elements; the rule documents architecture. |
| "Positional params fine for two args" | Two becomes five; object params stay self-documenting. |
| "Can't migrate everything at once" | Incremental + rule on for new code. |
| "AI usually follows the pattern" | "Usually" ≠ always. Lint makes it deterministic. |

## Red flags

- Patterns only in docs, no lint rule
- Mandatory patterns as `'warn'`
- Domain importing `**/infra/**`
- Three+ positional parameters
- Server modules in client bundles / missing `no-nodejs-modules`
- CI not failing on ESLint errors
