# 0007. FalkorDB is an optional, unused graph store

Status: Accepted. The choice of FalkorDB was superseded by [ADR 0009](0009-neo4j-replaces-falkordb.md); the rule for optional stores still applies.

## Context

The engine is meant to own graph persistence, graph algorithms, and traversal. A
graph database could serve that. The original foundation spec excluded graph
databases, and the owner has now asked for FalkorDB in the Docker setup.

## Decision

FalkorDB 6.2.1 is available as the opt-in Compose profile `graphdb`, with
password authentication, a named data volume, and a health check. It is not part
of `full`, no service connects to it, and it has no Kubernetes manifests.

Redis and Chroma follow the same rule: they exist as opt-in profiles (`cache`,
`vector`), and a service may use any of the three only after a new ADR that
records the use case and the data ownership.

## Consequences

- Nothing in the starter depends on it, so removing the profile changes no service.
- FalkorDB's SSPLv1 license must be reviewed before a service depends on it
  (see `infra/falkordb/README.md`).
- Graph data owned by the engine must follow ADR 0004: the engine owns it and no
  other service reads it directly. The MySQL `graph_engine` database and a
  FalkorDB graph are separate stores, so the engine would own both.
- The image is large (about 750 MB), which affects first-time setup on slow
  networks.
