# Writing Tests — Examples

## Naming: outcome vs action

```typescript
// CORRECT
it('returns empty array when input is null', () => {});
it('returns err NOT_FOUND when user does not exist', () => {});
it('preserves original order when duplicates removed', () => {});

// WRONG
it('test null input', () => {});
it('should work', () => {});
it('handles edge cases', () => {});
it('test getUser', () => {});
```

Specification suite (names alone document behavior):

```typescript
describe('getUser', () => {
  it('returns ok with user when found in database', () => {});
  it('returns err NOT_FOUND when user does not exist', () => {});
  it('returns err DB_ERROR when database connection fails', () => {});
  it('returns err VALIDATION_ERROR when userId is empty string', () => {});
});
```

## Assert specific values

```typescript
// WRONG — passes on wrong data
expect(result).toBeDefined();
expect(result.ok).toBeTruthy();

// CORRECT
expect(result.ok).toBe(true);
if (result.ok) {
  expect(result.value).toEqual(mockUser);
  expect(result.value.email).toBe('alice@test.com');
}
```

## Assertions must match title

```typescript
// WRONG — title says different IDs, asserts length
expect([id1, id2]).toHaveLength(2);

// CORRECT
expect(id1).not.toBe(id2);
```

## Result types

```typescript
// WRONG
expect(result.ok).toBe(false);

// CORRECT
expect(result.ok).toBe(false);
if (!result.ok) {
  expect(result.error).toBe('NOT_FOUND');
}
```

## Behavior over implementation

```typescript
// WRONG — brittle call shape
expect(deps.db.findUser).toHaveBeenCalledWith('123');

// CORRECT — observable outcome
expect(result.ok).toBe(true);
if (result.ok) expect(result.value).toEqual(mockUser);
```

## Arrange-Act-Assert + one concept

```typescript
it('calculates total with tax for non-exempt items', () => {
  const item = { price: 100, taxExempt: false };
  const deps = mock<CalculateTotalDeps>();
  deps.config.getTaxRate.mockReturnValue(0.1);

  const result = calculateTotal({ item }, deps);

  expect(result.ok).toBe(true);
  if (result.ok) expect(result.value).toBe(110);
});
```

Split "validates and processes" into separate tests: accept valid; reject negative qty; send email after process.

## Complete getUser suite

```typescript
import { describe, it, expect } from 'vitest';
import { mock } from 'vitest-mock-extended';
import { getUser, type GetUserDeps } from './get-user';

describe('getUser', () => {
  it('returns ok with user when found in database', async () => {
    const mockUser = { id: '123', name: 'Alice', email: 'alice@test.com' };
    const deps = mock<GetUserDeps>();
    deps.db.findUser.mockResolvedValue(mockUser);

    const result = await getUser({ userId: '123' }, deps);

    expect(result.ok).toBe(true);
    if (result.ok) {
      expect(result.value).toEqual(mockUser);
    }
  });

  it('returns err NOT_FOUND when user does not exist', async () => {
    const deps = mock<GetUserDeps>();
    deps.db.findUser.mockResolvedValue(null);

    const result = await getUser({ userId: 'missing' }, deps);

    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.error).toBe('NOT_FOUND');
  });

  it('returns err VALIDATION_ERROR when userId is empty string', async () => {
    const deps = mock<GetUserDeps>();
    const result = await getUser({ userId: '' }, deps);
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.error).toBe('VALIDATION_ERROR');
  });

  it('returns err DB_ERROR when database connection fails', async () => {
    const deps = mock<GetUserDeps>();
    deps.db.findUser.mockRejectedValue(new Error('Connection failed'));

    const result = await getUser({ userId: '123' }, deps);

    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.error).toBe('DB_ERROR');
  });
});
```
