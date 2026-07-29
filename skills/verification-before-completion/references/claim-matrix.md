# Verification claim matrix and patterns

## Claim → command

| Claim | Command required | Not sufficient |
|-------|------------------|----------------|
| Tests pass | Test output: 0 failures | Previous run, "should pass" |
| Linter clean | Linter output: 0 errors | Partial check, extrapolation |
| Build succeeds | Build: exit 0 | Linter passing, "looks good" |
| Bug fixed | Original symptom retested | Code changed, assumed fixed |
| Types check | Typecheck: no errors | Tests passing |
| Requirements met | Line-by-line checklist | Tests passing |

## Correct vs wrong patterns

**Tests:** ✅ Run suite, quote `34/34 pass` → claim. ❌ "Should pass now".

**Build:** ✅ Run build, exit 0 → claim. ❌ "Linter passed".

**Requirements:** ✅ Re-read → checklist → verify each. ❌ "Tests pass, therefore complete".

**Agent delegation:** ✅ Diff + independent verify. ❌ Trust agent report.

## TDD red-green verification

```
Write test → Run (PASS?) → Revert fix → Run (MUST FAIL) → Restore → Run (PASS)
```

Claiming a regression test without the red phase is not verification.

## Rationalizations

| Excuse | Reality |
|--------|---------|
| "Should work now" | RUN the verification |
| "I'm confident" | Confidence ≠ evidence |
| "Just this once" | No exceptions |
| "Linter passed" | Linter ≠ compiler |
| "Agent said success" | Verify independently |
| "Partial check is enough" | Partial proves nothing |
| "Different words so rule doesn't apply" | Spirit over letter |
