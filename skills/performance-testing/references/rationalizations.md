# Performance Testing — Rationalizations and Red Flags

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "Fast on my machine" | Concurrency hides pool exhaustion and N+1. |
| "Jump straight to stress" | Failing smoke is a functional bug. Go progressive. |
| "I'll eyeball the numbers" | No thresholds → no CI failure → silent regressions. |
| "Trace correlation is overkill" | Slow p99 without traceparent is guesswork. |
| "Resilience code obviously works" | Untested retries/breakers usually don't. Inject faults. |
| "sleep() just slows the test" | Without it one VU floods the target — you measure your DDoS. |

## Pitfalls

- Missing `sleep()` → accidental DDoS from a single VU
- No `traceparent` → can't join load to spans
- Unrealistic thresholds → flaky fails or silent misses; start from production SLOs

## Red flags

- k6 script with no `thresholds`
- VUs without think-time `sleep()`
- Load only local, never CI
- Resilience patterns with no chaos exercise
- Requests without `traceparent`
- Stress before smoke and load pass
