# TDD State Machine

## Diagram

```
user user request
           ↓
     ┌──────────┐
┌────│ PLANNING │────┐
│    └─────┬────┘    │
│   fail OK│         │ blocker
│          ↓         │
│    ┌──────────┐    │
└────│   RED    │────┘
     └────┬─────┘
   pass+lint+tsc
          ↓
     ┌──────────┐
     │  GREEN   │──→ VERIFY (clean) or REFACTOR
     └────┬─────┘
          ↓
     ┌──────────┐
┌────│ REFACTOR │
│    └────┬─────┘
│         ↓
│    ┌──────────┐
│    │  VERIFY  │──→ COMPLETE / RED / REFACTOR / BLOCKED
│    └──────────┘
```

## PLANNING (`⚪ TDD: PLANNING`)

**Purpose:** Write a failing test that proves the requirement.

Pre: user task exists; no other cycle in progress.

Delete rule: if production code exists before the test → delete immediately.

Actions: analyze behavior → edge cases → write test with `mock<DepsType>()` → run → verify meaningful fail → show output → justify.

Post (all required): test written, executed, failed correctly (not setup), failure shown, failure meaningful.

Transitions: → RED (fails correctly) | → BLOCKED (cannot write valid test)

## RED (`🔴 TDD: RED`)

**Purpose:** Implement only what the error demands.

Hardcode check (announce before coding):

```
Minimal implementation check:
- Error demands: [...]
- Could hardcoded value work? [yes/no]
- If yes: [value] / If no: [why]
```

| Error says | Do this |
|------------|---------|
| `expected err('NOT_FOUND')` | `return err('NOT_FOUND')` |
| `expected ok(user)` | `return ok(mockUser)` |
| `expected count: 0` | `return { count: 0 }` |

Actions: read error → announce check → minimal impl → run test → verify pass → typecheck → lint → show output.

Post: only what error demanded; test passes; compiles; lints; output shown.

Never: transition without pass+compile+lint; anticipate future errors; change the test.

Transitions: → GREEN | → BLOCKED | → PLANNING (requirement misunderstood)

## GREEN (`🟢 TDD: GREEN`)

Assess: deps type explicit/minimal? Result errors typed? Zod at boundary only? Domain names?

→ REFACTOR if improvements needed; → VERIFY if clean; → RED if regression.

## REFACTOR (`🔵 TDD: REFACTOR`)

One change at a time; re-run tests after each.

Targets: extract/export deps type; type error unions; domain-specific names.

Skip when already clean or single hardcode (generalize when second test forces it).

Never skip when: deps inline; errors untyped; generic names (`data`, `util`, `result`).

Transitions: → VERIFY | → RED (broke tests) | → BLOCKED

## VERIFY (`🟡 TDD: VERIFY`)

Run: `npm test` → `npm run lint` → `npm run typecheck` → `npm run build` (if applicable). Show all output.

Final validation block before COMPLETE: suite counts, lint, typecheck, build, summary (tests written, refactorings).

## BLOCKED (`⚠️ TDD: BLOCKED`)

Explain issue, prior state, attempt, options. Stop. Wait. Never workaround or skip steps.

## VIOLATION (`🔥 TDD: VIOLATION`)

Triggers: forgot state prefix; skipped state; claimed complete without evidence; changed assertion to match code; full solution when hardcode would work.

Announce violation → name rule → correct state → ask permission to recover.
