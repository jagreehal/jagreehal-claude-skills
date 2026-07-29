# Edge Case Checklists

Systematically consider cases by input type when expanding coverage.

## Numbers

- Zero, negative, near `MAX_SAFE_INTEGER` / `MIN_SAFE_INTEGER`
- Decimal precision (`0.1 + 0.2`), NaN, ±Infinity, off-by-one boundaries

## Strings

- Empty `""`, whitespace only, very long (10K+)
- Unicode (emoji, RTL, combining), quotes/backslashes/null bytes
- Injection patterns, leading/trailing whitespace, case sensitivity

## Collections

- Empty, single element, duplicates, nested, circular refs
- Very large, sparse arrays, mixed types

## Dates and times

- Leap years, DST transitions, timezones
- Midnight / end of day, year boundaries, invalid dates
- Unix epoch edges, far future/past

## Null and undefined

- `null`, `undefined`, missing optional props, explicit `undefined` vs missing key

## Domain-specific

- Email (plus signs, subdomains, invalid TLD)
- URLs, phones, addresses, currency rounding, percentages (0 / 100 / over)

## Violated domain constraints

- Uniqueness (duplicate IDs/emails), orphaned relationships
- Ordering violations, range breaches, state inconsistencies
- Format mismatches, temporal ordering (end before start)

## Bug clustering

When you find one bug:

1. Same function, similar inputs (null → undefined → empty)
2. Same pattern, different locations (auth mishandle → other endpoints)
3. Same assumption (off-by-one → other boundaries)
4. Same data type (DST failure → other time edges)
