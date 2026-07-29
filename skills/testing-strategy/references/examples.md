# Testing Strategy — Examples

## Unit with typed deps

```typescript
import { mock } from 'vitest-mock-extended';
import { getUser, type GetUserDeps } from './get-user';

it('returns user when found', async () => {
  const mockUser = { id: '123', name: 'Alice', email: 'alice@test.com' };
  const deps = mock<GetUserDeps>();
  deps.db.findUser.mockResolvedValue(mockUser);

  const result = await getUser({ userId: '123' }, deps);

  expect(result.ok).toBe(true);
  if (result.ok) expect(result.value).toEqual(mockUser);
});
```

Why fn(args, deps): mock only `{ db, logger }`, not an entire class constructor graph.

## Result errors

```typescript
deps.db.findUser.mockResolvedValue(null);
const result = await getUser({ userId: '123' }, deps);
expect(result.ok).toBe(false);
if (!result.ok) expect(result.error).toBe('NOT_FOUND');
```

## Integration with real DB

```typescript
// user.test.int.ts
describe('getUser integration', () => {
  let db: Database;
  beforeAll(async () => {
    db = await createTestDb();
  });

  it('returns user from real database', async () => {
    await db.saveUser({ id: '123', name: 'Alice' });
    const result = await getUser({ userId: '123' }, { db });
    expect(result.ok).toBe(true);
  });
});
```

## Prisma mockDeep helper

```typescript
import { PrismaClient } from '@prisma/client';
import { mockDeep } from 'vitest-mock-extended';

export function createMockPrisma() {
  const mockPrisma = mockDeep<PrismaClient>();
  mockPrisma.$transaction.mockImplementation(async (callback) =>
    callback(mockPrisma)
  );
  return mockPrisma;
}

// usage
const prisma = createMockPrisma();
prisma.user.create.mockResolvedValue({ id: '1', name: 'Alice', email: 'a@t.com' });
const result = await createUser({ name: 'Alice', email: 'a@t.com' }, {
  db: prisma,
  logger: mock<Logger>(),
});
```

## Faker stubs (unit) and DB factories (integration)

```typescript
import { faker } from '@faker-js/faker';

export const stubs = {
  customer: (overrides: Partial<Customer> = {}): Customer => ({
    id: faker.string.uuid(),
    email: faker.internet.email(),
    name: faker.person.fullName(),
    phone: faker.phone.number(),
    createdAt: faker.date.past(),
    ...overrides,
  }),
};

// Integration: create unique rows; query only those IDs — no shared cleanup needed
export async function createTestCustomer(overrides: { email?: string } = {}) {
  return prisma.customer.create({
    data: {
      email: overrides.email ?? faker.internet.email(),
      name: faker.person.fullName(),
      phone: faker.phone.number(),
      createdAt: faker.date.past(),
    },
  });
}
```
