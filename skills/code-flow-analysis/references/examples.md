# Code-flow examples and pattern integration

## Diagram shape

```
Event: POST /users/:id
  ↓ (args: { userId: string })
Handler.getUser() [src/api/handlers.ts:45]
  ↓ (validates with Zod)
getUser(args, deps) [src/domain/get-user.ts:12]
  ↓ (deps: { db, logger })
deps.db.findUser() [src/infra/database.ts:89]
  ↓ (returns: User | null)
Result check [src/domain/get-user.ts:28] ← error here
  ↓ (if null) → err('NOT_FOUND')
  ↓ (if user) → ok(user)
resultToResponse() [src/api/handlers.ts:67]
```

Keep 5-15 lines. Show `fn(args, deps)`, `ok`/`err`, workflow steps, error mark, relevant data.

## fn(args, deps)

Trace which args/deps each function receives and where wiring happens. Different deps between `getUser` and `createUser` is expected — each declares only what it uses.

## Result propagation

```
getUser() → Result<User, 'NOT_FOUND' | 'DB_ERROR'>
  ↓
step(() => getUser(...)) → unwraps; err short-circuits; ok continues
```

## Workflow composition

```
workflow(async (step) => {
  const user = await step(() => getUser(...));
  const posts = await step(() => getPosts(...)); // skipped if prior err
  return { user, posts };
})
```

## Bug-fix example

WRONG: "Add retry to getUser" without tracing.
RIGHT: Trace entry → `getUser` → catch at file:line returning `DB_ERROR` with timeout message → ask whether to distinguish timeout vs connection or place timeout at workflow (`resilience`).

## Feature example

WRONG: Add email validation inside `createUser`.
RIGHT: Trace shows Zod already at boundary (`validation-boundary`) → add email rule to the schema at file:line.

## Quick reference

| Situation | Trace |
|-----------|-------|
| Bug fix | Error location, Result flow, deps chain |
| Feature | Entry, function chain, where to add |
| Refactor | Current flow, caller impact |
| Performance | Slow path, external calls, workflow steps |

## Rationalizations

| Excuse | Reality |
|--------|---------|
| I already know the flow | 5-line diagram costs nothing |
| Tracing slows me down | Wrong first fix costs more |
| Small change | Wrong place still breaks flow |
| Trace if first fix fails | First fix sets the pattern |
