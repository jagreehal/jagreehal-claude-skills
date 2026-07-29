# Observability Patterns

## Structured logging (Pino)

```typescript
// WRONG
deps.logger.info(`getUser called with userId=${args.userId}`);

// CORRECT
deps.logger.info({ userId: args.userId, action: 'getUser' }, 'getUser called');
```

```typescript
const logger = pino({
  redact: ['password', 'apiKey', 'token', '*.secret', 'user.email'],
});
```

## Wrap with trace() (autotel)

```typescript
import { trace, type TraceContext } from 'autotel';

const getUser = trace(
  (ctx: TraceContext) => async (args: { userId: string }, deps: GetUserDeps) => {
    ctx.setAttribute('user.id', args.userId);
    const user = await deps.db.findUser(args.userId);
    if (!user) {
      ctx.setStatus({ code: 2, message: 'User not found' });
      return err('NOT_FOUND');
    }
    ctx.setStatus({ code: 1 });
    return ok(user);
  }
);
```

Business logic stays blind to telemetry. Map `Result` ok → status 1, err → status 2.

## Semantic conventions

| Standard key | Instead of |
|--------------|------------|
| `user.id` | `userId` |
| `http.method` | `method` |
| `db.system` | `database` |
| `error.type` | `errorCode` |

## Span attribute redaction

Pino does not protect span attributes. Filter globally:

```typescript
const SENSITIVE_KEYS = ['password', 'token', 'apiKey', 'secret', 'authorization'];

function sanitizeAttributes(attrs: Record<string, unknown>) {
  return Object.fromEntries(
    Object.entries(attrs).map(([key, value]) => {
      const isSensitive = SENSITIVE_KEYS.some(k =>
        key.toLowerCase().includes(k.toLowerCase())
      );
      return [key, isSensitive ? '[REDACTED]' : value];
    })
  );
}

init({ service: 'my-service', attributeFilter: sanitizeAttributes });
```

## Correlate logs and traces

Include `traceId` / `spanId` from the active span on every log line.

## Canonical wide events

```typescript
init({
  service: 'checkout-api',
  logger,
  canonicalLogLines: { enabled: true, rootSpansOnly: true, logger },
});
```

Accumulate attributes during the request; emit one log at span end. High cardinality, flat dot-notation keys.

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "String logs are easier" | Unqueryable — use structured fields. |
| "Tracing inside the function" | Couples logic to telemetry; wrap with `trace()`. |
| "Custom attribute names are fine" | Semantic conventions unlock dashboards. |
| "Pino redaction covers us" | Span attrs bypass logs — redact both. |
| "We log plenty already" | Prefer one wide event per request. |
| "Tests need updating for tracing" | `trace()` is a no-op when disabled. |

## Red flags

- String interpolation in logs
- Telemetry decisions inside business functions
- Custom keys instead of OTel conventions
- Secrets in logs or span attributes
- Logs without trace/span IDs
- Many narrow logs instead of one wide event
- Tests mocking/asserting tracing
