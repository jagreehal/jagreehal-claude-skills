# Debugging protocol details

## Anti-pattern

```
Problem → "Maybe race" → random change → still broken → "Maybe cache" → more thrash
```

Cause: insufficient data. Debug blind.

## Capture the symptom

```typescript
/*
Symptom: getUser returns err('DB_ERROR')
Expected: ok(user) with { id: '123', name: 'Alice' }
Actual: err('DB_ERROR')
Context: userId='123', environment=test, after migration
Error message: "Connection refused to localhost:5432"
*/
```

Capture: exact error (copy-paste), expected vs actual, inputs, environment.

## Instrument before hypothesizing

Log at entry, external calls, conditionals, transforms, error paths, exit:

```typescript
async function getUser(
  args: { userId: string },
  deps: GetUserDeps
): Promise<Result<User, 'NOT_FOUND' | 'DB_ERROR'>> {
  deps.logger.debug('getUser called', { userId: args.userId });
  try {
    const user = await deps.db.findUser(args.userId);
    deps.logger.debug('db.findUser returned', {
      userId: args.userId,
      found: !!user,
    });
    if (!user) {
      deps.logger.info('User not found', { userId: args.userId });
      return err('NOT_FOUND');
    }
    return ok(user);
  } catch (error) {
    deps.logger.error('Database error in getUser', {
      userId: args.userId,
      error: error instanceof Error ? error.message : String(error),
      stack: error instanceof Error ? error.stack : undefined,
    });
    return err('DB_ERROR');
  }
}
```

| Point | What to log |
|-------|-------------|
| Function entry | Args, relevant deps state |
| External calls | Request params, before and after |
| Conditionals | Branch taken, why |
| Transformations | Input/output shape |
| Error paths | Full error object, context |
| Function exit | Return value, duration |

## OpenTelemetry for complex flows

```typescript
import { trace } from 'autotel';

return trace('processOrder', { orderId: args.orderId }, async (span) => {
  span.setAttribute('order.id', args.orderId);
  const validationResult = await trace('validateOrder', async () =>
    validateOrder(args, deps)
  );
  if (!validationResult.ok) {
    span.setAttribute('error.type', validationResult.error);
    return validationResult;
  }
  return processPayment({ order: validationResult.value }, deps);
});
```

## Evidence-based hypothesis

```
Evidence: db.findUser threw "Connection refused to localhost:5432"
Hypothesis: Database connection failed
Test: Check DB running and connection string — one change
```

Hypothesis must: rest on observed data, explain all symptoms, be testable with one change.

## One change at a time

WRONG: change connection string AND retry AND timeout → "works" (which fix?).
RIGHT: check DB (down) → start DB → retest → root cause known.

## Result and workflow debugging

Log every `err()` return with context. For `createWorkflow()`, log each step in/out. For `step.try()`, log the raw exception in `onError` before conversion.

Verify mocks: log mock config, calls, and return values when tests fail unexpectedly.

## Failing-test instrumentation

1. Log test setup and deps config.
2. Log call args.
3. Log result before assert.
4. After failure, dump `mock.calls`.

## Decision tree

```
Exact failure point known? NO → entry/exit logs
Inputs known? NO → log args/deps
Path known? NO → log conditionals
External returns known? NO → log before/after deps
Error details known? NO → log full stack
YES → hypothesis from evidence → ONE change
```

## Symptom → instrumentation

| Symptom | Add |
|---------|-----|
| Wrong return | Log every return |
| Never called | Log caller and callee entry |
| External fails | Log request and response |
| Intermittent | Timestamps and state |
| Local pass / CI fail | Environment, deps versions |
| Unexpected `err()` | Log every `err()` return |

## Production traces

Find by `traceId` → walk spans → check `error.type` / message → correlate logs. Prefer existing Jaeger/Honeycomb spans over re-instrumenting.

## Anti-patterns

| Wrong | Right |
|-------|-------|
| "Probably a race" | Add timestamps; see order |
| "Maybe mock broken" | Log what mock returns |
| Change A+B+C | Change A → test → B → test |
| Delete all logging when "fixed" | Keep structured logs; drop debug-only |
| Assume name = behavior | Log actual return |

## Rationalizations

| Excuse | Reality |
|--------|---------|
| Simple issue, skip process | Simple issues have root causes |
| Emergency, no time | Systematic is faster than thrash |
| Try this first, then investigate | First fix sets the pattern |
| Multiple fixes save time | Can't isolate; causes new bugs |
| I see the problem | Symptom ≠ root cause |
| One more attempt (after 2+) | 3+ failures → architecture question |
