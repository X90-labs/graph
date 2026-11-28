# Moving from Docker Compose to Kubernetes

Development is full Docker Compose. This guide describes how the same
configuration moves to Kubernetes, and which properties of the repository make
that a packaging task instead of a rewrite.

**Status.** Starter Kustomize manifests exist in
[`infra/kubernetes`](../../infra/kubernetes/README.md) and a Jenkins pipeline in
[`Jenkinsfile`](../../Jenkinsfile). The manifests were rendered and cross-checked,
and the images were run with the same restrictions the manifests set, but
**nothing has been applied to a cluster**: no cluster was available. No Helm chart
exists. The properties in the first section were checked locally; the checks are
named.

## What already supports the move

| Property | How it holds today | Checked |
| --- | --- | --- |
| Twelve-factor configuration | Every setting is an environment variable. No config file is baked into an image. | Read from the code of each service |
| One health route per service | `GET /health` on api, engine, and ai; `GET /` on web. Starter services have no dependencies, so one route serves liveness, readiness, and startup. | Called on each service |
| Stateless services | api, engine, ai, and web hold no local state and mount no volumes. | Compose file |
| Graceful stop on `SIGTERM` | engine and web exit 0; api and ai exit 143 after their shutdown hooks run (NestJS and uvicorn re-send the signal). All stop within 15 ms with no traffic. | `kill -TERM` on each native process |
| Logs on stdout and stderr | The engine writes JSON to stderr, the API writes JSON to stdout, the AI service writes uvicorn text. Nothing writes log files. | Read from the code |
| Numeric non-root user | `1000:1000` for api and web, `65532:65532` for engine and ai. Kubernetes can verify `runAsNonRoot` only for a numeric user. | `id bun` in the base image; Dockerfiles |
| Production image targets | `api` and `engine`: target `runtime`. `web`: target `runtime` (only the adapter-bun output). `ai`: the single stage. | Each built and started |
| Read-only root filesystem | web, api, engine, and ai start and answer `/health` with `--read-only`, `--cap-drop ALL`, and `no-new-privileges`, and need no writable `/tmp`. | `docker run` with those flags |
| MySQL as non-root | MySQL runs as uid 999 with all capabilities dropped and executes the init script directly, as a mounted ConfigMap does. | `docker run --user 999:999` |
| Service names equal Compose names | `api`, `engine`, `ai`, `web`, `mysql`. Kubernetes `Service` objects with the same names keep `ENGINE_URL=http://engine:8081` and `AI_URL=http://ai:8000` valid unchanged. | Compose file |
| Fixed container ports | api 8080, engine 8081, ai 8000, web 5173. Host ports exist only in Compose. | Compose file |
| Pinned images | `mysql:8.4`, `nginx:1.30-alpine`, `oven/bun:1.4.0`, and so on. | Compose file and Dockerfiles |

## Compose to Kubernetes mapping

| Compose | Kubernetes |
| --- | --- |
| Service `api`, `engine`, `ai`, `web` | A `Deployment` plus a `ClusterIP` `Service` with the same name and port |
| Profiles (`web`, `api`, `engine`, `ai`, `database`, `gateway`, `full`) | Independent releases or Kustomize bases. `full` is the whole set. Nothing forces one component to deploy another. |
| `healthcheck` | `livenessProbe`, `readinessProbe`, `startupProbe` (see below) |
| `environment` (non-secret) | `ConfigMap` mounted with `envFrom` |
| `*_DB_PASSWORD`, `MYSQL_ROOT_PASSWORD`, `REDIS_PASSWORD` | `Secret`, never in a `ConfigMap` or an image |
| Published `ports` and `HTTP_BIND` | Not applicable. Expose only through an `Ingress`. |
| Service `nginx` | Replaced by an `Ingress`. Rules: `/api/` to `api:8080`, `/` to `web:5173`. The `nginx` service is not deployed. |
| engine and ai are not routed by Nginx | Keep them `ClusterIP` with no `Ingress`, and add a `NetworkPolicy` that admits only `api` |
| `mysql` and `mysql_data` | A `StatefulSet` with a `PersistentVolumeClaim`, or a managed MySQL. A managed database is usual for production. |
| `infra/mysql/initdb.d` | A one-time `Job` that runs the same SQL, or the same script mounted into the StatefulSet at `/docker-entrypoint-initdb.d`. Against a managed database, run the SQL once with an admin account. |
| Per-service migrations (none yet) | One `Job` per service, run before the rollout (Helm pre-upgrade hook or an `initContainer`), each using only its own account |
| `redis`, `chroma` (optional) | `StatefulSet` or a managed service, only when a feature needs them |
| `desktop-builder` | Not deployed. It is a CI and development tool. |
| `depends_on` (not used) | Not needed. Readiness probes and client retries handle start order. |
| `name: graph`, bridge network | A namespace. Service DNS replaces the bridge network. |

