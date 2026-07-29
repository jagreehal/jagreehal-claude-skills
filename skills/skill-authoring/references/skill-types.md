# Skill types and formats

Match freedom to fragility. Prefer Critical rules → Workflow → Resources → Validation → Constraints for every type; vary the middle content.

## Reference skills (CLI / APIs)

Keep a short quick-start in `SKILL.md`. Move full command catalogs to `references/`.

- Critical rules: MUST/SHOULD/NEVER for fragile operations
- Workflow: snapshot/ref interact loop or equivalent
- Resources: command reference, best practices

Examples: `agent-browser`, git helpers

## Technique skills (how-to)

Put the core pattern and steps in the body. Move long WRONG vs CORRECT blocks to `references/examples.md`.

Examples: `code-flow-analysis`, `result-types`, `fn-args-deps`

## Discipline skills (rules under pressure)

Include an Iron Law, phased gates, red flags, and a rationalization table (excuse → reality). Close loopholes explicitly ("delete means delete").

Examples: `debugging-methodology`, `verification-before-completion`, `tdd-workflow`

## Pattern skills (mental models)

Recognition cues + application steps + when not to apply. Keep recognition out of the description mechanics; put triggers in frontmatter.

## Freedom levels

| Freedom | When | Example |
|---------|------|---------|
| High (heuristics) | Multiple valid approaches | Code review guidelines |
| Medium (templates) | Preferred pattern exists | Report generation |
| Low (exact scripts) | Fragile / error-prone | Migrations, worktree setup |

## Progressive disclosure

| Content | Where |
|---------|-------|
| Critical rules, workflow, validation | `SKILL.md` |
| Heavy examples, catalogs, schemas | `references/` (one level deep) |
| Output skeletons | `assets/` |
| Deterministic helpers | `scripts/` with `--help`, clear exit codes |
