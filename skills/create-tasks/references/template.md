# Task template

```markdown
## Deliverable: [What user/stakeholder sees]

### Context
[Why it matters. MUST include file path or URL for any PRD/bug report.]

### Key Decisions and Principles
- [Decision/Principle] — [rationale]

### Delivers
[Specific outcome in user terms]

### Acceptance Criteria
- Given [context] When [action] Then [outcome]

### Dependencies
- [What must exist first]

### Related Code
- `path/to/file` — [pattern/code to use]

### Verification
[Specific commands/tests that prove it works]
```

## Process checklist

1. Slice first (Example Mapping; SPIDR if >3-4 rules or split signal).
2. Discover AC: happy/edge/error as Given-When-Then; surface questions.
3. Name with action-oriented formula.
4. Pass INVEST; max 1 day; vertical slice.
5. Gather context; key decisions; related code; verification commands.
6. Output using this template.

## Checkpoint

| Check | If no |
|-------|-------|
| ≤1 day | Split with SPIDR |
| Specific action title | Rewrite |
| Vertical for ONE thing | Restructure |
| INVEST all 6 | Fix failing criterion |
| Engineer can implement cold | Add missing context |

If PRD says "full implementation", splitting is mandatory.
