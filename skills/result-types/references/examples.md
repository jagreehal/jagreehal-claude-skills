# Result Types Examples

## Core Result shape

```typescript
type Result<T, E> =
  | { ok: true; value: T }
  | { ok: false; error: E };

type AsyncResult<T, E> = Promise<Result<T, E>>;

const ok = <T>(value: T): Result<T, never> => ({ ok: true, value });
const err = <E>(error: E): Result<never, E> => ({ ok: false, error });
```

## Signature truth

```typescript
// WRONG - Signature lies
async function getUser(args): Promise<User> {
  const user = await deps.db.findUser(args.userId);
  if (!user) throw new Error('User not found');
  return user;
}

// CORRECT
async function getUser(args, deps): Promise<Result<User, 'NOT_FOUND' | 'DB_ERROR'>> {
  try {
    const user = await deps.db.findUser(args.userId);
    return user ? ok(user) : err('NOT_FOUND');
  } catch {
    return err('DB_ERROR');
  }
}
```

## createWorkflow composition

```typescript
import { createWorkflow } from '@jagreehal/workflow';

const loadUserData = createWorkflow({ getUser, getPosts, enrichUser });

const result = await loadUserData(async (step) => {
  const user = await step(() => getUser({ userId }, deps));
  const posts = await step(() => getPosts({ userId: user.id }, deps));
  const enriched = await step(() => enrichUser({ user, posts }, deps));
  return { user: enriched };
});
```

- `step()` — Result-returning functions (short-circuits on `err`)
- `step.try()` — throwing third-party/built-in code with error mapping
- `step.fromResult()` — Result functions when you need to remap errors

```typescript
const config = await step.try(
  () => JSON.parse(user.configJson),
  { error: 'INVALID_CONFIG' as const }
);

const response = await step.fromResult(
  () => callProvider(input),
  {
    onError: (e) => ({
      type: 'PROVIDER_FAILED' as const,
      provider: e.provider,
      code: e.code,
    }),
  }
);
```

## Map Result to HTTP at boundary

```typescript
const errorToStatus: Record<string, number> = {
  NOT_FOUND: 404,
  UNAUTHORIZED: 401,
  FORBIDDEN: 403,
  VALIDATION_FAILED: 400,
  CONFLICT: 409,
};

function resultToResponse<T, E extends string>(result: Result<T, E>, res: Response): Response {
  if (result.ok) return res.status(200).json(result.value);
  const status = errorToStatus[result.error] ?? 500;
  return res.status(status).json({ error: result.error, code: result.error });
}
```

## Exhaustive handling

```typescript
if (!result.ok) {
  switch (result.error) {
    case 'NOT_FOUND':
      return res.status(404).json({ error: 'User not found' });
    case 'DB_ERROR':
    case 'FETCH_ERROR':
      return res.status(500).json({ error: 'Internal error' });
    // Compiler errors if a case is missing
  }
}
```

## Error type shapes

```typescript
// String literals
type AppError = 'NOT_FOUND' | 'UNAUTHORIZED' | 'DB_ERROR';

// Discriminated unions
type AppError =
  | { type: 'NOT_FOUND'; resource: string }
  | { type: 'VALIDATION'; field: string; message: string }
  | { type: 'DB_ERROR'; query: string };

// Const objects (runtime + type)
const Errors = { NOT_FOUND: 'NOT_FOUND', DB_ERROR: 'DB_ERROR' } as const;
type AppError = (typeof Errors)[keyof typeof Errors];
```
