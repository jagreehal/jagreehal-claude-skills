# 8-Dimension Design Analysis Protocol

Small-scale review of a class, module, or small related set. Evidence-based only.

## Steps

1. **Understand first** — invoke `code-flow-analysis`. Map structure, responsibilities, deps, behavior with file:line refs.
2. **Evaluate all 8 dimensions** in order (below).
3. **Report findings** with severity, file:line, code snippets, actionable before/after.

### ALWAYS

- Auto-invoke `code-flow-analysis` first
- file:line + real snippets for every finding
- Justify Critical vs Suggestion
- Evidence only — no speculation

### NEVER

- Analyze code you haven't understood
- Generic "could be better" without specifics
- Skip dimensions
- Suggest without showing code
- Use "probably/might/maybe" without evidence
- Highlight what works well — focus on improvements

### SKIP

- Nitpicks, pure style prefs, premature opts without evidence, subjective opinions

## Dimensions

### 1. Naming

Violations: `data`/`utils`/`helper`/`manager`/`handler`; unclear `process()`/`handle()`; inconsistent synonyms.

### 2. Coupling & cohesion

Feature envy: method uses >3 properties of another object → Tell, Don't Ask.

### 3. Immutability

Unnecessary `let`; missing `readonly`; array mutation of shared state.

### 4. Domain integrity

Anemic models (getters/setters only, logic in services). Prefer rich domain that enforces invariants.

### 5. Type system

`any`, `as`, primitive obsession, `status: string` instead of unions.

### 6. Simplicity

Dead code, duplication (>3 lines), single-impl interfaces, YAGNI.

### 7. Object calisthenics

>1 nesting level preferred max; no else (early return); methods <20 lines; files <200.

### 8. Performance

Flag only when: evidence of inefficiency AND significant gain AND no readability harm.

```typescript
// WRONG O(n²)
items.forEach(item => categories.find(c => c.id === item.categoryId));

// CORRECT O(n)
const categoryMap = new Map(categories.map(c => [c.id, c]));
```

## Output format

```markdown
## Critical Issues

### [Dimension] - [Brief Description]
**Location:** file.ts:line
**Issue:** ...
**Recommendation:** ...

## Suggestions

[Same format]
```
