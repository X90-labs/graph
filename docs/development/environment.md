# Development environment

Graph targets Ubuntu 24.04 with a GNOME Wayland session for Linux desktop UI work.
Windows, macOS, and iOS work happens on those operating systems; see the
[Windows desktop guide](desktop-windows.md) and the platform notes below.
Use the native CLI for each component. Check one toolchain at a time from
the root with `bash scripts/setup/check-environment.sh COMPONENT`.

## Toolchains

Install a tool only when it is missing on your machine.

| Component | Tool and setup |
| --- | --- |
| Common | `sudo apt install git curl` |
| Web | Bun 1.4.0 or compatible. Use `curl -fsSL https://bun.sh/install \| bash -s -- bun-v1.4.0`. [Bun installation](https://bun.com/docs/installation) |
| API | The same Bun as the web app. The API runs on the Bun runtime. |
| Engine | Go 1.25 or newer. Install the appropriate Linux distribution from Go and put its `bin` directory on `PATH`. [Go installation](https://go.dev/doc/install) |
| AI | Ubuntu Python 3.12 with `sudo apt install python3.12`, or use `uv python install 3.12` if unavailable. Install uv with `curl -LsSf https://astral.sh/uv/install.sh \| sh`. [uv installation](https://docs.astral.sh/uv/getting-started/installation/) |
| Android (`apps/mobile/android`) | `sudo apt install openjdk-21-jdk openjdk-17-jdk`. Use the [official Android CLI installer](https://developer.android.com/cli) and its SDK commands when Android tooling is missing. |
| Desktop Linux (`apps/desktop-linux`) | `sudo apt install dotnet-sdk-10.0 pkg-config libgtk-4-dev libadwaita-1-dev`. [Install .NET on Ubuntu](https://learn.microsoft.com/dotnet/core/install/linux-ubuntu-install) |
| Desktop Windows | Windows only for the executable. See the [Windows desktop guide](desktop-windows.md). On Linux, Rust through [rustup](https://rustup.rs) is enough to edit, format, lint, and unit-test; or use the Docker builder. |
| Desktop macOS, iOS | macOS 14 or later with Xcode (Swift 6). iOS also needs `brew install xcodegen`. Not buildable on Linux. |
| Containers | Follow Docker's Ubuntu instructions for Engine and the Compose plugin. Verify daemon access with `docker version`. [Docker for Ubuntu](https://docs.docker.com/engine/install/ubuntu/) |
| Editor | VS Code is optional and can be installed via the Ubuntu Debian package. [VS Code for Linux](https://code.visualstudio.com/docs/setup/linux) |

Run `bun install --frozen-lockfile` once at the repository root to install the
web app, the API, and the TypeScript packages. The API runs on Bun with
`bun run dev:api`; type checking is the separate `bun run typecheck`.

Use `go mod download` inside `services/engine` to prefetch modules. The engine
runs directly with `go run ./cmd/engine`. Go's automatic toolchain selection
can use the version declared in `go.mod` when the launcher supports it.
For optional hot reload, install
Air with `go install github.com/air-verse/air@latest` and put Go's binary
directory on `PATH`. Run `air` from `services/engine`.

Run `uv sync --locked` inside `services/ai` to make the component
`.venv`. Use `uv run --locked` for testing and linting. The launcher
`graph-ai` follows Pydantic Settings precedence, with shell environment
overrides taking precedence over `services/ai/.env`. The following
command starts Uvicorn with explicit loopback and reload options.

```bash
uv run --locked uvicorn graph_ai.main:app --host 127.0.0.1 --port 8000 --reload --reload-dir src
```

## Environment ownership

Compose reads the root `.env` for infrastructure interpolation. Its
`environment` blocks specify which variables each container receives.
The root Bun configuration prevents Bun from exporting those root dotenv
variables into unrelated native commands.

Copy a component's `.env.example` to its local `.env` only when you need
overrides. Vite reads `apps/web/.env`, and SvelteKit declares the optional
`PUBLIC_API_BASE_URL` in `src/env.ts` for future browser use. Environment
variables in the browser are public. Go reads process environment values.
Place native API overrides in your shell or explicitly source a trusted
dotenv file using `set -a; source ./.env; set +a`. The documented database,
CORS, and service URLs are reserved for future integration.

## Android

Use OpenJDK 21 for the Gradle launcher and keep a JDK 17 available for the
project's JVM toolchain. Point `ANDROID_HOME` to the installed SDK. Use the
installed Android CLI to inspect the toolchain and manage SDKs if needed.
The project uses Android API 36 with AGP 9.0.1 and Gradle 9.1.0.
Build-tools versions are resolved by the Android Gradle plugin.
To use `sdkmanager` directly, put the installed Android Command-Line Tools
`bin` directory on `PATH`. [Android SDK command-line tools](https://developer.android.com/tools)

```bash
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"
android info
adb devices
emulator -accel-check
```

On a fresh SDK installation, fetch the platform and build tools only if
they are missing.

```bash
sdkmanager --sdk_root="$ANDROID_HOME" "platform-tools" "platforms;android-36" "build-tools;36.0.0"
```

If Gradle cannot locate the SDK through `ANDROID_HOME`, add
`sdk.dir=/actual/path/to/Android/Sdk` to the ignored
`apps/mobile/android/local.properties`. If that file already exists, check the SDK
location before editing it. Use `./gradlew assembleDebug` for a device-free
build, and `./gradlew connectedDebugAndroidTest` when a device or emulator is
running. The `testDebugUnitTest` task is available for future JVM tests. The
starter test is a Compose instrumentation test.

The emulator can reach an API on the host at `http://10.0.2.2:8080`. For a
physical device on the same LAN, set the native `API_HOST` or Compose
`HTTP_BIND` to the host's reachable LAN IP and use that IP in the device URL.
`adb reverse tcp:8080 tcp:8080` is an alternative over USB. MySQL, Redis, and
Chroma stay bound to loopback. Add debug-only cleartext configuration if a
future Android client needs to make HTTP calls.

## Linux desktop, Apple targets, and VS Code

`pkg-config --modversion gtk4 libadwaita-1` reports native headers and
library versions. The starter uses GTK4 and Libadwaita APIs available on
Ubuntu 24.04. Run `dotnet run` under GNOME with the local Wayland or X11
session variables available.

macOS desktop: in `apps/desktop-macos`, `swift build` and `swift run`. iOS: in
`apps/mobile/ios`, `xcodegen generate` creates the Xcode project, which is generated
output and is not committed; build from Xcode or with `xcodebuild`. Neither builds
on Linux. `bash scripts/setup/check-environment.sh desktop-macos` reports them as
not applicable (BLOCKED) on a Linux host instead of failing.

Open the repository folder with `code .`. Use **Tasks: Run Task** to pick
one component. The built-in TypeScript support uses the dependency installed
under `apps/web`. The workspace recommends extensions for the other
toolchains. For API debugging, install Delve via **Go: Install/Update Tools**
or `go install github.com/go-delve/delve/cmd/dlv@latest`. The Python
debugger uses the uv environment. The C# launch uses the binary from the
Desktop build task. For Android, use the Gradle and ADB tasks from VS Code.
Compose previews and on-device debugging facilities depend on the Kotlin
tooling available to the developer.

## Ports and Docker

Use `ss -ltn` to see current listeners. Bind native servers to loopback and
change ports in the component environment if a listener already exists.
Compose host-port overrides belong in the root `.env`; containers keep their
fixed internal ports for service discovery. Validate all profiles with
`docker compose --profile '*' config --quiet`. See the
[root port table](../../README.md#optional-docker-services) and the
[Nginx guide](../../infra/nginx/README.md) for gateway routes.
