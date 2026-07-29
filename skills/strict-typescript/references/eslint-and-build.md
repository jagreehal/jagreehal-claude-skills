# ESLint, Build, and Rationalizations

## ESLint enforcement

```javascript
{
  extends: ['plugin:@typescript-eslint/strict-type-checked'],
  rules: {
    '@typescript-eslint/no-explicit-any': 'error',
    '@typescript-eslint/no-unsafe-argument': 'error',
    '@typescript-eslint/no-unsafe-assignment': 'error',
    '@typescript-eslint/no-unsafe-call': 'error',
    '@typescript-eslint/no-unsafe-member-access': 'error',
    '@typescript-eslint/no-unsafe-return': 'error',
    '@typescript-eslint/consistent-type-assertions': ['error', { assertionStyle: 'never' }],
    '@typescript-eslint/no-non-null-assertion': 'error'
  }
}
```

Architectural import boundaries: see `pattern-enforcement`.

## Avoid barrel files

```typescript
// WRONG
export * from './user';

// CORRECT
import { User } from './user';
```

## Diagnostics and monorepos

```bash
tsc --extendedDiagnostics
```

```json
{ "references": [{ "path": "./packages/shared" }, { "path": "./packages/api" }] }
```

## Build tools

| Tool | Use for |
|------|---------|
| Vite | Apps, HMR |
| tsup/esbuild | Libraries |
| tsc | Type checking always |

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "`strict: true` is enough" | Index access, optionals, and `JSON.parse` stay unsafe. |
| "I'll cast with `as` for now" | Hides mismatches until runtime. Use guards or Zod. |
| "`noUncheckedIndexedAccess` is noisy" | Those checks are latent bugs. |
| "Enums are fine" | They emit JS; prefer `as const` objects. |
| "Branded types are overkill" | Free catch for UserId/PostId swaps. |
| "Barrels keep imports tidy" | Hurt tree-shaking; breed cycles. |

## Red flags

- Only `strict: true`, no supplementary flags
- `as` / `any` outside test fixtures
- `@ts-ignore` without explanation
- `enum` or parameter properties
- Unvalidated `JSON.parse` into logic
- Barrel-only `index.ts` re-exports
- Type-safety ESLint rules as `'warn'`
