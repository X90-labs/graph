# Jenkins

The repository's [`Jenkinsfile`](../../Jenkinsfile) is a declarative pipeline that
mirrors `.github/workflows/verify.yaml`. **It has not been run on a Jenkins
server.** Only its Groovy grammar was checked, locally. Expect to adjust agent
labels and credentials when you first connect it.

## How it works

Start a build with parameters, the same way as the GitHub workflow: choose one
`COMPONENT` and only that stage runs, on the agent its toolchain needs.

| Parameter | Meaning |
| --- | --- |
| `COMPONENT` | `web`, `api`, `engine`, `ai`, `contracts`, `infra`, `kubernetes`, `desktop-linux`, `desktop-windows`, `desktop-macos`, `android`, `ios` |
| `BUILD_IMAGES` | Also build the four production images, tagged with the 12-character commit id |
| `IMAGE_REGISTRY` | Registry prefix. Empty keeps images local and skips the push |
| `DEPLOY` | Deploy to Kubernetes after a manual approval. Needs `BUILD_IMAGES` and `IMAGE_REGISTRY` |
| `K8S_OVERLAY` | Overlay under `infra/kubernetes/overlays` (only `dev` exists) |

Deploying changes a real cluster, so the pipeline stops at an `input` step until a
person approves. Nothing deploys by default.

## Agents

| Label | Needs | Used by |
| --- | --- | --- |
| any agent with Docker | Docker Pipeline plugin; runs `oven/bun:1.4.0`, `golang:1.25`, `python:3.12-slim-bookworm` | web, api, contracts, engine, ai |
| `linux && docker` | Docker Engine with Compose V2 | infra, image builds |
| `linux && kubectl` | `kubectl`, and Docker for the checker | kubernetes |
| `linux && kubectl && kustomize` | `kubectl`, `kustomize` | deploy |
| `linux && gtk4` | .NET SDK 10, `pkg-config`, GTK4 and Libadwaita headers | desktop-linux |
| `linux && android` | JDK 21 and 17, Android SDK platform 36 | android |
| `windows` | Visual Studio 2022 Build Tools (C++), Windows SDK, CMake, rustup, PowerShell | desktop-windows |
| `macos` | Xcode, Swift 6, XcodeGen | desktop-macos, ios |

Windows targets build on a Windows agent and Apple targets on a macOS agent. A
Linux agent cannot stand in for either.

## Credentials

| Credentials id | Kind | Purpose |
| --- | --- | --- |
| `graph-registry` | Username with password | `docker login` and push when `IMAGE_REGISTRY` is set |
| `graph-kubeconfig` | Secret file | `KUBECONFIG` for the deploy stage |

Never put either in the repository. Scope the kubeconfig to the `graph` namespace.

## Plugins

Pipeline (`workflow-aggregator`), Git, Credentials Binding, Docker Pipeline, and
Timestamper. All are standard plugins.

## Not included

A Jenkins controller. This repository does not start Jenkins, because a
containerized controller that builds Docker images needs access to the Docker
socket, which gives it control of the host. Run the controller where your team
already runs it, or add a hardened setup in an ADR.
