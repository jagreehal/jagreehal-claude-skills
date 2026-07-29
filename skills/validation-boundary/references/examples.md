# Validation Boundary Examples

## Parse, don't validate

```typescript
// Validation mindset
function isValidEmail(s: string): boolean { ... }

// Parsing mindset — Email cannot be invalid by construction
function parseEmail(s: string): Email { ... }
```

## Zod schemas

```typescript
import { z } from 'zod';

const CreateUserSchema = z.object({
  name: z.string().min(2).max(100),
  email: z.string().email(),
});

type CreateUserInput = z.infer<typeof CreateUserSchema>;
```

## Branded types

```typescript
const EmailSchema = z.string().email().brand<'Email'>();
const UserIdSchema = z.string().uuid().brand<'UserId'>();

type Email = z.infer<typeof EmailSchema>;
type UserId = z.infer<typeof UserIdSchema>;

function sendEmail(to: Email, subject: string) { ... }
sendEmail("alice@example.com", "Hello");  // ERROR
sendEmail(EmailSchema.parse("alice@example.com"), "Hello");  // OK
```

| Use branded | Use plain |
|-------------|-----------|
| IDs that look alike (`userId`, `orderId`) | Internal-only types |
| Tokens, keys | Simple strings with no confusion risk |
| Values that MUST go through validation | Prototyping |
| Cross-boundary data | Types used in one function |

If mixing two string params would cause a bug, brand them.

## Boundary handler

```typescript
app.post('/users', async (req, res) => {
  const parsed = CreateUserSchema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json(formatZodError(parsed.error));
  }
  const user = await userService.createUser(parsed.data);
  return res.status(201).json(user);
});
```

## Trust the contract inside

```typescript
// CORRECT
async function createUser(args: CreateUserInput, deps: CreateUserDeps): Promise<User> {
  const user = { id: crypto.randomUUID(), ...args };
  await deps.db.saveUser(user);
  return user;
}

// WRONG - shape checks inside business logic
async function createUser(args: { name: string; email: string }, deps) {
  if (!args.name || args.name.length < 2) {
    throw new Error('Name must be at least 2 characters');
  }
}
```

## Standard validation error

```typescript
type ValidationErrorResponse = {
  error: 'VALIDATION_FAILED';
  message: string;
  issues: Array<{ path: string; message: string; code: string }>;
};

function formatZodError(error: z.ZodError): ValidationErrorResponse {
  return {
    error: 'VALIDATION_FAILED',
    message: 'Request validation failed',
    issues: error.issues.map(issue => ({
      path: issue.path.join('.'),
      message: issue.message,
      code: issue.code,
    })),
  };
}
```
