# 0005. Windows uses Rust and GPUI Kit; Linux stays on GTK4

Status: Accepted

## Context

GPUI is cross-platform, so one Rust app could serve both Windows and Linux. The
repository already had a working GTK4 application for Linux.

## Decision

- `apps/desktop-windows`: Rust with GPUI through the `gpui-kit` crate, pinned to
  release 0.11.0. GPUI Kit bundles GPUI (as the `gpui-pre` family), the component
  library, and assets, so `gpui` is never added separately. Rust is pinned in
  `rust-toolchain.toml`. A Cargo workspace holds it, and `Cargo.lock` is committed.
- `apps/desktop-linux`: stays C# on .NET with GTK4 and Libadwaita. It is not
  replaced by Avalonia or GPUI.
- The Windows executable is built on a Windows CI runner. A Linux Docker builder
  checks formatting, types, lints, and unit tests only.

## Consequences

- Two desktop UIs in two languages for two operating systems.
- A Linux build proves the platform-neutral Rust code compiles; it does not prove
  the Windows build.
- Opening the window needs a real Windows desktop and cannot run in headless CI.
- Moving Linux to GPUI later would be a new ADR and would remove the GTK app.
