# Load Profiles (k6)

A single request at 135ms can become 2550ms under 1000 concurrent users — bottlenecks hide until load.

## At a glance

| Profile | Goal | VU pattern | Success |
|---------|------|------------|---------|
| Smoke | Correctness | 1 VU constant | ~0% errors |
| Load | Normal capacity | Ramp to target | p95 duration < SLO |
| Stress | Breaking point | Continuous ramp | Identify first failure |
| Soak | Endurance | Steady for hours | No memory/latency creep |
| Spike | Burst handling | Sudden jump | Recovery within SLO |

## Smoke

```javascript
export const options = {
  vus: 1,
  duration: '1m',
  thresholds: { http_req_failed: ['rate<0.01'] },
};
```

## Load

```javascript
export const options = {
  stages: [
    { duration: '2m', target: 50 },
    { duration: '5m', target: 50 },
    { duration: '2m', target: 0 },
  ],
  thresholds: {
    http_req_duration: ['p(95)<500', 'p(99)<1000'],
    http_req_failed: ['rate<0.01'],
  },
};
```

## Stress

```javascript
export const options = {
  stages: [
    { duration: '2m', target: 100 },
    { duration: '5m', target: 100 },
    { duration: '2m', target: 200 },
    { duration: '5m', target: 200 },
    { duration: '2m', target: 300 },
    { duration: '5m', target: 300 },
    { duration: '2m', target: 0 },
  ],
  thresholds: { http_req_duration: ['p(95)<2000'] },
};
```

## Soak

```javascript
export const options = {
  stages: [
    { duration: '5m', target: 50 },
    { duration: '4h', target: 50 },
    { duration: '5m', target: 0 },
  ],
  thresholds: { http_req_duration: ['p(95)<500'] },
};
```

Watch memory creep, rising latency, connection/file-handle leaks.

## Spike

```javascript
export const options = {
  stages: [
    { duration: '10s', target: 10 },
    { duration: '1m', target: 10 },
    { duration: '10s', target: 500 },
    { duration: '3m', target: 500 },
    { duration: '10s', target: 10 },
    { duration: '3m', target: 10 },
    { duration: '5s', target: 0 },
  ],
  thresholds: {
    http_req_duration: ['p(95)<3000'],
    http_req_failed: ['rate<0.05'],
  },
};
```

Checks autoscaler, LB drops, pool saturation, post-spike recovery.

## SLO thresholds

```javascript
export const options = {
  thresholds: {
    http_req_duration: ['p(50)<200', 'p(95)<500', 'p(99)<1000'],
    http_req_failed: ['rate<0.001'],
    'http_req_duration{endpoint:create_order}': ['p(95)<800'],
  },
};
```

## Trace correlation + sleep

```javascript
import http from 'k6/http';
import { check, sleep } from 'k6';
import { randomUUID } from 'https://jslib.k6.io/k6-utils/1.4.0/index.js';

export default function () {
  const traceId = randomUUID().replace(/-/g, '');
  const spanId = randomUUID().replace(/-/g, '').slice(0, 16);

  const response = http.post(`${BASE_URL}/api/orders`, payload, {
    headers: {
      'Content-Type': 'application/json',
      traceparent: `00-${traceId}-${spanId}-01`,
      'x-load-test-id': __ENV.TEST_RUN_ID || 'local',
    },
  });

  check(response, { 'status is 201': (r) => r.status === 201 });
  sleep(1);
}
```

## Trace symptoms → fixes

| Symptom | Cause | Fix |
|---------|-------|-----|
| Long wait before DB query | Pool exhausted | Grow pool / cut query time |
| External API 10× slower | Rate limiting | Cache / batch |
| Same query N times | N+1 | Eager load / join |
| Spans grow over soak | Leak / GC | Profile memory |
| Timeouts only under load | Contention | Limits / queue |

## CLI

```bash
k6 run load-tests/load.js
k6 run --vus 50 --duration 5m load-tests/orders-api.js
k6 run -e BASE_URL=https://staging.example.com load-tests/orders-api.js
k6 run --out json=results.json load-tests/load.js
```
