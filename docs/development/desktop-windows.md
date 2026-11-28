# Windows desktop (Rust and GPUI Kit)

`apps/desktop-windows` is a native Windows application. It opens one window
titled "Graph Research Labs" with GPUI's GPU rendering. It needs no Docker,
database, network, or backend to start. The Linux desktop is a separate
application (`apps/desktop-linux`, GTK4); see
[ADR 0005](../adr/0005-desktop-windows-rust-gpui-linux-gtk.md).

## Dependency choice

| Item | Value | Why |
| --- | --- | --- |
| Crate | `gpui-kit` 0.11.0 | One dependency provides GPUI, GPUI Base, the component library, and default assets. |
| GPUI source | `gpui-pre` 0.3.14 (pulled in by `gpui-kit`) | A crates.io snapshot of Zed's GPUI. Adding `gpui` separately would create two copies and incompatible types. |
| Rust | 1.100.1, pinned in `rust-toolchain.toml` | GPUI Kit documents 1.92 as the minimum. Stable only, with `rustfmt` and `clippy`. |
| Edition | 2024 | Required by the GPUI Kit crates. |
| Features | defaults (`component`, `assets`, `x11`) | No WebView, speech, or tree-sitter. |
| Lockfile | `Cargo.lock`, committed | Reproducible: 819 packages, one version of each GPUI crate. |

GPUI Kit's own README still shows `gpui-kit = "0.7"`. Its code and the 0.11 docs
are authoritative, and the starter was written against them.

## Setup on Windows

1. Install Visual Studio 2022 Build Tools with **Desktop development with C++**,
   which includes MSVC and a Windows SDK.
2. Install CMake and make sure `cmake --version` works in the terminal you build from.
3. Install Rust with rustup, using the **MSVC** toolchain (not GNU).
4. From the repository root, run `rustup toolchain install` to get the pinned
   version, then check everything:

```powershell
powershell -File scripts\setup\check-environment.ps1 -Component desktop-windows
```

## Run and build

```powershell
cargo run -p graph-desktop-windows                         # debug build and window
cargo build --release -p graph-desktop-windows --target x86_64-pc-windows-msvc --locked
# output: target\x86_64-pc-windows-msvc\release\graph-desktop-windows.exe
```

`bun run dev:desktop-windows`, `build:desktop-windows`, `release:desktop-windows`,
and `make windows` call the same commands. The release build uses the Windows GUI
subsystem, so no console window opens. Debug builds keep the console for logs;
set `RUST_LOG` to change the log level. `API_BASE_URL` (default
`http://127.0.0.1:8080`) is read at startup and only logged.

ARM64 is not configured. Build it only after confirming the GPUI release supports it.

## What each check proves

| Check | Where | Proves | Does not prove |
| --- | --- | --- | --- |
| `cargo fmt --check`, `clippy`, `cargo test` | Any host with Rust, or the Docker builder | The Rust code is formatted, lint-clean, and its unit tests pass. | That it links or runs on Windows |
| `cargo check` | Any host | The code type-checks against GPUI on **that host's** platform backend | That the Windows backend, shaders, or linker work |
| `cargo build --release --target x86_64-pc-windows-msvc` | Windows only | A Windows executable exists | That a window opens |
| Running the executable on a desktop with a GPU | A real Windows desktop | The native window opens and renders | Behavior on other GPUs or Windows versions |

Linux and the Docker builder cannot cross-compile this application to Windows:
GPUI's Windows build needs the Windows SDK. The `windows-latest` job in
`.github/workflows/verify.yaml` is the build authority, and it uploads
`graph-desktop-windows.exe` as an artifact. CI has no GPU, so no job opens the window.

## The Linux Docker builder

`docker compose run --rm --build desktop-builder` (also `bun run docker:desktop-builder`)
runs `cargo fmt --check`, `check`, `clippy -D warnings`, and `test` inside an
Ubuntu 24.04 container. It uses named volumes `cargo_registry`, `cargo_git`, and
`cargo_target` and mounts the source read-only, so it never touches your host
`target/` directory. It starts no display, GPU, backend, or database. The image is
documented in [`infra/docker/README.md`](../../infra/docker/README.md).

## Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| `error: linker 'link.exe' not found` | The C++ build tools are missing. Install Visual Studio Build Tools with the C++ workload, then open a new terminal. |
| `cannot open input file 'kernel32.lib'` or another `.lib` | No Windows SDK. Install the Windows 10 or 11 SDK from the Visual Studio installer. |
| `failed to run custom build command` mentioning CMake | CMake is not on `PATH` in the terminal running Cargo. Install it and reopen the terminal. |
| `the toolchain ... is not installed` or the wrong `rustc` version | rustup does not install the pinned toolchain automatically. Run `rustup toolchain install` in the repository. |
| Host is `x86_64-pc-windows-gnu` | Wrong toolchain. Install the MSVC one: `rustup default stable-x86_64-pc-windows-msvc`. |
| `package ... requires rustc 1.92` | Rust is older than the pin. Run `rustup toolchain install`. |
| Two versions of `gpui` in `cargo tree -d` | Someone added `gpui` beside `gpui-kit`. Remove it and use only `gpui-kit`. |
| `error: the lock file needs to be updated` with `--locked` | A dependency changed without updating `Cargo.lock`. Run `cargo update -p <crate>` or `cargo generate-lockfile`, then commit the lockfile. |
| The window opens but shows no text | Fonts are not found. Check that system fonts exist; GPUI Kit enables native font rendering on Windows. |
| Black or empty window, or a GPU initialization error | An unsupported or outdated GPU driver, or running in a virtual machine without GPU support. Update the driver or try on hardware. |
| Compilation is very slow | The first build compiles about 800 crates. Later builds are incremental. Keep `target\` on a local SSD and exclude it from antivirus scanning. |
| Linux Docker builder: `permission denied` | Your user needs access to Docker (`docker` group), and the host user id should be 1000 to match the container user. |
| Linux Docker builder: port conflict | The builder publishes no ports. A conflict comes from another service you started. |
