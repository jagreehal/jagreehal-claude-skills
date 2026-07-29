# Session state machine

Prefix **every** message with current state. Not only the first.

States: `CHECK_STATUS` | `WORKING` | `VERIFY` | `COMPLETE` | `AWAITING_COMMIT` | `MARK_COMPLETE` | `BLOCKED`

## Files (project `.claude/`)

| File | Purpose |
|------|---------|
| `tasks.md` | Checklist |
| `requirements.md` | Specs + verification steps |
| `session.md` | Current state for resume |

## CHECK_STATUS

1. `pwd` to confirm project root.
2. Read only `.claude/session.md`.
3. Route: Complete/ready to commit → `AWAITING_COMMIT`; in progress/missing → `WORKING`; blocked → `BLOCKED`.
4. Do not read other files, launch agents, or work.

## WORKING

1. Read `requirements.md` and `tasks.md`.
2. Implement current task only (patterns: fn(args, deps), Result, Zod at boundaries).
3. Update `session.md` on start / TDD notes / blocker / ready for VERIFY.
4. One task at a time. On blocker → document and `BLOCKED`.

## VERIFY

1. Read Verification section from `requirements.md`.
2. Run ALL commands; show output verbatim.
3. All pass → `COMPLETE`. Any fail → `WORKING`.

## COMPLETE

Update `session.md` Status=`Complete` → `CHECK_STATUS`. Do not ask permission here.

## AWAITING_COMMIT

Ask: "Task X is complete. May I mark it as complete in tasks.md?" STOP and wait.
Yes → `MARK_COMPLETE`. No → stop.

## MARK_COMPLETE

Mark `[x]` in `tasks.md`; set next task Status=`in progress` in `session.md` → `CHECK_STATUS`.

## BLOCKED

Explain issue and what was tried. STOP. Never improvise workarounds. Resume only on user guidance.

## Quick reference

| State | Action | Exit |
|-------|--------|------|
| CHECK_STATUS | Read session.md | Status-based |
| AWAITING_COMMIT | Ask, STOP | User yes/no |
| MARK_COMPLETE | Update files | → CHECK_STATUS |
| WORKING | Implement | → VERIFY / BLOCKED |
| VERIFY | Run checks | → COMPLETE / WORKING |
| COMPLETE | Status=Complete | → CHECK_STATUS |
| BLOCKED | Explain, STOP | User guidance |
