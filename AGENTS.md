# Graph repository conventions

## Stack per platform and service

- Web: SvelteKit, TypeScript, Bun. Windows: Rust with GPUI through GPUI Kit.
  Linux: C# with .NET and GTK4. macOS and iOS: Swift with SwiftUI. Android:
  Kotlin with Jetpack Compose.
- API: NestJS on the Bun runtime with the Fastify adapter. Engine: Go with Gin.
  AI: Python with FastAPI and uv.
- Do not use Electron, Tauri, React Native, Flutter, or a WebView in place of a
  platform's native stack. Changing a platform's or a service's stack needs a new
  ADR in `docs/adr/`.

## Boundaries

- Only `services/api` is public. `services/engine` and `services/ai` are
  internal: they never call `services/api` and never call each other.
- Each service owns one MySQL database and one account: `graph_platform`,
  `graph_engine`, `graph_ai`. Never read or write another service's tables.
- `packages/contracts` (OpenAPI) is the single source of truth for the public
  API. Change the contract first. Never copy schemas or endpoints by hand into a
  platform, and never edit generated SDK code.
- Clients use the public API address only, never an internal service address.

## Tooling

- Keep every component independently runnable. Starting one component must not
  start another.
- Use each ecosystem's native package manager: Bun workspaces for `apps/web`,
  `services/api`, and the TypeScript packages; one Cargo workspace for Rust; Go
  modules for the engine; uv for the AI service; the Gradle Wrapper for Android;
  the .NET CLI for Linux; Swift Package Manager and XcodeGen for Apple. Bun never
  manages Rust, Go, Python, Kotlin, Swift, or .NET dependencies.
- Preserve every lockfile (`bun.lock`, `Cargo.lock`, `uv.lock`, `go.sum`) and the
  Gradle Wrapper. Put local configuration in ignored environment files and keep
  example values safe to share.
- Configuration is environment variables. Containers run as a numeric non-root
  user and handle `SIGTERM`. Keep that true so the services stay Kubernetes-ready.
- `package.json` scripts are the single list of commands. The `Makefile` only
  calls them.

## Scope

- Keep this phase limited to starter screens, technical health routes, the API
  contract, design tokens, local tooling, and Docker Compose infrastructure. Add
  product code only when its scope is explicitly requested.
- Redis, Chroma, and Neo4j are opt-in Compose profiles. Do not use them from
  a service without an ADR.

## Contributions

- The project is Apache-2.0 and open to outside pull requests. Follow `CONTRIBUTING.md`,
  and keep decisions that change a stack, a boundary, a datastore, or the API contract in
  an ADR. Only maintainers merge to `main`; see `GOVERNANCE.md`.

## Verification

- Verify with the affected component's commands in the root README.
- Report a platform as built only if it was built on a supported host. Use
  PASSED, FAILED, BLOCKED, or NOT EXECUTED with a reason. A Linux build does not
  prove the Windows build, and nothing builds Apple targets except macOS.
