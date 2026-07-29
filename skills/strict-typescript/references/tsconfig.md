# Required tsconfig and Flag Explanations

## Required tsconfig.json

```json
{
  "compilerOptions": {
    "target": "ES2024",
    "module": "ESNext",
    "moduleResolution": "bundler",

    "strict": true,
    "noUncheckedIndexedAccess": true,
    "exactOptionalPropertyTypes": true,

    "verbatimModuleSyntax": true,
    "erasableSyntaxOnly": true,

    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "noFallthroughCasesInSwitch": true,
    "noUncheckedSideEffectImports": true,

    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true
  }
}
```

## noUncheckedIndexedAccess

`arr[0]` is `T | undefined`, not `T`. Narrow before use.

## exactOptionalPropertyTypes

`{ id?: string }` means key missing — not `id: undefined`.

## erasableSyntaxOnly (TS 5.8+)

Forbidden: `enum`, constructor parameter properties (`constructor(public name: string)`).

Prefer:

```typescript
const Status = { Active: 'active', Inactive: 'inactive' } as const;
type Status = (typeof Status)[keyof typeof Status];
```

## verbatimModuleSyntax

Forces `import type` for types — critical for `fn(args, deps)` so domain does not runtime-import infra.

## noUncheckedSideEffectImports

Side-effect imports (`import "./polyfills"`) must resolve or the compiler errors — prevents silent ghost imports.

## Why stricter flags help performance

`verbatimModuleSyntax` and `erasableSyntaxOnly` reduce compiler heuristics (type-only vs runtime, emit needs). Stricter, more explicit code compiles faster. Native compiler (tsgo) benefits from the same explicitness.
