# Continuous integration

`.github/workflows/verify.yaml` is a manual workflow (`workflow_dispatch`). Pick a
component and only that component's job runs, on the runner its toolchain needs.
Nothing runs on push or pull request yet, and no job needs a GPU.

| Component | Runner | Steps |
| --- | --- | --- |
| web | Ubuntu 24.04 | `bun install --frozen-lockfile`, svelte-check, lint, build, server unit tests |
| api | Ubuntu 24.04 | install, `tsc --noEmit`, Prettier, `bun test`, `bun build` |
| contracts | Ubuntu 24.04 | `bun run check:contracts` |
| engine | Ubuntu 24.04 | `gofmt`, `go vet`, `go test`, `go build` |
| ai | Ubuntu 24.04 | `uv sync --locked`, Ruff check and format check, pytest |
| infra | Ubuntu 24.04 | `docker compose --profile '*' config --quiet` |
| desktop-linux | Ubuntu 24.04 | install GTK4 and Libadwaita headers, `dotnet build` |
| android | Ubuntu 24.04 | Gradle `lintDebug`, `testDebugUnitTest`, `assembleDebug` |
| **desktop-windows** | **Windows** | pinned Rust, build dependency check, `fmt`, `check`, `clippy`, `test`, release build, upload `graph-desktop-windows.exe` |
| desktop-macos | macOS | `swift build` |
| ios | macOS | XcodeGen, then `xcodebuild` for the simulator without code signing |

Rules:

- Windows targets build on Windows, Apple targets on macOS, Linux on Linux. Never
  claim a target built from a different host.
- Compiling is not running. `cargo check`, `dotnet build`, and `swift build` do
  not open a window. Opening the application is a manual check on a real desktop.
- The Rust version comes from `rust-toolchain.toml` and the Bun version is pinned
  to 1.4.0, so CI and local builds match.
- Add path filters and push triggers only when the repository has a remote and a
  team that needs them.

## Jenkins

The repository's `Jenkinsfile` runs the same components on Jenkins agents, chosen by
label, and adds two optional stages: building and pushing the four production images,
and deploying them to Kubernetes after a manual approval. Agent labels, credentials,
and plugins are in [`infra/jenkins/README.md`](../../infra/jenkins/README.md). The
pipeline has not been run on a Jenkins server; only its Groovy grammar was checked.
