# Testing Strategy — Rationalizations and Red Flags

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "I'll mock the module with vi.mock" | Path coupling; breaks on refactor. Inject deps. |
| "Everything should be integration for confidence" | Slow flaky suites get ignored. Push logic to unit. |
| "Pointing tests at staging is fine" | Mutates shared data. Fail unless localhost. |
| "Load test every endpoint" | Thin pyramid top — critical paths only. |
| "I'll hand-write fixtures" | Drift and missed edges. Use Faker for unique data. |

## Red flags

- `vi.mock()` replacing app modules instead of injected deps
- Integration tests that can reach non-localhost DB
- Suite dominated by slow integration/e2e tests
- Shared mutable fixtures requiring cleanup
- Prisma mocked manually instead of `mockDeep`
- No naming convention distinguishing unit vs integration
