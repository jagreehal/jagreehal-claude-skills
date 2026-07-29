# Task slicing, naming, and INVEST

## Example Mapping

Never copy PRD bullets verbatim. Transform with Example Mapping:

| Card | What you do |
|------|-------------|
| Story | Deliverable in one specific sentence |
| Rules | Business rules/constraints (3-4 max per task) |
| Examples | Per rule: happy + edge + error (these ARE acceptance criteria) |
| Questions | Unknowns → resolve or spike first |

Given-When-Then:

```
Given [context]
When [action]
Then [outcome]
```

Edge checklist: input (empty/null/boundaries/invalid/unicode/length), state (concurrency/sequences/exists), errors (network/timeout/partial/permissions/quota).

## Splitting signals

Split if: can't name specifically; >1 day; title has "and"; multiple AC clusters; horizontal cut; PRD says "full implementation".

## SPIDR

| Technique | Split by | Example |
|-----------|----------|---------|
| Spikes | Unknowns | Research payment APIs before implement |
| Paths | User flows | Card vs PayPal |
| Interfaces | UIs/platforms | Desktop vs mobile search |
| Data | Data types | Images vs videos |
| Rules | Business rules | Basic vs premium validation |

## Vertical only

Correct: "Add search by title" → UI + API + DB for one search type.
Wrong: "Build search UI" then API then DB.

## Naming

Formula: `[Action verb] [specific object] [outcome/constraint]`

Good: "Add price range filter to product search", "Implement POST /api/users with email validation".

Never: "Full implementation of X", "Build the X system", "Complete X feature", bare "Implement X", "X and Y", "Set up X infrastructure".

## INVEST

| Criterion | Fail = |
|-----------|--------|
| Independent | Depends on incomplete tasks |
| Negotiable | Rigid all-or-nothing |
| Valuable | Only technical benefit |
| Estimable | Can't size confidently |
| Small | >1 day |
| Testable | Vague/missing AC |

Hard limits: max 1 day; vertical; demoable when done.
