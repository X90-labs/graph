# Architecture

Graph is a polyglot monorepo. Each platform uses its native stack and each
service uses the language that suits its job. The parts share a **contract**, not
code: one OpenAPI document, one set of design tokens, and generated SDKs.

## Components

| Component | Stack | Authority |
| --- | --- | --- |
| `apps/web` | SvelteKit, TypeScript, Bun | Web presentation |
| `apps/desktop-windows` | Rust, GPUI Kit | Windows presentation |
| `apps/desktop-linux` | C#, .NET 10, GTK4 | Linux presentation |
| `apps/desktop-macos` | Swift, SwiftUI | macOS presentation |
| `apps/mobile/android` | Kotlin, Jetpack Compose | Android presentation |
| `apps/mobile/ios` | Swift, SwiftUI | iOS presentation |
| `services/api` | NestJS, Bun, Fastify | The public business API |
| `services/engine` | Go, Gin | Computation: graphs, workflows, scheduling |
| `services/ai` | Python, FastAPI, uv | Research intelligence and scientific computing |
| `packages/contracts` | OpenAPI 3.1 | The public API contract |
| `packages/design-system` | Design tokens (JSON) | Platform-neutral visual values |
| MySQL 8.4 | One instance, three databases | Persistence, split by owner |
| Nginx 1.30 | Reverse proxy | Optional development gateway |

The clients are independent. Each opens a window or page titled "Graph Research
Labs" and has **no runtime dependency** on any backend, Docker, or the network.

## Service boundaries

`services/api` is a **modular monolith**. When a domain arrives (authentication,
organizations, projects, documents, and so on) it becomes a NestJS module inside
this service. It does not become a new microservice. It is the only service that
clients, and later the gateway, reach.

`services/engine` is the computational core: graph persistence and algorithms,
traversal, workflow compilation, DAG validation, dependency resolution,
scheduling, workers, retries, cancellation, and execution state. It does not
authenticate users, manage workspaces, or hold business rules.

`services/ai` is the research intelligence layer: agents, literature retrieval,
embeddings, retrieval-augmented generation, document extraction, NLP, statistics,
machine learning, training, inference, and experiment evaluation. It is not a
second platform API and not a workflow scheduler.

Only the starter health routes exist today. The lists above are the boundaries
future work must keep.

## Communication

```text
clients ──REST──> services/api ──REST──> services/engine
                       └─────REST──> services/ai
```

- Clients call only `services/api`.
- `services/api` calls the engine and the AI service. They never call it back and
  never call each other. If a use case needs them to cooperate, `services/api`
  orchestrates it. Allowing a new edge needs an ADR.
- Internal calls are plain HTTP REST with typed contracts.
- Every service follows the same conventions: a `/health` route, one error format
  (the `Error` schema in the contract), `X-Request-Id` and `X-Correlation-Id`
  headers, request timeouts on every outbound call, and structured logs on stdout
  or stderr. The contract defines the error format and the headers. The
  middleware that applies them is not written yet.

### Future options, deliberately not built

| Option | When it becomes worth considering |
| --- | --- |
| gRPC between the API and the engine | A stable internal contract with high call volume or streaming |
| Asynchronous jobs | Work that outlives a request, such as long workflow runs or model training |
| Event-driven design | Several consumers reacting to one change |
| A message broker | Required by jobs or events; choose it then, in an ADR |

None of these is implemented, and no broker is installed.

## Data ownership

One MySQL instance holds three databases. Each service has its own account that
can reach only its own database.

| Database | Owner |
| --- | --- |
| `graph_platform` | `services/api` |
| `graph_engine` | `services/engine` |
| `graph_ai` | `services/ai` |

Each service owns its schema, migrations, credentials, and data. A service that
needs another service's data asks it through its API. Direct cross-service table
reads and writes are not allowed. No schema or data exists yet.

## Contract, SDKs, and tokens

- `packages/contracts/openapi/graph-platform.v1.yaml` is the single source of
  truth for the public API. The server implements it; clients and SDKs derive
  from it.
- `packages/sdk` is the planned home of generated clients (TypeScript, Rust, C#,
  Kotlin, Swift, Go, Python). Only the plan exists.
- `packages/design-system/tokens.json` holds platform-neutral color, typography,
  spacing, radius, theme mode, and locale values. Each platform maps them to its
  own native styling. UI components are never shared across languages.

## Infrastructure

The Compose topology gives each service a separate profile on one bridge
network, so one component never forces another to start. `full` is the explicit
shortcut for web, api, engine, ai, mysql, and nginx. Redis, Chroma, Neo4j, and the
Rust builder are opt-in and never part of `full`.

Desktop and mobile clients run natively. Docker supplies only the web and
backend services, MySQL, the gateway, and an optional Linux Rust build
environment. Starter Kustomize manifests in `infra/kubernetes` and a `Jenkinsfile`
describe the move to a cluster; see the
[Kubernetes migration guide](../deployment/kubernetes.md) and the
[ADR index](../adr/README.md) for the decisions behind it.
