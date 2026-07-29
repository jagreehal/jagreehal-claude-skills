# Confidence scoring and examples

## Scale

| Range | Meaning |
|-------|---------|
| 0-30% | Speculation; needs significant validation |
| 31-60% | Plausible; evidence exists, gaps remain |
| 61-85% | Likely; strong evidence, minor gaps |
| 86-94% | High confidence; validated, minor uncertainty |
| 95-100% | Confirmed; fully validated |

## Calibration anchors

| Level | Meaning |
|-------|---------|
| 20% | One possibility among several |
| 40% | Points this way; key assumptions unverified |
| 60% | Supported; alternatives not ruled out |
| 80% | Strong evidence; assumptions verified |
| 95% | Direct evidence; alternatives ruled out |
| 100% | Mathematical/logical certainty only |

## Scoring adjustments (start 50%)

| Factor | Adjustment |
|--------|------------|
| Direct evidence (code/logs) | +15-25% |
| Verified assumptions | +10-15% |
| Alternatives ruled out | +10-15% |
| Falsifiability check done | +5-10% |
| Unverified critical assumptions | -15-25% |
| Plausible alternatives open | -10-15% |
| No falsifiability check | -10% |
| Circumstantial only | -10% |

## Response format

```
[X%] Confidence: [One sentence finding]

Evidence:
- [+X%] [Evidence 1]

Why not 100%:
- [-X%] [Gap 1]

To increase confidence: [What's needed]
```

## WRONG vs CORRECT

WRONG: "Complete clarity… definitely the pool is exhausted" + long report on unverified assumptions.
CORRECT: state ~40%, list evidence deltas, list gaps (no pool metrics, alternatives open), ask for metrics.

WRONG: "Thorough analysis → certain it's auth middleware."
CORRECT: ~75% with file:line evidence and remaining gaps (clock sync, other middleware).

## Rationalizations

| Rationalization | Reality |
|---|---|
| Thorough analysis = confident | Thoroughness ≠ evidence quality |
| Percentage looks unprofessional | False certainty is worse |
| 90% is close enough to assert | State 90% and the 10% gap |
| Gap analysis too verbose | Gap is actionable; keep it tight |
| Can't measure numerically | Discipline is subtracting for assumptions, not precision |
