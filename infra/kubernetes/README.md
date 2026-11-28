# Kubernetes manifests (starter)

Kustomize manifests for the four applications. They are a **starter**: rendered and
cross-checked, but never applied to a cluster. See
[the migration guide](../../docs/deployment/kubernetes.md) for the reasoning and the
Compose-to-Kubernetes mapping, and [Jenkins](../jenkins/README.md) for the pipeline.

```text
infra/kubernetes/
├── base/            namespace, api, engine, ai, web, ingress, network policies
└── overlays/dev/    adds in-cluster MySQL, dev secrets, and the local image tag
```

| Resource | Notes |
| --- | --- |
| `Deployment` and `Service` per app | Same names and ports as Compose: `api:8080`, `engine:8081`, `ai:8000`, `web:5173` |
| `ConfigMap` per app | The same variables as Compose; internal URLs use Service names |
| `Ingress` | Publishes `/api` to `api` and `/` to `web` on host `graph.localhost`. The engine and AI have no route |
| `NetworkPolicy` | The engine and AI accept traffic only from `api` (enforced only if the cluster's network plugin supports it) |
| MySQL (`dev` overlay only) | A `StatefulSet` with the same init script and config as Compose; three databases, three accounts |
| `Secret` (`dev` overlay only) | `graph-db-credentials`, with the development placeholders from `.env.example` |

Every pod runs as a numeric non-root user with a read-only root filesystem, no
privilege escalation, all capabilities dropped, and the default seccomp profile.
Each image was started with those restrictions in Docker and answered its health
route. Resource requests and limits are starting values: measure before relying on them.

## Render and check

The overlay reads MySQL files shared with Compose from outside its folder, so
rendering needs the load-restrictor flag:

```bash
kubectl kustomize infra/kubernetes/overlays/dev --load-restrictor=LoadRestrictionsNone
bun run check:kubernetes     # renders, then cross-checks selectors, ports, ConfigMaps, Secrets, Ingress
```

Without a local `kubectl`, use the official image:
`docker run --rm -v "$PWD:/work:ro" -w /work registry.k8s.io/kubectl:v1.37.0 kustomize infra/kubernetes/overlays/dev --load-restrictor=LoadRestrictionsNone`.

## Try it on a local cluster

Not done in this repository. With `kind` or `minikube` installed:

```bash
docker build -f services/api/Dockerfile --target runtime -t graph-api:dev .
docker build -f apps/web/Dockerfile --target runtime -t graph-web:dev .
docker build --target runtime -t graph-engine:dev services/engine
docker build -t graph-ai:dev services/ai
kind load docker-image graph-api:dev graph-engine:dev graph-ai:dev graph-web:dev
kubectl apply -k infra/kubernetes/overlays/dev --load-restrictor=LoadRestrictionsNone
```

## Before using it for anything real

- Replace the dev secrets. Supply `graph-db-credentials` from a secret store.
- Set the `Ingress` host and class, and `ORIGIN` in `web-config`, to your real URL.
- Choose a registry and push images by commit id; the overlay's `images:` maps names to tags.
- Use a managed MySQL or harden the StatefulSet, then drop the `dev` MySQL.
- Add an overlay per environment, and decide on Helm or Kustomize in an ADR.
