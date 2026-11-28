# 0004. One MySQL instance, three databases, three accounts

Status: Accepted

## Context

Each service must own its data, but running three database servers during
development is heavy.

## Decision

One MySQL 8.4 instance with `graph_platform` (api), `graph_engine` (engine), and
`graph_ai` (ai). Each service has its own account with privileges on only its own
database. `infra/mysql/initdb.d/01-service-databases.sh` creates them on first
start. Each service owns its schema and migrations. There are no tables, no seed
data, and no cross-service table access.

## Consequences

- The init script runs only on an empty data volume. A volume from an earlier
  single-database setup must be removed to adopt this.
- Splitting a database onto its own server later needs only a connection string
  change, because ownership is already separate.
- PostgreSQL, Neo4j, Redis, vector, and search stores are not part of the default
  stack. Redis and Chroma exist only as opt-in Compose profiles.
