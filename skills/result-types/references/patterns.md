# Result Types Patterns

## Error grouping at scale

Avoid unbounded "type walls". Group by domain:

```typescript
type DatabaseError = 'DB_ERROR' | 'DB_CONNECTION_FAILED' | 'DB_TIMEOUT';
type NetworkError = 'FETCH_ERROR' | 'HTTP_TIMEOUT' | 'RATE_LIMITED';
type BusinessError = 'NOT_FOUND' | 'VALIDATION_FAILED' | 'UNAUTHORIZED';
type AppError = DatabaseError | NetworkError | BusinessError;

// Or richer discriminated unions
type AppError =
  | { type: 'DATABASE'; code: 'CONNECTION_FAILED' | 'TIMEOUT' | 'QUERY_FAILED' }
  | { type: 'NETWORK'; code: 'TIMEOUT' | 'RATE_LIMITED' | 'UNREACHABLE' }
  | { type: 'BUSINESS'; code: 'NOT_FOUND' | 'VALIDATION_FAILED' };
```

## When throwing is still right

Throw only for invariant violations, corrupted process state, or truly unrecoverable situations:

```typescript
if (!user) throw new Error('Unreachable: user should exist after insert');
```

### asserts for type narrowing

```typescript
function assertUser(user: User | null): asserts user is User {
  if (!user) throw new Error('Invariant violated: user must exist');
}

const user = await deps.db.findUser(userId);
assertUser(user);  // user is User afterwards
```

Use `asserts` after inserts, config load, or state transitions. Do not use for normal business failures.

## Quick reference

| Situation | Use |
|-----------|-----|
| Domain failure (not found, validation) | Result |
| Infrastructure failure (recoverable) | Result |
| Programmer error | throw |
| Corrupted state | throw |

## Layer sketch

```
Handlers / Routes  -> map Result -> HTTP
Business Logic     -> createWorkflow + step
Core Functions     -> fn(args, deps): Result<T, E>
Infrastructure     -> catch exceptions, return Results
```

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "Throwing is less boilerplate" | Visibility is the point; `createWorkflow` removes ceremony. |
| "I'll catch at the top" | Top catch can't distinguish 404 from DB outage mid-pipeline. |
| "Not found → return null" | Collapses distinct failures; use `err('NOT_FOUND')`. |
| "Error union is huge" | Group by domain or use discriminated unions. |
| "Third-party throws, so try/catch everywhere" | Bridge once with `step.try()`. |
| "Throw for validation too" | Expected failures are Results; throw only for invariants. |

## Red flags

- `Promise<User>` that throws on not-found
- try/catch scattered in business logic
- `null`/`undefined` for distinct failures
- Single `catch (e)` swallowing unrelated modes
- `throw new Error('not found')` for recoverable cases
- HTTP status mapping duplicated across handlers
- Unbounded error unions with no grouping
