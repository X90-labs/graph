# Generated SDKs

This folder is the home of the client SDKs generated from the public OpenAPI
contract, [`packages/contracts/openapi/graph-platform.v1.yaml`](../contracts/openapi/graph-platform.v1.yaml).

**Status: foundation only.** No SDK is generated or committed yet, and no
generator is installed. Schemas and endpoints are never copied by hand into a
platform: every client reads the contract.

## Planned targets

One subfolder per language is created by the first generation, not before.

| Language | Consumer | Candidate generator | Generated folder |
| --- | --- | --- | --- |
| TypeScript | `apps/web` | `openapi-typescript` | `packages/sdk/typescript` |
| Rust | `apps/desktop-windows` | `progenitor` or OpenAPI Generator `rust` | `packages/sdk/rust` |
| C# | `apps/desktop-linux` | NSwag or OpenAPI Generator `csharp` | `packages/sdk/csharp` |
| Kotlin | `apps/mobile/android` | OpenAPI Generator `kotlin` | `packages/sdk/kotlin` |
| Swift | `apps/desktop-macos`, `apps/mobile/ios` | Swift OpenAPI Generator | `packages/sdk/swift` |
| Go | `services/engine` | `oapi-codegen` | `packages/sdk/go` |
| Python | `services/ai` | `openapi-python-client` | `packages/sdk/python` |

The generators above are candidates, not decisions. The choice is recorded in an
architecture decision record when the first SDK is generated, together with the
command that regenerates it and a check that fails when the output drifts from
the contract.

## Rules

- The contract changes first; SDKs are regenerated from it.
- Generated code is never edited by hand.
- Each SDK keeps its ecosystem's native package management: a Bun workspace for
  TypeScript, a Cargo workspace for Rust, a .NET solution for C#, Gradle for
  Kotlin, Swift Package Manager for Swift, Go modules for Go, and uv for Python.
- Only `services/api` is described by the public contract. The engine and the AI
  service are internal and may later publish their own internal contracts.
