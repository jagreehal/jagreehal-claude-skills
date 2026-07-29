# Code review reception examples

## Unclear feedback

```
Reviewer: "Fix items 1-6"
You understand 1, 2, 3, 6. Unclear on 4, 5.

WRONG: Implement 1, 2, 3, 6 now, ask about 4, 5 later
RIGHT: "I understand 1, 2, 3, 6. Need clarification on 4 and 5 before starting."
```

## Pushback with evidence

```
RIGHT: "Checking — this API requires legacy support for <13. Current impl
        has the wrong bundle ID. Fix it, or drop pre-13 support?"

WRONG: "But I think..." (defensive, no evidence)
```

### YAGNI

```
IF reviewer suggests "implementing properly":
  grep the codebase for actual usage
  IF unused: "This endpoint isn't called anywhere. Remove it (YAGNI)?"
  IF used:   implement properly
```

Push back when the suggestion: breaks existing functionality, lacks full context, violates YAGNI, is wrong for this stack, or conflicts with established patterns.

## Acknowledgment

```
RIGHT: "Fixed. [Brief description]"
RIGHT: "Good catch — [issue]. Fixed in [location]."
RIGHT: [Just fix and show the code]

WRONG: "You're absolutely right!" / "Great point!" / "Thanks for catching that!"
```

When pushback was wrong:

```
RIGHT: "You were right — I checked [X] and it does [Y]. Implementing now."
WRONG: Long apology / defending why you pushed back
```

## Rationalizations

| Rationalization | Reality |
|---|---|
| Agreeing keeps things friendly | Wrong fixes help no one. Verify, then respond on merits. |
| Reviewer knows best, just do it | Suggestion is a hypothesis. Check it. |
| Implement all six at once | Untested batches hide which change broke what. |
| Pushing back looks defensive | Evidence-backed pushback is engineering. |
| Saying thanks is polite | Show the fix, not gratitude. |
