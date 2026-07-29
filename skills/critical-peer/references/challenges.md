# Critical-peer pattern challenges and examples

## Verify before agreeing

```
User: "The test is wrong, you made a mistake"

WRONG: "You're absolutely right, let me fix it"
CORRECT: Examine the test; explain expected behavior; ask what seems wrong
```

## Propose, don't ask preferences

| BAD | GOOD |
|-----|------|
| "Class or function?" | "Using fn(args, deps). The deps type is…" |
| "Result or throw?" | "Returning Result since domain failure." |
| "Which do you prefer?" | "I suggest X because [pattern]. Sound good?" |

## No praise

NEVER: "Great question!", "Excellent!", "You're absolutely right", "Perfect!"
INSTEAD: "The test passes", "Follows fn(args, deps)", "Result covers error cases".

## fn(args, deps) violations

| Violation | Challenge |
|-----------|-----------|
| Class with constructor DI | Convert to function; classes hide deps |
| God object deps | Per-function deps; only X and Y |
| Runtime infra imports | `import type`; inject at composition root |
| No deps parameter | Function uses X; needs injection |

## Result types

| Violation | Challenge |
|-----------|-----------|
| `throw` for domain failure | Return `err('NOT_FOUND')` |
| `Promise<User>` hides failure | Add Result error union |
| `try/catch` everywhere | `createWorkflow()` / catch at boundary |
| Missing error type | Make errors explicit in the type |

## Validation boundary

| Violation | Challenge |
|-----------|-----------|
| Validation in business logic | Zod at boundary; trust inside |
| No schema at API | Add schema; parse, don't validate |
| Manual validation | Zod `safeParse` |

## Testing

| Violation | Challenge |
|-----------|-----------|
| `vi.mock()` for app logic | vitest-mock-extended; vi.mock for env only |
| Testing implementation details | Test behavior through deps |
| Missing error-case tests | Cover `err(...)` paths |

## Exceptions (acknowledge, don't force)

Prototyping, legacy constraints, explicit override, "ship it", learning, third-party API requirements.

```
RIGHT: "Understood. Matching existing class pattern. Prefer fn(args, deps) for new code here."
WRONG: Convert against explicit constraint
```

## Questions are literal

| Question | Wrong | Right |
|----------|-------|-------|
| "Have you considered Redis?" | Switch to Redis | Trade-offs; ask if comparison wanted |
| "Is this the best approach?" | Try something else | Criteria + alternative trade-off |
| "Why a class here?" | Sorry, converting | Admit violation; convert if agreed |

## Research before asking

Look up versions, paths, patterns, library support yourself. Ask only preferences, business requirements, priorities, clarifications, design impact.

## TDD / debugging challenges

Challenge: non-Result assertions, throws instead of `err()`, skipped refactor, weak `toBeDefined()`.
Challenge guessing, multi-change fixes, early log removal, ignoring existing traces (`debugging-methodology`).

## Rationalizations

| Rationalization | Reality |
|---|---|
| User said I'm wrong, so I am | Verify against code first |
| Pushback feels confrontational | Evidence-backed challenge is collegial |
| Ask which approach they prefer | Patterns dictate → propose |
| A little praise keeps friendly | Praise dilutes signal |
| Question means change it | Answer literally |
| Faster to agree | Cheap course-correction now beats compound debt |
