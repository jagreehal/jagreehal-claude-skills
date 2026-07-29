# ADR Template and Example

```markdown
# ADR-XXX: [Decision Title]

**Status:** Proposed | Accepted | Deprecated | Superseded
**Date:** YYYY-MM-DD

## Context

[What issue are we facing? What constraints exist?]

## Decision

[What did we decide?]

## Consequences

### Positive
- [Benefit]

### Negative
- [Drawback]

## Alternatives Considered

### [Option Name]
**Why rejected:** [Reason]
```

## Example

```markdown
# ADR-001: Use PostgreSQL for primary data store

**Status:** Accepted
**Date:** 2024-01-15

## Context

We need a primary data store for user data, orders, and inventory.
Requirements: ACID transactions, complex queries, team familiarity.

## Decision

Use PostgreSQL 15 as the primary data store.

## Consequences

### Positive
- ACID for financial data
- Team has 5+ years PostgreSQL experience
- Rich ecosystem; proven at expected scale

### Negative
- Vertical scaling limits (mitigate with read replicas)
- Schema migrations require coordination

## Alternatives Considered

### MongoDB
**Why rejected:** Team lacks experience; eventual consistency problematic for orders.

### DynamoDB
**Why rejected:** Complex reporting queries need extra infra; cost unpredictable.
```

## Lifecycle

```
PROPOSED → ACCEPTED → (SUPERSEDED or DEPRECATED)
```

Do not delete old ADRs. When changing a decision, write a new ADR that supersedes the old one.
