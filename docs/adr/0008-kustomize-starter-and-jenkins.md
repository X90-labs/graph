# 0008. Starter Kustomize manifests and a Jenkins pipeline

Status: Accepted (amends ADR 0006, which shipped no manifests)

## Context

ADR 0006 made the images Kubernetes-ready but shipped no manifests. The owner then
asked for Kubernetes configuration and Jenkins as a starter, while development
stays on Docker Compose. No cluster and no Jenkins server were available, so
nothing could be applied or run.

## Decision

- Kubernetes configuration is Kustomize under `infra/kubernetes`: a `base` for the
  four applications and a `dev` overlay that adds in-cluster MySQL and development
  secrets. Kustomize needs no extra tooling beyond `kubectl`. Names, ports, and
  environment variables match `compose.yaml`.
- Every application pod sets a numeric non-root user, a read-only root filesystem,
  no privilege escalation, dropped capabilities, and the default seccomp profile.
- The `Jenkinsfile` mirrors the GitHub workflow, selects agents by label, and adds
  optional image build, push, and deploy stages. Deploy requires a manual approval
  and credentials stored in Jenkins.
- This repository does not start a Jenkins controller.
- No Helm chart is written. Whether production uses Helm or Kustomize is decided
  when a real environment exists.

## Consequences

- The manifests and the pipeline are checked statically only: the manifests were
  rendered and cross-checked, and the pipeline's Groovy grammar was parsed. Neither
  has run.
- `compose.yaml` and the manifests describe the same system twice. A change to a
  port, a variable, or a probe must be made in both, and the cross-check script
  (`bun run check:kubernetes`) guards the manifests' internal consistency but not
  their agreement with Compose.
- The `dev` overlay reads MySQL files shared with Compose from outside its folder,
  so rendering needs `--load-restrictor=LoadRestrictionsNone`.
- Secrets in the overlay are development placeholders. Real environments must
  supply their own.
