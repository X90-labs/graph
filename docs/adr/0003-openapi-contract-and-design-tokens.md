# 0003. OpenAPI and design tokens are the shared layer

Status: Accepted

## Context

Six client languages and three backends would drift if each re-declared the API
or its visual constants.

## Decision

- `packages/contracts/openapi/graph-platform.v1.yaml` (OpenAPI 3.1) is the single
  source of truth for the public API. Only `services/api` is described there.
- `packages/sdk` is the home of generated clients for TypeScript, Rust, C#,
  Kotlin, Swift, Go, and Python. Generators are candidates, not yet chosen.
- `packages/design-system/tokens.json` holds color, typography, spacing, radius,
  theme mode, and locales in the W3C design-token format. Platforms map tokens to
  native styling. UI components are not shared across languages.

## Consequences

- Change the contract first, then regenerate. Generated code is never edited.
- `bun run check:contracts` checks structure and `$ref`s only. It is not a full
  OpenAPI validator; add one in CI with the first SDK.
- The starter implements `getHealth`. The `Error` schema, `X-Request-Id`, and
  `X-Correlation-Id` are defined, but no middleware applies them yet.
