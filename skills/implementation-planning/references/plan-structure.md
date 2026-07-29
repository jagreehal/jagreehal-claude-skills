# Implementation plan structure

## Header

```markdown
# [Feature Name] Implementation Plan

**Goal:** [One sentence]

**Architecture:** [2-3 sentences]

**Tech Stack:** [Key technologies]

---
```

## Task skeleton (TDD every task)

```markdown
### Task N: [Component Name]

**Files:**
- Create: `exact/path/to/file.ts`
- Modify: `exact/path/to/existing.ts:123-145`
- Test: `tests/exact/path/to/test.ts`

**Step 1: Write the failing test**
[complete copy-pasteable test]

**Step 2: Run test to verify it fails**
Run: `npm test path/to/test.ts`
Expected: FAIL with [message]

**Step 3: Write minimal implementation**
[complete copy-pasteable code]

**Step 4: Run test to verify it passes**
Run: `npm test path/to/test.ts`
Expected: PASS

**Step 5: Commit**
```bash
git add …
git commit -m "feat(…): …"
```
```

Bite-sized: one action per step (~2-5 minutes). If a step contains "and", split it.

Use `fn(args, deps)` and Result types in new code. Cite line numbers for modifications. Save to `docs/plans/YYYY-MM-DD-<feature-name>.md`.

## Handoff

```
Plan complete and saved to `docs/plans/<filename>.md`.
Ready to execute? I'll follow the TDD workflow for each task.
```
