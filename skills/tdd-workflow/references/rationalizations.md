# TDD Rationalizations and Red Flags

## Common rationalizations

| Excuse | Reality |
|--------|---------|
| "Too simple to test" | Simple code breaks. Test takes seconds. |
| "I'll test after" | Immediate pass proves nothing about design. |
| "Tests after achieve same goals" | After = "what does this do?"; first = "what should this do?" |
| "Already manually tested" | Ad-hoc ≠ systematic. No record, can't re-run. |
| "Deleting X hours is wasteful" | Sunk cost. Unverified code is debt. |
| "Keep as reference, write tests first" | You'll adapt it = testing after. Delete means delete. |
| "Need to explore first" | Fine — throw away exploration, then TDD. |
| "Test hard = design unclear" | Hard to test = hard to use. Listen to the test. |
| "TDD will slow me down" | Faster than debugging. Pragmatic = test-first. |
| "Manual test faster" | Misses edge cases; re-test every change. |
| "Just this once" / "this is different" | Rationalization. Delete. Start over. |

## Red flags — delete code, restart TDD

- Code before test; test after implementation
- Test passes immediately (didn't watch it fail)
- Can't explain why the test failed
- Tests added "later"; "I already manually tested it"
- "Keep as reference" / "adapt existing code"
- "TDD is dogmatic, I'm being pragmatic"

## Rule enforcement summary

| Rule | Enforcement |
|------|-------------|
| Iron Law | No production code without failing test first |
| Delete rule | Code before test → delete |
| State announcement | Every message |
| Verify RED / GREEN | Mandatory watch fail / pass |
| Error-driven | Only what error demands |
| Hardcode first | One test → return expected value |
| Never change test | Fix implementation |
| Validate transitions | Check all post-conditions |
