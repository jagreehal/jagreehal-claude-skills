# Validation Boundary Patterns

## Two layers

| Type | Where | What | Tool |
|------|-------|------|------|
| Schema validation | Boundary | Shape, types, format, ranges | Zod |
| Domain validation | Business function | Business rules (balance, permission) | DB / domain logic |

```typescript
const TransferSchema = z.object({
  fromAccount: z.string().uuid(),
  toAccount: z.string().uuid(),
  amount: z.number().positive(),
});

async function validateTransfer(args: TransferInput, deps: TransferDeps) {
  const account = await deps.db.getAccount(args.fromAccount);
  if (account.balance < args.amount) {
    return err('INSUFFICIENT_FUNDS');  // Business rule, not schema
  }
}
```

## Coercion (query params)

```typescript
const PaginationSchema = z.object({
  page: z.coerce.number().int().positive().default(1),
  limit: z.coerce.number().int().min(1).max(100).default(20),
});
```

## Partial updates (PATCH)

```typescript
const UpdateUserSchema = z.object({
  name: z.string().min(2).optional(),
  email: z.string().email().optional(),
});
```

## Transforms

```typescript
const CreatePostSchema = z.object({
  title: z.string().transform(s => s.trim()),
  slug: z.string().transform(s => s.toLowerCase().replace(/\s+/g, '-')),
});
```

## Express middleware

```typescript
function validateBody<T>(schema: z.ZodSchema<T>) {
  return (req: Request, res: Response, next: NextFunction) => {
    const result = schema.safeParse(req.body);
    if (!result.success) {
      return res.status(400).json(formatZodError(result.error));
    }
    req.body = result.data;
    next();
  };
}

app.post('/users', validateBody(CreateUserSchema), async (req, res) => {
  const user = await userService.createUser(req.body);
  res.status(201).json(user);
});
```

## Quick reference

| Question | Answer |
|----------|--------|
| Where validate shape/format? | Boundary (Zod) |
| Where validate business rules? | Business function |
| Should `fn(args, deps)` validate args? | NO — trust the contract |
| Invalid input error? | HTTP 400 / `VALIDATION_FAILED` |

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "I'll check inside the function too" | Neither layer is authoritative. Parse once; trust the type. |
| "It came from our DB, validate anyway" | Trusted internal data — re-validation hides the real boundary. |
| "Third-party always returns the right shape" | External is untrusted. Parse responses. |
| "Plain string is fine for user ID" | Brand when swap-by-mistake is possible. |
| "Throw for bad balance" | Business-rule failures are Results (`result-types`). |

## Red flags

- Shape/`length` checks inside business functions
- Same field validated in handler and again deeper
- `fetch().json()` used without parsing shape
- Raw `string` for IDs/tokens that can be confused
- Zod schema used only for types, never `.parse()`d at the edge
- Validation duplicated across handlers
