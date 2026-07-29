# Resilience Patterns

## Retry at workflow level only

```typescript
// WRONG — retry inside function
async function getUser(args, deps) {
  let attempts = 0;
  while (attempts < 3) {
    try { return await deps.db.findUser(args.userId); }
    catch { attempts++; }
  }
}

// CORRECT — clean function + workflow retry
async function getUser(args, deps) {
  const user = await deps.db.findUser(args.userId);
  return user ? ok(user) : err('NOT_FOUND');
}

const result = await workflow(async (step) => {
  return step.retry(
    () => getUser({ userId }, deps),
    { attempts: 3, backoff: 'exponential' }
  );
});
```

## Never double-retry

`3 (API) × 3 (Service) × 3 (DB) = 27` attempts — DDoS your own infra. Retry at ONE layer.

## Only retry transient errors

| Error | Retry? |
|-------|--------|
| `TIMEOUT`, `CONNECTION_ERROR`, `RATE_LIMITED` | Yes |
| `NOT_FOUND`, `UNAUTHORIZED`, `VALIDATION_FAILED` | No |

```typescript
await step.retry(() => fetchFromApi(), {
  attempts: 3,
  retryOn: (error) =>
    ['TIMEOUT', 'CONNECTION_ERROR', 'RATE_LIMITED'].includes(error),
});
```

## Never retry non-idempotent writes without a key

```typescript
// DANGEROUS
await step.retry(() => chargeCard(amount), { attempts: 3 });

// SAFE — with idempotency key
await step.retry(
  () => chargeCard(amount, { idempotencyKey }),
  { attempts: 3 }
);
```

## Timeouts + jitter

```typescript
await step.withTimeout(() => slowOperation(), { ms: 2000 });

await step.retry(() => fetchData(), {
  attempts: 3,
  backoff: 'exponential',
  jitter: true,
  timeout: { ms: 2000 },  // per attempt
});
```

## Full example

```typescript
const loadUser = createWorkflow({ getUser });

const result = await loadUser(async (step) => {
  return step.retry(
    () => getUser({ userId }, deps),
    {
      attempts: 3,
      backoff: 'exponential',
      initialDelay: 100,
      maxDelay: 2000,
      jitter: true,
      timeout: { ms: 5000 },
    }
  );
});
```

## Multi-step retry

Wrap the whole sequence; every step must be idempotent.

## Circuit breakers

CLOSED → OPEN (fail fast) → HALF_OPEN. Use opossum/cockatiel for external APIs that stay down. Prefer retry for DB; don't circuit-break internal calls.

## Timeout errors

```typescript
import { isStepTimeoutError, getStepTimeoutMeta } from '@jagreehal/workflow';

if (!result.ok && isStepTimeoutError(result.error)) {
  const meta = getStepTimeoutMeta(result.error);
  deps.logger.warn('Operation timed out', {
    timeoutMs: meta?.timeoutMs,
    attempt: meta?.attempt,
  });
}
```

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "Retry loop inside the function" | Hide policy; retry at workflow. |
| "Retry at every layer is safer" | Multiplies into storms. One layer. |
| "Retrying the charge is fine" | Double-charge without idempotency key. |
| "Skip jitter" | Thundering herd. Always enable in prod. |
| "Timeout rarely triggers" | Hung deps hang forever without one. |
| "Circuit breakers only for big systems" | Any sticky-down external dep benefits. |

## Red flags

- Retry loops inside business functions
- Multi-layer retry on the same call
- Retrying non-transient errors
- Retrying writes without idempotency key
- Missing jitter/backoff/timeout
- Non-idempotent multi-step retry blocks
