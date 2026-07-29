# Pattern Enforcement ESLint Config

## Architectural boundaries

```typescript
// WRONG
import { db } from '../infra/database';

// CORRECT
async function getUser(args, deps: { db: Database }) {
  return deps.db.findUser(args.userId);
}
```

**Simple:** `no-restricted-imports` blocking `**/infra/**` from domain.

**Better:** `eslint-plugin-boundaries`:

```javascript
settings: {
  'boundaries/elements': [
    { type: 'domain', pattern: 'src/domain/**' },
    { type: 'infra', pattern: 'src/infra/**' },
    { type: 'api', pattern: 'src/api/**' },
  ],
},
rules: {
  'boundaries/element-types': ['error', {
    default: 'disallow',
    rules: [
      { from: 'domain', allow: ['domain'] },
      { from: 'infra', allow: ['domain', 'infra'] },
      { from: 'api', allow: ['domain', 'infra', 'api'] },
    ],
  }],
},
```

## Object parameters

```bash
npm install -D eslint-plugin-prefer-object-params
```

```javascript
'prefer-object-params/prefer-object-params': 'error'
```

Ignores single-param functions, constructors, and tests by default.

## Server/client separation

```bash
npm install -D eslint-plugin-no-server-imports
```

```javascript
'no-server-imports/no-server-imports': ['error', {
  serverFilePatterns: ['**/*.server.ts', '**/server/**', '**/api/**'],
}],
// client globs:
'import/no-nodejs-modules': ['error', { allow: [] }],
```

## Complete starter config

```javascript
// eslint.config.mjs — see skill libraries for plugin packages
export default [
  js.configs.recommended,
  {
    files: ['**/*.{ts,tsx}'],
    languageOptions: {
      parser: tsparser,
      parserOptions: { project: './tsconfig.json' },
    },
    plugins: {
      '@typescript-eslint': tseslint,
      'prefer-object-params': preferObjectParams,
    },
    rules: {
      'no-restricted-imports': ['error', {
        patterns: [{
          group: ['**/infra/**'],
          message: 'Domain code must not import from infra.',
        }],
      }],
      'prefer-object-params/prefer-object-params': 'error',
      '@typescript-eslint/no-explicit-any': 'warn',
      'prefer-const': 'error',
      'no-var': 'error',
    },
  },
  {
    files: ['**/*.test.ts', '**/*.spec.ts'],
    rules: { 'prefer-object-params/prefer-object-params': 'off' },
  },
];
```

## Essential plugins

| Plugin | Purpose |
|--------|---------|
| `@typescript-eslint/eslint-plugin` | TS-aware rules |
| `eslint-plugin-import` | Broken/circular imports |
| `eslint-plugin-unused-imports` | Dead imports |
| `eslint-plugin-unicorn` | Modern safer patterns |
| `eslint-plugin-boundaries` | Layer boundaries |
| `eslint-plugin-prefer-object-params` | Object params |
| `eslint-plugin-no-server-imports` | Server/client split |
