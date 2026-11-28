# 0001. Each platform uses its own native stack

Status: Accepted

## Context

Graph targets the web, Windows, Linux, macOS, Android, and iOS. Cross-platform
shells (Electron, Tauri, React Native, Flutter, a WebView) share code but give up
native rendering, input, fonts, and platform lifecycle.

## Decision

| Platform | Stack |
| --- | --- |
| Web | SvelteKit, TypeScript, Bun |
| Windows | Rust, GPUI through GPUI Kit |
| Linux | C#, .NET, GTK4 |
| macOS, iOS | Swift, SwiftUI |
| Android | Kotlin, Jetpack Compose |

No cross-platform shell or WebView replaces any of them. Consistency between
platforms comes from the API contract, design tokens, and generated SDKs
(ADR 0003), not from shared UI code.

## Consequences

- Six UI codebases to keep consistent. The contract and tokens carry that cost.
- Each platform builds only on a host that supports it (ADR 0006): Apple targets
  need macOS, and the Windows executable needs Windows.
- A platform's stack changes only through a new ADR.
