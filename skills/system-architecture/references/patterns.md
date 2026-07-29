# Architecture Patterns and Trade-offs

## Pattern selection

| Pattern | When | Trade-offs |
|---------|------|------------|
| Monolith | Small team, unclear boundaries, speed | Simple deploy; harder team scale |
| Modular monolith | Growing team, clearer boundaries | Structure without ops complexity |
| Microservices | Large org, independent deploy, clear BCs | Autonomy + operational cost |
| Serverless | Event-driven, variable load, minimal ops | Built-in scale; cold starts |

### WRONG vs CORRECT decision style

WRONG: "Netflix uses microservices."

CORRECT: Team of 5, one deploy target, evolving boundaries → modular monolith; revisit if team >15 or clear differently-scaling BCs.

## Trade-off table (fill for significant decisions)

| Dimension | Option A | Option B |
|-----------|----------|----------|
| Development speed | | |
| Operational complexity | | |
| Team independence | | |
| Consistency guarantees | | |
| Scaling characteristics | | |
| Cost (infra + people) | | |

## Database selection

| Type | Use when | Trade-offs |
|------|----------|------------|
| Relational (Postgres) | ACID, complex queries | Scaling complexity |
| Document (MongoDB) | Flexible schemas, embeds | Weaker consistency |
| Key-Value (Redis) | Cache, sessions | Limited queries |
| Graph (Neo4j) | Relationship-heavy | Specialized |
| Time-Series | Metrics, IoT | Append-optimized |

## Scalability order

1. Vertical scaling
2. Caching (CDN → app → DB)
3. Read replicas
4. Horizontal scaling
5. Sharding

## Resilience at architecture level

Retry with backoff, circuit breaker, bulkhead, timeout, graceful degradation — detail for code-level retry in `resilience`.

## API design (system level)

REST: nouns, HTTP semantics, versioning, cursor pagination, Problem Details (RFC 7807).

Event-driven: versioned schemas, partition keys for order, idempotency, dead-letter queues. Endpoint contracts: `api-design`.

## CAP and consistency

During partition, choose consistency OR availability.

| Model | Meaning | Use when |
|-------|---------|----------|
| Strong | Latest write visible | Financial |
| Eventual | Converges later | Feeds, caches |
| Causal | Cause-effect order | Collaborative edit |

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "Netflix does it this way" | Their context ≠ yours. |
| "We'll need microservices eventually" | Earn complexity when boundaries are clear. |
| "Optimize now" | Measure first. |
| "Document later" | Reasoning evaporates — write the ADR. |

## Red flags

- Designing for problems you don't have
- Premature optimization without measurement
- Trend-following as sole justification
- Undocumented irreversible decisions
- Complexity without justification
- Ignoring team capabilities
