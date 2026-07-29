# Mutation Testing — Setup

## Inspect

```bash
rg --files | rg '(^|/)(package.json|stryker\.config\.(mjs|cjs|js|json)|stryker\.conf\.(js|json))$'
git diff main...HEAD --name-only
```

Substitute the real base branch if not `main`.

## Known-good Vitest config

```json
{
  "$schema": "./node_modules/@stryker-mutator/core/schema/stryker-schema.json",
  "testRunner": "vitest",
  "plugins": ["@stryker-mutator/vitest-runner"],
  "coverageAnalysis": "perTest",
  "reporters": ["html", "clear-text", "progress"],
  "mutate": ["src/**/*.ts", "!src/**/*.test.ts", "!src/**/*.spec.ts", "!src/**/*.d.ts"],
  "ignorePatterns": ["reports"]
}
```

- Prefer the project runner plugin; command runner only if nothing tighter exists.
- Consider `@stryker-mutator/typescript-checker` so invalid mutants don't waste time.
- Vitest Browser Mode: Stryker targets Node projects — scope `mutate` to Node-covered source or the Node project in a multi-project setup.
- Keep changes reviewable: deps, config, scripts, `.gitignore` for temp/report dirs.

## Scripts

```json
{
  "scripts": {
    "mutation": "stryker run",
    "mutation:incremental": "stryker run --incremental",
    "mutation:diff": "node scripts/stryker-diff.mjs main"
  }
}
```

`mutation:diff` helper: take base (default `main`) → `git diff --name-only --diff-filter=ACMRTUXB <base>...HEAD` → keep production files → exclude tests/fixtures/generated/`.d.ts`/build → `stryker run --incremental --force --mutate <files>` → clear exit when nothing to mutate.

One-liner:

```bash
CHANGED=$(git diff --name-only --diff-filter=ACMRTUXB main...HEAD -- '*.ts' '*.tsx' | grep -Ev '(^|/)(__tests__|tests?|fixtures|generated)/|\.(test|spec|d)\.' | paste -sd, -)
test -n "$CHANGED" && npx stryker run --incremental --force --mutate "$CHANGED"
```

Line-range for a survivor:

```bash
npx stryker run --incremental --force --mutate src/pricing.ts:42-57
```

## Triage categories

| Category | Meaning | Action |
|----------|---------|--------|
| Killed | Tests failed | None |
| Survived | Tests passed | Strengthen the assertion **or** change the input, unless equivalent |
| No Coverage | Untouched | Add behavior test |
| Equivalent | Same observable behavior | Note; skip |

## Timing

```
TDD increments: RED → GREEN → REFACTOR (no harness)
PR gate: mutation:diff → kill survivors → re-run scoped → report
```
