# Skill authoring examples

## Descriptions

WRONG — workflow summary (model may skip the body):

```yaml
description: Code review with two passes - first for spec compliance, then for quality
```

WRONG — vague / first person / no near miss:

```yaml
description: Helps with testing
description: I extract text from PDFs
```

CORRECT:

```yaml
description: >-
  Extracts text and tables from PDF files and fills forms. Use this skill when
  working with PDFs, forms, or document extraction. Do not use when/for
  generating PDF reports from scratch or general document writing.
```

CORRECT — discipline:

```yaml
description: >-
  Debugs failures by gathering evidence before proposing fixes. Use this skill
  when a test fails, a build breaks, or behavior is unexpected, before changing
  code. Do not use when/for implementing a known fix already diagnosed via
  code-flow-analysis.
```

## Body anti-patterns

| Anti-pattern | Fix |
|--------------|-----|
| Body `## When to Use` duplicating frontmatter | Delete; keep routing in description |
| `](../other/SKILL.md)` links | Use skill name `other` |
| Nested references (`SKILL` → a → b → detail) | One level deep only |
| Explaining basics Claude already knows | Delete |
| Overview essay before critical rules | Lead with Critical rules |

## MUST / SHOULD / NEVER

WRONG — vague: `MUST: Handle errors properly`

CORRECT:

```markdown
- MUST: Catch errors at boundaries; log with stack trace
- NEVER: Swallow errors silently
```

## Discipline rationalization table

| Excuse | Reality |
|--------|---------|
| Too simple to need process | Simple issues have root causes too |
| Emergency, no time | Systematic is faster than thrashing |
| I'm confident | Confidence is not evidence |
| Just this once | No exceptions |

## Evaluation sketch

Prefer 3–5 should-trigger prompts and 2–3 near misses judged from the description alone, plus one representative real-use task. Do not build a benchmark framework for a small skill.
