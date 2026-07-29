# Observability Setup

```bash
npm install autotel pino
```

```typescript
import { init, trace, track } from 'autotel';

init({
  service: 'my-service',
  endpoint: process.env.OTEL_ENDPOINT,
  debug: true,  // console in development
});
```

## Backend endpoints

| Backend | Endpoint |
|---------|----------|
| Jaeger | `http://localhost:4318/v1/traces` |
| Honeycomb | `https://api.honeycomb.io` (+ API key) |
| Grafana Tempo | `http://localhost:4318/v1/traces` |
| Local | `debug: true` |

## track() vs trace()

```typescript
track('order.created', {
  orderId: order.id,
  customerId: order.customerId,
  total: order.total,
});
```

- `trace()` — operations with duration (API, DB, workflows)
- `track()` — point-in-time business events

## Pattern summary

```typescript
type MyFunctionDeps = { db: Database; logger: Logger };

const myFunction = trace(
  (ctx: TraceContext) => async (args, deps: MyFunctionDeps) => {
    ctx.setAttribute('key', value);
    const result = await doWork(args, deps);
    ctx.setStatus({ code: result.ok ? 1 : 2 });
    return result;
  }
);

// Tests unchanged when tracing disabled
const result = await myFunction(args, mockDeps);
```
