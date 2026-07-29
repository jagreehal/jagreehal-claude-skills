# fn(args, deps) Patterns

## Grouping related functions

**Default: inject individually** when consumers need 1–2 functions:

```typescript
export async function getUser(args: { userId: string }, deps: GetUserDeps) { ... }
export type GetUserFn = typeof getUser;

export type NotificationHandlerDeps = {
  sendWelcomeEmail: SendWelcomeEmailFn;
};
```

**Group when they travel together:**

```typescript
export const userFns = { getUser, createUser, updateUser, deleteUser } as const;
export type UserFns = typeof userFns;

export type UserRouterDeps = { userFns: UserFns };
```

If grouping feels like a god object, split it.

## Migration (strangler fig)

**Phase 1 — defaults (backward compatible):**

```typescript
const defaultDeps: SendEmailDeps = { mailer: _mailer };
export async function sendEmail(recipient: User, sender: User, deps: SendEmailDeps = defaultDeps) { ... }
```

**Phase 2 — remove defaults** so callers must inject.

**Phase 3 — object parameters:** `fn(args: { recipient; sender }, deps)`.

## When classes ARE acceptable

| Use case | Why OK |
|----------|--------|
| Framework integration | NestJS, Express middleware require class syntax |
| Stateful resources | Connection pools, caches with lifecycle |
| Builder patterns | Fluent APIs where chaining adds clarity |
| Thin wrappers | Delegating to pure `fn(args, deps)` |

Not OK: business logic, anything past 3–4 methods, private helpers sharing `this`.

## Performance

Object allocation for `args`/`deps` is negligible vs I/O (DB 1–50ms vs allocation ~0.0001ms). Worry only in tight million-item loops, hard real-time, or embedded. Prefer clarity.

## Enforcement

```json
{ "compilerOptions": { "verbatimModuleSyntax": true } }
```

```javascript
"no-restricted-imports": ["error", {
  patterns: [{
    group: ["**/infra/**"],
    message: "Domain code must not import from infra. Inject dependencies instead."
  }]
}]
```

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "A class groups related methods nicely" | A module of exported functions groups them without a bloated constructor. |
| "I'll inject all deps as one big object" | Hides which function uses what; declare per-function deps. |
| "It's easier to `new UserService()` everywhere" | Couples call sites to construction. Wire once at composition root. |
| "I need to inject slugify to mock it" | Pure utils: import directly; only inject network/disk/clock. |
| "Importing the mailer directly is simpler" | Runtime import couples domain to infra. Use `import type` + inject. |
| "Small objects will hurt GC" | V8 reclaim is ~instant; a DB query is 10,000x+ slower. |

## Red flags

- Constructor deps used by only some methods
- Function uses fewer than half of `deps` fields
- Runtime `import { mailer }` in domain code
- Injecting pure utilities just to mock them
- Composition root inside a request handler
- Private helpers sharing state via `this`
- Service class past 3–4 business methods
