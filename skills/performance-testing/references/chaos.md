# Chaos and CI

Prove `resilience` patterns by injecting faults.

## In-process helpers

```typescript
export function withLatency<T>(
  fn: () => Promise<T>,
  options: { minMs: number; maxMs: number }
): () => Promise<T> {
  return async () => {
    const delay =
      Math.random() * (options.maxMs - options.minMs) + options.minMs;
    await new Promise((resolve) => setTimeout(resolve, delay));
    return fn();
  };
}

export function withFailureRate<T>(
  fn: () => Promise<T>,
  failureRate: number,
  error: Error = new Error('Injected failure')
): () => Promise<T> {
  return async () => {
    if (Math.random() < failureRate) throw error;
    return fn();
  };
}
```

## Integration usage

```typescript
it('completes within SLO when payment provider is slow', async () => {
  const slowPaymentProvider = {
    charge: withLatency(() => Promise.resolve({ transactionId: 'tx-123' }), {
      minMs: 1500,
      maxMs: 2000,
    }),
  };

  const start = Date.now();
  const result = await createOrder(
    { customerId: 'cust-1', items: [...] },
    { db: mockDb, paymentProvider: slowPaymentProvider }
  );

  expect(result.ok).toBe(true);
  expect(Date.now() - start).toBeLessThan(5000);
});
```

## Toxiproxy (network-level)

```yaml
# docker-compose.chaos.yml
services:
  toxiproxy:
    image: ghcr.io/shopify/toxiproxy
    ports:
      - '8474:8474'
      - '5433:5433'
  postgres:
    image: postgres:16
```

```typescript
import Toxiproxy from 'toxiproxy-node-client';

const toxiproxy = new Toxiproxy('http://localhost:8474');
await toxiproxy.createToxic('postgres', {
  name: 'latency',
  type: 'latency',
  attributes: { latency: 500, jitter: 100 },
});
// Run load test — did pool/timeouts/circuit breaker behave?
```

## Chaos scenarios

| Scenario | Testing | Inject |
|----------|---------|--------|
| Slow DB | Pool, timeouts | 500ms+ latency |
| DB down | Circuit breaker | 100% failure |
| Slow external API | Timeout config | 2–5s latency |
| Rate limiting | Retry/backoff | 429s |
| Partition | Degradation | Drop packets |
| Memory pressure | GC / OOM | Memory limits |

## CI sketch

```yaml
# .github/workflows/performance.yml
name: Performance Tests
on:
  push:
    branches: [main]
  schedule:
    - cron: '0 2 * * *'
jobs:
  load-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: docker-compose up -d
      - uses: grafana/k6-action@v0.3.1
        with:
          filename: load-tests/load.js
          flags: --out json=results.json
        env:
          BASE_URL: http://localhost:3000
      - uses: actions/upload-artifact@v4
        with:
          name: k6-results
          path: results.json
```
