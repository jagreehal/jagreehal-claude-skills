# Mutation Testing — Examples

## WRONG — coverage without detection

```typescript
// src/pricing.ts
export function applyDiscount(total: number, tier: string): number {
  if (tier === 'gold' && total >= 100) return total * 0.9;
  return total;
}

// 100% coverage, kills almost nothing
it('applies discount', () => {
  const result = applyDiscount(200, 'gold');
  expect(result).toBeLessThan(200); // survives * 0.9 → * 0.5
  expect(applyDiscount(50, 'basic')).toBeDefined(); // asserts nothing
});
```

## CORRECT — boundary + exact values

```typescript
it('gives gold tier 10% off at the £100 boundary', () => {
  expect(applyDiscount(100, 'gold')).toBe(90); // kills >= → >, 0.9 changes
});

it('does not discount gold below £100', () => {
  expect(applyDiscount(99.99, 'gold')).toBe(99.99); // kills boundary shift
});

it('does not discount other tiers', () => {
  expect(applyDiscount(200, 'basic')).toBe(200); // kills && → ||
});
```

## Kill-survivor loop

1. Keep or recreate the mutant
2. Write smallest behavior test that fails against it for the right reason
3. Restore production code
4. Verify the new test passes
5. Re-run Stryker on file/line range, then branch diff
