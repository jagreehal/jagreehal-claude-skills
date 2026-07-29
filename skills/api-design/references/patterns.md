# API Design Patterns

## Route factory with DI

```typescript
type GetPostDeps = { postRepo: PostRepository };

export function createGetPost({ deps }: { deps: GetPostDeps }) {
  return os
    .input(z.object({ postId: z.string().uuid() }))
    .output(PostResponse)
    .handler(async ({ input }) => {
      const post = await deps.postRepo.findById({ id: input.postId });
      if (!post) {
        throw new ORPCError("NOT_FOUND", {
          status: 404,
          message: `Post ${input.postId} not found`,
        });
      }
      return post;
    });
}
```

## Consistent error envelope

```typescript
const ErrorResponse = z.object({
  code: z.string(),
  message: z.string(),
  requestId: z.string(),
  details: z.unknown().optional(),
});

// ORPCError(code) MUST match ErrorResponse.code
throw new ORPCError("NOT_FOUND", {
  status: 404,
  data: createErrorResponse("NOT_FOUND", "User not found", requestId),
});
```

## Standard status mapping

```typescript
const errorToStatus: Record<string, number> = {
  NOT_FOUND: 404,
  UNAUTHORIZED: 401,
  FORBIDDEN: 403,
  VALIDATION_FAILED: 400,
  CONFLICT: 409,
  TOO_MANY_REQUESTS: 429,
  SERVICE_UNAVAILABLE: 503,
};
```

## Health and readiness

```typescript
export const health = os.handler(() => ({ status: "ok" }));

export const ready = os.handler(async () => {
  const checks = { database: await checkDatabase(), cache: await checkCache() };
  const allHealthy = Object.values(checks).every(Boolean);
  if (!allHealthy) {
    throw new ORPCError("SERVICE_UNAVAILABLE", {
      status: 503,
      data: { status: "not_ready", checks },
    });
  }
  return { status: "ready", checks };
});
```

## Request ID, CORS, idempotency, rate limit, shutdown

```typescript
// Middleware — once
response.headers.set("X-Request-ID", context.requestId);

new CORSPlugin({
  origin: (origin) => {
    if (!origin) return null;
    return ALLOWED_ORIGINS.has(origin) ? origin : null;
  },
  allowMethods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowHeaders: ['Content-Type', 'Authorization', 'Idempotency-Key'],
  credentials: true,
});

// Mutations require Idempotency-Key
// 429 includes Retry-After
throw new ORPCError("TOO_MANY_REQUESTS", {
  status: 429,
  headers: { "Retry-After": "60" },
  data: createErrorResponse("TOO_MANY_REQUESTS", "Rate limit exceeded", requestId),
});

// SIGTERM → isShuttingDown → 503 while draining
```

## File organization

```
routes/posts/
  get-post.ts / get-post.test.ts
  list-posts.ts / create-post.ts
  index.ts / schemas.ts
```

| Operation | File | Factory | Router key |
|-----------|------|---------|------------|
| Get one | `get-post.ts` | `createGetPost` | `getPost` |
| List | `list-posts.ts` | `createListPosts` | `listPosts` |
| Create | `create-post.ts` | `createCreatePost` | `createPost` |

```typescript
export function createPostsRouter({ deps }: { deps: PostsRouterDeps }) {
  return {
    getPost: createGetPost({ deps }),
    listPosts: createListPosts({ deps }),
    createPost: createCreatePost({ deps }),
  };
}
```

## Quick reference

| Concern | Pattern |
|---------|---------|
| Input validation | Zod at framework boundary |
| Errors | One envelope; codes match |
| Request ID | Middleware |
| Health / ready | `/health` 200; `/ready` 200/503 |
| Idempotency | Header on mutations |
| Rate limits | 429 + `Retry-After` |
| Shutdown | 503 during drain |

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "Business logic in the handler is faster" | Couples to HTTP; keep thin, delegate to `fn(args, deps)`. |
| "Each endpoint can shape its own errors" | Breaks clients — one envelope. |
| "Health checks later" | Orchestrators need them from day one. |
| "Idempotency is overkill" | Retries will double-create. |
| "Retry inside the handler" | Retry once at workflow level (`resilience`). |
| "Set X-Request-ID per handler" | Drift — set once in middleware. |

## Red flags

- Business logic inside handlers
- Mismatched error codes / shapes
- List endpoints without pagination
- Mutations without Idempotency-Key
- Missing `/health` or `/ready`
- 429 without `Retry-After`
- Internal details in 500 bodies
