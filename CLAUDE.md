# Project Guidelines

Guidelines for maintaining and contributing to jag-reehal-real-claude-skills.

## Version Management (MANDATORY)

When making ANY change to this repository, you MUST increment versions appropriately:

### Which Version to Bump

1. **Modifying a skill** (e.g., `skills/fn-args-deps/SKILL.md`):
   - Bump the skill's own `version` field in frontmatter
   - Consider bumping plugin version in `.claude-plugin/marketplace.json` if significant

2. **Modifying a command** (e.g., `commands/verify-patterns.md`):
   - Bump plugin version in `.claude-plugin/marketplace.json`

3. **Adding a new skill**:
   - Set new skill version to "1.0.0"
   - Bump plugin version in `.claude-plugin/marketplace.json`

4. **Adding a new command/agent**:
   - Bump plugin version in `.claude-plugin/marketplace.json`

### Version Format

- Semantic versioning: `MAJOR.MINOR.PATCH`
- **Patch** (1.0.0 → 1.0.1): Bug fixes, clarifications, minor improvements
- **Minor** (1.0.0 → 1.1.0): New patterns, significant enhancements, new examples
- **Major** (1.0.0 → 2.0.0): Breaking changes, pattern modifications

**Why:** Claude Code caches plugins by their version. Bumping versions ensures users get updates.

## Skill Structure

Skills follow the create-skill contract: concise, unambiguous, progressively disclosed, agent-actionable.

### Frontmatter Requirements

Every skill must have:

```yaml
---
name: skill-name
description: >-
  [Third-person capability]. Use this skill when [triggers/phrasing].
  Do not use when/for [material near misses / adjacent skills].
version: 1.0.0
libraries: ["library1", "library2"]  # Optional, if skill requires specific libraries
---
```

- `name`: lowercase kebab-case, ≤64 chars, must match the skill directory
- `description`: ≤1024 chars; put **all** activation guidance here (body loads only after activation)
- Literal phrases required: `Use this skill when` (or `whenever`) and material `Do not use when/for`
- No ellipsis (`...` / `…`) or placeholder sentinels in frontmatter

### Content Structure

Keep `SKILL.md` roughly under 150 lines. Prefer short headings, compact bullets, numbered procedures.

1. **Critical rules** — iron laws, safety, mandatory resource loads
2. **Workflow** — numbered steps; repeat “Before X, read `references/...`” at the step
3. **Resources** — only real one-level-deep files with purpose + read/use/run condition
4. **Validation** — exact checks and expected outcomes
5. **Constraints** — non-goals, judgment boundaries, adjacent-skill notes

Move WRONG vs CORRECT examples, long tables, CLI catalogs, and deep procedures into `references/`. Use `assets/` for templates and `scripts/` for fragile deterministic work.

### Writing Guidelines

- **Be specific** — file:line references, concrete examples
- **Show patterns** — WRONG vs CORRECT in `references/` when they change execution
- **Cross-skill refs** — skill names only (`fn-args-deps`), never relative paths to another skill's `SKILL.md`
- **Keep it practical** — actionable guidance after activation; no duplicated When-to-Use in the body

### Validation

From the repo root, after adding or editing skills:

```sh
node scripts/validate-skill-metadata.mjs skills
node scripts/validate-skill-links.mjs skills
```
## Command Structure

### Frontmatter

```yaml
---
argument-hint: <arg1> [optional-arg]
description: What the command does
---
```

### Content

- Clear procedure with numbered steps
- Error handling for edge cases
- Integration with agents when applicable
- Output format specifications

## Agent Structure

### Frontmatter

```yaml
---
name: agent-name
description: What the agent does
tools: Read, Glob, Grep, Bash  # List allowed tools
---
```

### Content

- Clear role definition
- Specific procedures to follow
- Output format requirements
- Error handling

## Pattern Alignment

All skills must align with the source material from `/Users/jreehal/dev/js/typescript-classes-functions/src/posts`.

When adding or modifying skills:
1. Check the corresponding post in the source directory
2. Ensure all patterns from the post are covered
3. Include code examples that match the post's style
4. Reference the post if adding new content

## Testing Skills

Before committing changes:
1. Run `node scripts/validate-skill-metadata.mjs skills` and `node scripts/validate-skill-links.mjs skills`
2. Verify examples compile (if TypeScript)
3. Check that all file:line references are accurate
4. Ensure WRONG vs CORRECT examples in `references/` are clear
5. Verify cross-skill name references remain accurate

## Documentation Standards

- Use code blocks with language tags
- Include file paths in examples: `src/domain/get-user.ts`
- Show line numbers when relevant: `src/api/handlers.ts:45`
- Use tables for comparisons
- Include diagrams for complex flows (ASCII art is fine)

## Naming Conventions

- **Skills:** kebab-case (`fn-args-deps`, `result-types`)
- **Commands:** kebab-case (`verify-patterns`, `init-project`)
- **Agents:** kebab-case (`pattern-checker`)
- **Files:** UPPERCASE for special files (`CLAUDE.md`, `README.md`)

## Integration Points

Skills should reference each other:
- `fn-args-deps` → enables `testing-strategy`
- `result-types` → used by `resilience` workflows
- `validation-boundary` → feeds into `result-types`
- `observability` → wraps `fn-args-deps` functions

When modifying a skill, check if other skills reference it and update accordingly.

## Hooks

The base plugin's `hooks/hooks.json` registers a `Stop` hook that runs `hooks/tools/checks.sh` when Claude finishes a turn:

- Typechecks (project `typecheck` script, else local `tsc --noEmit`) and lints (project `lint` script) any TypeScript project.
- On failure, prints errors to stderr and exits `2`, so Claude fixes them before stopping; on success, exits `0` silently.
- Tests are opt-in via `HOOK_RUN_TESTS=1`.
- Uses `Stop` (not `PostToolUse`) so checks run once on a consistent tree; a `stop_hook_active` guard prevents loops on unfixable failures.

When editing `checks.sh`, keep it sandbox-safe (no network), fast by default, and exit `0` for non-TS projects so it stays a no-op elsewhere.

## Marketplace Distribution

The `.claude-plugin/marketplace.json` file controls distribution:

- Update plugin `version` when making changes
- Keep `description` accurate
- Maintain `keywords` for discoverability
- Ensure `license` is correct (MIT)

## Contributing

When adding new content:
1. Follow existing structure and style
2. Align with source posts
3. Update README.md to include new skills/commands
4. Bump versions appropriately
5. Test that examples work
6. Verify integration with existing patterns



