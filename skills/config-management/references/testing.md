# Config Testing, Env Variants, and Scanning

## Environment-specific schemas

```typescript
const BaseConfigSchema = z.object({
  env: z.enum(['development', 'staging', 'production']),
  port: z.coerce.number(),
});

const ProductionConfigSchema = BaseConfigSchema.extend({
  env: z.literal('production'),
  sslEnabled: z.literal(true),
});

const DevelopmentConfigSchema = BaseConfigSchema.extend({
  env: z.literal('development'),
  sslEnabled: z.literal(false).default(false),
});

const ConfigSchema = z.discriminatedUnion('env', [
  ProductionConfigSchema,
  DevelopmentConfigSchema,
]);
```

## Injectable resolvers for tests

```typescript
export async function getConfig(
  resolvers: Resolver[] = [processEnv(), awsSecrets({ secretId: 'my-app' })]
) {
  return resolveAsync({
    resolvers: resolvers.map(r => [r, schema]),
  });
}

it('should resolve configuration', async () => {
  const mockResolver = {
    name: 'test-env',
    load: async () => ({
      DATABASE_URL: 'postgres://test:5432/testdb',
      API_KEY: 'test-key',
    }),
    loadSync: () => ({
      DATABASE_URL: 'postgres://test:5432/testdb',
      API_KEY: 'test-key',
    }),
  };
  const config = await getConfig([mockResolver]);
  expect(config.API_KEY).toBe('test-key');
});
```

## Config in function tests

```typescript
const deps = {
  db: mock<Database>(),
  config: { dbTimeout: 100 } satisfies Pick<Config, 'dbTimeout'>,
};
```

## Secret scanning in CI

```yaml
# .github/workflows/security.yml
jobs:
  secret-scan:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 0 }
      - name: TruffleHog Secret Scan
        uses: trufflesecurity/trufflehog@main
        with: { extra_args: --only-verified }
```

Tools: TruffleHog, Gitleaks — scan full history (deleted `.env` still leaks).

## Quick reference

| Rule | Implementation |
|------|----------------|
| Validate at startup | Schema parse in main |
| Never read during request | Inject via deps |
| Secrets in memory | Secret manager + `preventProcessEnvWrite` |
| Fail fast | No defaults for required config |
| Type safety | `z.infer` / resolver inference |

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "Read `process.env` where I need it" | Hides misconfig until that path runs. Resolve once. |
| "Default of 3000 is convenient" | Masks production misconfig. Fail loud. |
| "Secrets in env are standard" | Leak to children, `/proc`, logs. Memory from secret manager. |
| "We deleted `.env` from the repo" | Still in git history — scan full history. |
| "Tests need `vi.mock` for config" | Inject resolver or `Pick<Config, ...>`. |

## Red flags

- `process.env` outside startup config module
- `process.env.X || 'default'` for required values
- Secrets from `process.env` instead of secret manager
- Per-request / lazy config parsing
- Long-lived static creds when ephemeral available
- No secret scanning in CI
