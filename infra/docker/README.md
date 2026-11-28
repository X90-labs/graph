# Shared Dockerfiles

Dockerfiles that belong to no single service. Each service keeps its own
Dockerfile next to its code (`services/*/Dockerfile`, `apps/web/Dockerfile`).

## `desktop-builder.Dockerfile`

A Linux build environment for the Rust workspace (`apps/desktop-windows`). It
checks formatting, type checks, lints, and runs unit tests with no display, GPU,
or network service. It **cannot** build or run the Windows executable.

```bash
docker compose run --rm --build desktop-builder     # or: bun run docker:desktop-builder
```

| Property | Value |
| --- | --- |
| Base image | `ubuntu:24.04`, the distribution GPUI Kit documents and verifies |
| Rust version | read from `rust-toolchain.toml` (the only place it is written) |
| Linux packages | the subset of GPUI Kit's Ubuntu list needed to compile: compilers, CMake, clang, fontconfig, Wayland, xkbcommon, XCB, OpenSSL, zstd, Vulkan loader |
| User | `ubuntu` (uid 1000), not root |
| Cache | named volumes `cargo_registry`, `cargo_git`, and `cargo_target`; nothing is re-downloaded when sources change |
| Source | mounted read-only at `/workspace`; no credential, SSH key, or `.env` is copied into the image |
| Build output | `/cargo-target`, a volume separate from any host `target/` directory |
| Profile | `desktop`; never started by `full` |

The build context is the repository root, but `desktop-builder.Dockerfile.dockerignore`
allows only `rust-toolchain.toml`. There is no GUI container: a Linux window would
not validate a Windows application, and Linux already has its own native app.

If your host user id is not 1000, the read-only mount still works, but you cannot
write into the container's volumes as that user; rebuild with a matching user.
