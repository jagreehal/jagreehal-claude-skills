# Writing Tests — Rationalizations and Red Flags

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "`should work` is a fine name" | Name the outcome: "returns empty array when input is null". |
| "`toBeDefined()` proves it works" | Passes on wrong data. Assert the expected value. |
| "Count is close enough for 'different IDs'" | Assertion must match the title. Assert they differ. |
| "One big test covers more" | Ambiguous failures. One concept per test. |
| "I fixed the bug, one test is enough" | Bugs cluster — test neighbors. |
| "That edge case won't happen" | It will, at 3 AM. Use the checklists. |

## Red flags

- Names with "test", "should work", "handles errors", or "edge cases"
- `toBeDefined()`, `toBeTruthy()`, or `toHaveLength()` where a value is known
- Assertion under-checks or contradicts the title
- Name needs "and" to describe what it verifies
- Bug fix with exactly one new test
- Asserting internal calls instead of outcomes
- Edge cases skipped with "that can't happen"
