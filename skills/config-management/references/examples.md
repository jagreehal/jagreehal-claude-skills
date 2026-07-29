# Config Management Examples

## node-env-resolver (preferred multi-source)

```typescript
import { resolveAsync } from 'node-env-resolver';
import { processEnv } from 'node-env-resolver/resolvers';
import { postgres, string, number } from 'node-env-resolver/validators';
import { awsSecrets } from 'node-env-resolver-aws';

const config = await resolveAsync({
  resolvers: [
    [processEnv(), {
      PORT: number({ default: 3000 }),
      NODE_ENV: ['development', 'production'] as const,
    }],
    [awsSecrets({ secretId: 'my-app' }), {
      DATABASE_URL: postgres(),
      API_KEY: string(),
    }],
  ],
  options: { preventProcessEnvWrite: true },
});
```

## Zod alternative

```typescript
const ConfigSchema = z.object({
  port: z.coerce.number().min(1).max(65535),
  database: z.object({
    host: z.string().min(1),
    port: z.coerce.number(),
    name: z.string().min(1),
  }),
  redis: z.object({ url: z.string().url() }),
  logLevel: z.enum(['debug', 'info', 'warn', 'error']),
});

export type Config = z.infer<typeof ConfigSchema>;

const config = ConfigSchema.parse({
  port: process.env.PORT,
  database: {
    host: process.env.DB_HOST,
    port: process.env.DB_PORT,
    name: process.env.DB_NAME,
  },
  redis: { url: process.env.REDIS_URL },
  logLevel: process.env.LOG_LEVEL,
});
```

## Inject config via deps — never mid-request env reads

```typescript
// WRONG
async function getUser(args, deps) {
  const timeout = parseInt(process.env.DB_TIMEOUT || '5000');
  return deps.db.findUser(args.userId, { timeout });
}

// CORRECT
type GetUserDeps = {
  db: Database;
  config: { dbTimeout: number };
};

async function getUser(args: { userId: string }, deps: GetUserDeps) {
  return deps.db.findUser(args.userId, { timeout: deps.config.dbTimeout });
}
```

## Secrets in memory only

```typescript
// WRONG
const apiKey = process.env.API_KEY;

// CORRECT — secret manager → memory, never process.env
const config = await resolveAsync({
  resolvers: [
    [awsSecrets({ secretId: 'my-app' }), {
      API_KEY: string(),
      DATABASE_PASSWORD: string(),
    }],
  ],
  options: { preventProcessEnvWrite: true },
});
```

Why: child processes, `/proc/self/environ`, and accidental log inclusion.

## Ephemeral credentials

```typescript
[awsSecrets({
  secretId: 'prod/db-creds',
  refreshInterval: 3600000,
}), {
  DB_USERNAME: string(),
  DB_PASSWORD: string(),
}]
```

## Fail fast — no defaults for required values

```typescript
// WRONG
const port = process.env.PORT || 3000;

// CORRECT
const ConfigSchema = z.object({
  port: z.coerce.number(),
  dbHost: z.string().min(1),
});
```
