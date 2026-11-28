# Architecture decision records

An ADR records one decision, why it was made, and what it costs. Add a new ADR
instead of editing an accepted one; mark the old one superseded.

| ADR | Decision | Status |
| --- | --- | --- |
| [0001](0001-native-stack-per-platform.md) | Each platform uses its own native stack | Accepted |
| [0002](0002-three-backend-services.md) | Three backend services with a one-way dependency graph | Accepted |
| [0003](0003-openapi-contract-and-design-tokens.md) | OpenAPI and design tokens are the shared layer | Accepted |
| [0004](0004-one-mysql-three-databases.md) | One MySQL instance, three databases, three accounts | Accepted |
| [0005](0005-desktop-windows-rust-gpui-linux-gtk.md) | Windows uses Rust and GPUI Kit; Linux stays on GTK4 | Accepted |
| [0006](0006-compose-profiles-and-kubernetes-readiness.md) | Compose profiles, Bun workspaces, Kubernetes-ready packaging | Accepted |
| [0007](0007-optional-graph-stores.md) | Optional stores (FalkorDB, Redis, Chroma) are opt-in and unused | Accepted; FalkorDB superseded by 0009 |
| [0008](0008-kustomize-starter-and-jenkins.md) | Starter Kustomize manifests and a Jenkins pipeline | Accepted |
| [0009](0009-neo4j-replaces-falkordb.md) | Neo4j replaces FalkorDB as the optional graph store | Accepted |

Template: Status, Context, Decision, Consequences.
