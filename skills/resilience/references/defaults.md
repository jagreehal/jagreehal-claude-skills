# Resilience Defaults

| Operation | Attempts | Backoff | Initial delay | Timeout |
|-----------|----------|---------|---------------|---------|
| DB read | 3 | exponential | 50ms | 5s |
| DB write | 1 | — | — | 10s |
| HTTP API | 3 | exponential | 100ms | 30s |
| Cache | 2 | fixed | 10ms | 500ms |

## Where to retry

| Failure type | Where |
|--------------|-------|
| Transport/network | Workflow level |
| Idempotent reads | Workflow level |
| Non-idempotent writes | NEVER (or with idempotency key) |
| Multi-step operation | Workflow level if idempotent |

## Rules checklist

1. Retry at workflow level only
2. Never double-retry across layers
3. Only retry transient errors
4. Never retry non-idempotent writes without idempotency key
5. Always set timeouts
6. Always use jitter in production
7. Use circuit breakers for sticky-down external services
