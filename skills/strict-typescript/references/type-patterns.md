# Type Patterns and Narrowing

## ts-reset

```bash
npm install -D @total-typescript/ts-reset
```

```typescript
// reset.d.ts
import "@total-typescript/ts-reset";
```

`JSON.parse` becomes `unknown`; `filter(Boolean)` narrows correctly.

## Narrowing — never `as`

```typescript
// WRONG
const user = data as User;

// CORRECT — type guard
function isUser(x: unknown): x is User {
  return typeof x === 'object' && x !== null && 'id' in x;
}

// CORRECT — discriminated union
type ApiResponse =
  | { status: 'success'; data: User }
  | { status: 'error'; message: string };

// CORRECT — Zod
const user = UserSchema.parse(data);
```

## satisfies and as const

```typescript
const routes = {
  home: { path: '/', handler: () => {} },
} satisfies Record<string, Route>;

const ROLES = ['admin', 'user', 'guest'] as const;
type Role = (typeof ROLES)[number];
```

## type-fest

```typescript
import type { Simplify, SetRequired, PartialDeep, ReadonlyDeep } from 'type-fest';

type UserWithPosts = Simplify<User & { posts: Post[] }>;
type CreateUserArgs = SetRequired<Partial<User>, 'email' | 'name'>;
type UserPatch = PartialDeep<User>;
type ImmutableUser = ReadonlyDeep<User>;
```

## Branded types

```typescript
type UserId = string & { __brand: 'UserId' };
type PostId = string & { __brand: 'PostId' };
getUser(postId);  // ERROR
```

Prefer Zod `.brand<>()` at boundaries (`validation-boundary`).

## Template literal / conditional / mapped

```typescript
type Endpoint = `${'GET' | 'POST'} /${string}`;

type ApiResponse<T> = T extends Error
  ? { success: false; error: T }
  : { success: true; data: T };

type Getters<T> = {
  [K in keyof T as `get${Capitalize<string & K>}`]: () => T[K];
};
```

## DX

- Total TypeScript VS Code extension for readable errors
- `// ^?` type queries in editor for truthful samples
