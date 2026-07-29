# Skill quality checklist

Complete before finalizing or substantially revising a skill. Record evidence, not intent.

## Purpose and evidence

- One coherent job, explicit non-goals, clear adjacent-skill boundaries
- Two or three realistic use cases with inputs, outputs, success criteria
- Two or three strong near misses naming the correct adjacent skill or workflow
- Tool names, flags, schemas, paths, and examples checked for staleness

## Frontmatter and routing

- `name` is lowercase kebab-case, ≤64 chars, matches directory
- `description` ≤1024 chars with third-person capability + `Use this skill when` + material `Do not use when/for`
- All activation guidance is in the description, not the body
- No ellipsis, `REPLACE_ME`, or other placeholders

## Main body

- Critical rules, fragile sequencing, validation, and safety appear early
- Roughly ≤150 lines; conditional detail in `references/`
- Short headings, compact bullets, numbered procedures
- Cross-skill refs use skill names, not relative `SKILL.md` paths
- No body `## When to Use` / duplicated routing

## Resources

- Every linked file exists one level deep with purpose + read/use/run condition
- Mandatory resources named early and repeated at the point of use
- No empty resource dirs or unreferenced files

## Validation

```sh
node scripts/validate-skill-metadata.mjs path/to/skill
node scripts/validate-skill-links.mjs path/to/skill
```
