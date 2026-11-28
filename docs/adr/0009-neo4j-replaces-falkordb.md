# 0009. Neo4j replaces FalkorDB as the optional graph store

Status: Accepted (supersedes the FalkorDB choice in ADR 0007)

## Context

ADR 0007 added FalkorDB as an opt-in graph database. The owner asked to use Neo4j
instead. Nothing used FalkorDB, so nothing depended on the choice.

## Decision

Neo4j Community 5.26 (pinned to a patch release) replaces FalkorDB in the opt-in
Compose profile `graphdb`. It has password authentication, a named data volume, a
health check, and loopback-only ports for Bolt (7687) and the browser UI (7474).
The FalkorDB service, volume, variables, image, and documentation were removed.

ADR 0007's rule is unchanged: the profile is not part of `full`, no service connects
to it, and a service may adopt it only after a new ADR that records the use case and
the data ownership.

## Consequences

- Neo4j Community is licensed under GPLv3, and Enterprise features (clustering, some
  security and backup features) are not available. Review the license before a
  service depends on it or the server is redistributed.
- Cypher is Neo4j's query language and the drivers use Bolt. FalkorDB's Redis-protocol
  commands no longer apply. Nothing in the repository used them.
- The initial password applies only when the data volume is first created; changing
  `NEO4J_PASSWORD` later needs a Cypher `ALTER USER` or a new volume.
- The engine, if it adopts Neo4j, owns that data under ADR 0004 and no other service
  reads it directly.
