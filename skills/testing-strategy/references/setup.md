# Testing Strategy — Setup

## Pyramid

```
       △  Chaos ("survive failures?")
      /|\  Load ("scale?")
     /--+--\  Integration ("stack work?")
    /----+----\  Unit ("logic work?")
```

| Question | Layer | Touches | Speed |
|----------|-------|---------|-------|
| Does the logic work? | Unit | Mocked deps | ms |
| Does the stack work? | Integration | Localhost DB | seconds |
| Does it scale? | Load | k6 vs running service | minutes |
| Does it survive failures? | Chaos | Injected latency/failures | minutes |

## File naming

| Pattern | Type |
|---------|------|
| `*.test.ts` | Unit |
| `*.test.int.ts` | Integration |
| `load/*.js` | Load (k6) |
| `chaos/*.ts` | Chaos |

## Database guardrails + vitest setup

```typescript
// vitest.setup.ts
const DB_URL = process.env.DATABASE_URL || '';
if (!DB_URL.includes('localhost') && !DB_URL.includes('127.0.0.1')) {
  throw new Error(
    `Integration tests must use localhost database. Current: ${DB_URL}`
  );
}

beforeAll(() => {
  vi.setConfig({ testTimeout: 10000 });
});

afterEach(() => {
  vi.clearAllMocks();
});
```

```typescript
// vitest.config.ts
export default defineConfig({
  test: {
    setupFiles: ['./vitest.setup.ts'],
    globals: true,
  },
});
```

## Load smoke (thin top — detail in performance-testing)

```javascript
import http from 'k6/http';
import { check } from 'k6';

export const options = {
  vus: 1,
  duration: '30s',
  thresholds: { http_req_duration: ['p(95)<500'] },
};

export default function () {
  const res = http.get('http://localhost:3000/api/users/1');
  check(res, { 'status is 200': (r) => r.status === 200 });
}
```