## Probes

All four application images answer HTTP on a fixed port. Values below match the
Compose health checks and are a starting point to tune against real startup time.

| Deployment | Path and port | `startupProbe` | `readinessProbe` | `livenessProbe` |
| --- | --- | --- | --- | --- |
| api | `/health` on 8080 | 3 s period, 10 failures | 10 s period | 10 s period, 5 failures |
| engine | `/health` on 8081 | 3 s period, 10 failures | 10 s period | 10 s period, 5 failures |
| ai | `/health` on 8000 | 3 s period, 20 failures | 10 s period | 10 s period, 5 failures |
| web | `/` on 5173 | 3 s period, 10 failures | 10 s period | 10 s period, 5 failures |

Today `/health` only proves the process is alive. When a service gains a
dependency (MySQL, another service), add a separate readiness route that checks
it, and keep liveness independent of dependencies so a database outage does not
restart healthy pods.

The engine image is `scratch` and has no shell or `curl`. Use an `httpGet` probe,
which needs neither. The binary also has `graph-engine healthcheck` for an `exec`
probe.

## Images

Compose builds from the repository. Kubernetes needs the same images in a registry.

| Image | Build command | Listens on |
| --- | --- | --- |
| api | `docker build -f services/api/Dockerfile --target runtime .` | 8080 |
| engine | `docker build --target runtime services/engine` | 8081 |
| ai | `docker build services/ai` | 8000 |
| web | `docker build -f apps/web/Dockerfile --target runtime .` | 5173 |

The api and web builds use the **repository root** as the build context because
they are Bun workspace members. Tag images with the commit SHA, not `latest`.
Pick the registry and the tagging scheme when you set up the pipeline.

Runtime settings for a pod are in the
[configuration tables of the root README](../../README.md#configuration). Notable
points: containers must listen on `0.0.0.0`; the web image needs `ORIGIN` set to
its public URL; the three database names and accounts are reserved but disabled.

## Pod security

The manifests set `runAsNonRoot: true`, the numeric `runAsUser` above,
`allowPrivilegeEscalation: false`, all capabilities dropped,
`readOnlyRootFilesystem: true`, and the `RuntimeDefault` seccomp profile on the four
application pods. Each image was tested with the equivalent Docker flags (see the
table above). That tests the images, not a cluster: admission policies, a different
container runtime, or volume ownership can still behave differently. MySQL (dev
overlay only) is not read-only because it writes its data directory.

## Shutdown and rollouts

Every service stops within milliseconds when idle. With in-flight requests, the
engine allows 10 seconds to drain. Use a `terminationGracePeriodSeconds` of at
least 30 (the manifests use 30). A short pre-stop delay helps the endpoint leave
the `Service` before `SIGTERM`. The engine image is `scratch`, so a `sleep` command
is unavailable; use the `sleep` lifecycle action, which needs Kubernetes 1.30 or
newer. The manifests do not set one.

## Secrets and databases

The passwords in `.env.example` are development placeholders. In a cluster, create
one `Secret` per service holding that service's MySQL password, and mount it only
into that service. Preserve the isolation of the Compose setup: three databases,
three accounts, each account limited to its own database, and no service reading
another's tables.

## Migration checklist

1. Review the starter Kustomize manifests, then choose an ingress controller, a
   registry, and where MySQL runs, and decide whether Kustomize stays or Helm
   replaces it. Record the choices in an ADR.
2. Build the four images in CI and push them with immutable tags.
3. Create the namespace, `ConfigMap`s, and `Secret`s.
4. Provision MySQL and run the init SQL once.
5. Deploy `engine` and `ai`, then `api`, then `web`, each with its probes.
6. Add the `Ingress` and the `NetworkPolicy` objects.
7. Run `bash scripts/verification/smoke-test.sh` against the ingress address, and
   repeat the `SIGTERM` and probe checks from the table above in the cluster.
8. Only then remove or stop using the Compose-specific parts (`HTTP_BIND`, host
   port variables, the Nginx gateway) for that environment. Keep Compose for
   local development.

## Deliberately not decided yet

Helm versus Kustomize for production, the ingress controller and class, the
registry, managed versus in-cluster MySQL, the secret store, autoscaling, the
observability stack, resource sizes, and whether the optional Redis, Chroma, or
Neo4j services are ever deployed. Only the `dev` overlay exists. These need a real target environment and are
left to an ADR when the migration starts.
