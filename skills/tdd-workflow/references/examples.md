# TDD Examples

## fn(args, deps) test template

```typescript
import { describe, it, expect } from 'vitest';
import { mock } from 'vitest-mock-extended';
import { getUser, type GetUserDeps } from './get-user';

describe('getUser', () => {
  it('returns err NOT_FOUND when user does not exist', async () => {
    const deps = mock<GetUserDeps>();
    deps.db.findUser.mockResolvedValue(null);

    const result = await getUser({ userId: '123' }, deps);

    expect(result.ok).toBe(false);
    if (!result.ok) {
      expect(result.error).toBe('NOT_FOUND');
    }
  });

  it('returns ok with user when found', async () => {
    const mockUser = { id: '123', name: 'Alice' };
    const deps = mock<GetUserDeps>();
    deps.db.findUser.mockResolvedValue(mockUser);

    const result = await getUser({ userId: '123' }, deps);

    expect(result.ok).toBe(true);
    if (result.ok) {
      expect(result.value).toEqual(mockUser);
    }
  });
});
```

## Meaningful vs setup failures

| Type | Example | Action |
|------|---------|--------|
| Meaningful | `expected err('NOT_FOUND') but got ok(user)` | → RED |
| Meaningful | `expected false, received true` | → RED |
| Setup | `Cannot find module './get-user'` | Fix import, stay PLANNING |
| Setup | `Property 'findUser' does not exist` | Fix mock, stay PLANNING |
| Setup | `TypeError: deps.db is undefined` | Fix setup, stay PLANNING |

## Never vi.mock for app logic

```typescript
// WRONG: path-coupled module mock
vi.mock('../infra/database', () => ({ db: mockDb }));

// CORRECT: inject deps
const deps = mock<GetUserDeps>();
deps.db.findUser.mockResolvedValue(mockUser);
```

## Refactor targets

```typescript
// Extract deps type
type GetUserDeps = { db: Database; logger: Logger };
async function getUser(args: { userId: string }, deps: GetUserDeps) { ... }

// Type errors
type GetUserError = 'NOT_FOUND' | 'DB_ERROR';
return err<GetUserError>('NOT_FOUND');

// Domain names: `user` not `data`; `findUser` not `get`
```

## State announcement example

```
⚪ TDD: PLANNING
Writing test for getUser returning NOT_FOUND...

🔴 TDD: RED
Test fails correctly. Implementing minimum solution...

🟢 TDD: GREEN
Test passes. Checking if refactor needed...
```
