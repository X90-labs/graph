# 0002. Three backend services with a one-way dependency graph

Status: Accepted

## Context

The product will need an authenticated business API, a computational core for
graphs and workflows, and a layer for AI and scientific computing. Splitting
every domain into a microservice would multiply operational cost before any
domain exists.

## Decision

Exactly three services:

| Service | Stack | Visibility | Role |
| --- | --- | --- | --- |
| `services/api` | NestJS on Bun with the Fastify adapter | Public | Business API; a modular monolith |
| `services/engine` | Go with Gin | Internal | Graph and workflow computation |
| `services/ai` | Python with FastAPI and uv | Internal | Research intelligence |

The dependency graph is one-way: clients call `services/api`; `services/api` calls
`services/engine` and `services/ai`; the engine and the AI service call nothing.
New business domains become NestJS modules, not new services. Internal calls are
plain REST with typed contracts.

gRPC, asynchronous jobs, an event-driven design, and a message broker are
possible later. None is built or installed.

The Python service is named `ai` (the folder, the package `graph_ai`, the Compose
service, and the `AI_*` variables).

## Consequences

- Bun is the NestJS **runtime**, not only the package manager. Bun does not
  type-check, so `tsc --noEmit` runs as its own step. Bun 1.4.0 emits the
  decorator metadata NestJS dependency injection needs; the starter tests it.
- Go used to be `services/api`; its code moved to `services/engine`. The versioned
  health route moved to the new API, because the engine is internal.
- Letting the engine and the AI service call each other, or calling back into the
  API, needs a new ADR.
