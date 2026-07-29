# Mutator Rules

The mutation operators Stryker applies to JS/TS, what kills each one, and how to spot gaps before running the harness. Use this when planning tests (RED phase), triaging survivors, or mutating by hand.

## Operators

| Mutator | Example mutation | Killed by |
|---------|-----------------|-----------|
| Arithmetic | `a + b` → `a - b`, `a * b` → `a / b` | Asserting an exact value where operands differ (`add(2, 3) === 5`, not `add(2, 2)` — 2+2 = 2×2) |
| Equality boundary | `>=` → `>`, `<` → `<=` | A test exactly **at** the boundary and one just past it |
| Logical | `a && b` → `a \|\| b` | Mixed truth cases: one operand true, the other false (both true / both false don't distinguish) |
| Conditional expression | `if (cond)` → `if (true)` / `if (false)` | Both branches asserted, with a case that only the real condition selects |
| Boolean literal | `true` → `false`, `!x` → `x` | Exact assertions on the boolean's observable effect |
| String literal | `"error"` → `""` | Asserting message/label content, not just truthiness |
| Object literal | `{ a: 1 }` → `{}` | Asserting the fields, not just that an object came back |
| Assignment | `+=` → `-=` | Asserting accumulated state after multiple operations |
| Update operator | `i++` → `i--` | Loop-result assertions with length > 1 |
| Unary operator | `-x` → `+x` | Sign-sensitive assertions with non-zero values |
| Array declaration | `[1, 2]` → `[]` | Asserting contents/length, not just that an array came back |
| Method expression | `.filter(f)` → identity, `.sort()` → removed, `.startsWith` → `.endsWith` | Inputs where the method call actually changes the result (unsorted input for sort, mixed items for filter) |
| Block statement | function/branch body → `{}` | Asserting the side effect happened (call recorded, state persisted, event emitted) |
| Optional chaining | `a?.b` → `a.b` | A test with the nullish case |
| Regex | pattern tweaks (`\d` → `\D`, anchors removed) | Both matching and non-matching inputs, including near-misses |
| Arrow/return value | `() => x` → `() => undefined` | Asserting the return value, not just "it didn't throw" |

## What Stryker does not mutate

**There is no number-literal mutator.** `THRESHOLD = 100` is never changed to
`101`; `maxRetries = 3` is never changed to `4`. Verify with any file full of
constants: none of them appear in the mutant list.

So a wrong constant is invisible to mutation testing. The boundary mutators tell
you whether your tests pin down the comparison *at* the threshold; nothing tells
you whether the threshold is the right number. That gap belongs to review, a
spec, or a property test — do not let a 100% mutation score imply the constants
were checked.

Also unmutated: type annotations, and any code the runner never loads.

## Test-Design Heuristics

These values kill the most mutants per test:

- **Boundary values** — for `x >= 100`, test 99.99, 100, 100.01. Kills boundary shifts and negations.
- **Non-identity values** — avoid inputs where mutants coincide: 0 and 2 are cursed for arithmetic (`2+2 = 2×2`, `0+x = x`), use 3 and 5. Avoid single-element arrays for loop/sort logic.
- **Mixed boolean cases** — for `a && b`, the cases (true, false) and (false, true) distinguish `&&` from `||`; (true, true) does not.
- **Exact assertions** — `toBe(90)` kills what `toBeLessThan(200)`, `toBeDefined()`, `toBeTruthy()` never will.
- **Side-effect verification** — block-statement mutants empty function bodies; only asserting the observable effect (saved record, sent event, logged call) kills them.
- **Both regex directions** — a string that must match and a near-miss that must not.

## Interpreting Survivors

Before writing a test, classify the survivor:

1. **Real gap** — the mutant changes observable behavior no test pins down. Kill it (SKILL.md step 5). Two different fixes apply, and reaching for the wrong one burns a round:
   - **Assertion too weak** — the test observes the right value but does not constrain it. `toBeGreaterThan(0)` survives `a - b` → `a + b`. Fix the assertion.
   - **Input neutralises the mutated term** — *no* assertion can kill it, because the term contributes nothing for that input. `subtotal - discount + shipping` with a free-shipping basket makes `shipping` zero, so flipping its sign changes the result by nothing. Fix the **input** (see Non-identity values below).

   Tell them apart before writing anything: compute the original and mutated results for the input the passing test already uses. **If they are equal, no assertion will help** — you need a different input.
2. **Equivalent mutant** — the mutation cannot change observable behavior (e.g. `i++` → `++i` as a statement, mutating a value that's immediately overwritten, defensive code unreachable by construction). Don't write a test; note it and move on.
3. **Unspecified behavior** — the code has behavior nobody decided on (e.g. what happens at exactly 0 items). Ask the user which behavior is correct before pinning it with a test.
4. **Untestable-by-design** — logging text, debug output, perf hints. Usually not worth a test; say so rather than writing a brittle one.

Signs a survivor is equivalent rather than a gap: the mutated expression's result is never read, the mutation only affects timing/iteration order with no ordering contract, or the original condition is provably redundant. When you can't prove equivalence, treat it as a gap or ask.

## Manual Mutation Procedure

When applying operators by hand (no Stryker):

1. Pick one operator from the table for the code under review
2. Apply exactly one mutation
3. Run the relevant tests
4. Classify: killed / survived / equivalent
5. **Revert the mutation** before the next one — never stack mutants
6. For survivors, follow SKILL.md step 5 (kill with TDD)

Prioritize operators by risk in the code at hand: boundaries and logical operators for eligibility/permission logic, arithmetic and number literals for money, block statements for side-effecting workflows.
