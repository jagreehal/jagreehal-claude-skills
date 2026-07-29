# Design Principles Detail

## Fail-fast over fallbacks

```typescript
// WRONG
const name = user?.profile?.name ?? settings?.defaultName ?? 'Unknown';

// CORRECT
if (!user) throw new Error(`Expected user, got null. Context: userId=${userId}`);
if (!user.profile) throw new Error(`User ${user.id} has no profile`);
return user.profile.name;
```

Error format: `Expected [X]. Got [Y]. Context: [debugging info]`

## No type escape hatches

Forbidden without explicit approval: `any`, `as`, `as unknown as`, `@ts-ignore`, `@ts-expect-error`.

Prefer type guards, `unknown` + Zod, discriminated unions.

## Illegal states unrepresentable

```typescript
// WRONG
type Order = {
  status: string;
  shippedDate?: Date;
  cancelReason?: string;
};

// CORRECT
type Order =
  | { status: 'pending'; items: Item[] }
  | { status: 'shipped'; items: Item[]; shippedDate: Date; trackingNumber: string }
  | { status: 'cancelled'; items: Item[]; cancelReason: string };
```

## Domain names only

Forbidden generics: `data`, `info`, `item`, `utils`, `helpers`, `common`, `shared`, vague `manager`/`handler`/`processor`/`service`.

Use domain language: `OrderTotalCalculator`, `shipOrder`, `priceFormatter`.

## No code comments

Comments usually mean unclear code. Prefer named locals/functions.

Acceptable: `// TODO:` with ticket, license headers, complex regex (prefer named patterns).

## Immutability by default

Return new values; don't mutate inputs. Prefer `const`, spread, `map`/`filter`/`reduce`.

Mutation OK for local-only performance (building large arrays) — never mutate caller inputs.

## Feature envy

If a function uses another object's data more than its own, move the logic onto that object (Tell, Don't Ask).

## YAGNI

Don't build speculative interfaces. Add methods when requirements demand them.

## Object calisthenics (adapted)

- No `else` — early return
- Functions < 20 lines; files < 200 lines
- Prefer max 2 indentation levels — extract and flatten

## Integration

| Principle | Relates to |
|-----------|------------|
| Explicit deps | `fn-args-deps` |
| Type safety | `strict-typescript`, `validation-boundary` |
| Fail-fast | `result-types` (domain failures as `err`) |
| Immutability | Result values |
| No comments | `critical-peer` |

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "`??` is safer than throwing" | Buries the bug; fail fast with context. |
| "One `as` won't hurt" | Lies to the compiler. Use a guard. |
| "`data`/`utils` is fine" | Domain names carry intent. |
| "Generalize now to save time later" | YAGNI — guessed shapes rarely match. |
| "Comment easier than renaming" | Comments rot; names don't. |
| "Mutating the param is fine" | Until it isn't — return a new value. |

## Red flags

- `??` chains masking missing data
- `any` / `as` / `@ts-ignore` without approval
- Optional fields that should be a discriminated union
- Generic names; comments explaining unclear code
- Mutating inputs; `new X()` inside instead of inject
- Anemic entities; >20-line functions; deep nesting / needless `else`
