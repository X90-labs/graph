# 0006. Compose profiles, Bun workspaces, and Kubernetes-ready packaging

Status: Accepted

## Context

Developers must be able to work on one component without starting the others.
Development is full Docker, but production is expected to move to Kubernetes.

## Decision

- Every Compose service has its own profile. `full` is the explicit set of web,
  api, engine, ai, mysql, and nginx. Redis, Chroma, and the Rust builder are
  opt-in and never in `full`.
- One Bun workspace covers `apps/web`, `services/api`, `packages/contracts`, and
  `packages/design-system`, with one root `bun.lock`. Cargo, Go, uv, Gradle, NuGet,
  and Swift Package Manager keep their own tools.
- Containers follow Kubernetes-friendly rules: configuration only from
  environment variables, one health route, stateless processes, graceful
  `SIGTERM`, logs on stdout and stderr, a numeric non-root user, pinned images, a
  production target per image, and service names and ports that a Kubernetes
  `Service` can reuse.
- Kubernetes manifests were not part of this decision. ADR 0008 later added
  starter manifests.
- `package.json` scripts are the one list of commands. `make` calls them and
  checks the host before running platform-specific targets.

## Consequences

- The web and API Dockerfiles build from the repository root because they belong
  to a workspace.
- Moving to Kubernetes is packaging work, described in
  `docs/deployment/kubernetes.md`. Manifest tooling, ingress, registry, and the
  database location are decided then.
- Moving the web app's lockfile into the workspace re-resolved a few development
  dependencies (SvelteKit 3.4.0 to 3.4.1, Vite 8.3.8 to 8.4.0, ESLint 10.15 to 10.16).
