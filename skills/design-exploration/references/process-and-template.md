# Design exploration process and template

## Question patterns

Good multiple choice (one question):

```
How should we handle authentication?
1. JWT tokens (stateless, scalable)
2. Session cookies (simpler, server-managed)
3. OAuth delegation (external provider)
Which fits your needs?
```

Good focused open-ended: "What should happen when a session expires mid-operation?"
Bad: multiple questions in one message; leading "You want JWT, right?"

## YAGNI

Remove nice-to-haves. Ask "Do we need this for v1?" Never add features "while we're at it" or for hypothetical futures.

## Design document template

```markdown
# [Feature Name] Design

**Goal:** [One sentence]

**Constraints:**
- [List]

## Architecture
[2-3 sentences + diagram if helpful]

## Components

### [Component 1]
- Purpose / Inputs / Outputs / Error cases

## Data Flow
[Sequence or flow]

## Error Handling
| Error | Response |
|-------|----------|

## Testing Strategy
- Unit / Integration / Edge cases

## Open Questions
- [ ] [Unresolved]
```

Save to `docs/plans/YYYY-MM-DD-<topic>-design.md` and commit.
