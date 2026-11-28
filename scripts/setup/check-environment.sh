#!/usr/bin/env bash
# Reports whether the toolchain for a component is installed. It changes nothing.
# Components that need another operating system are reported as not applicable
# and do not count as a failure.
set -uo pipefail

failed=0
host="$(uname -s)"
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"

check() {
  if ! command -v "$1" >/dev/null 2>&1; then
    printf 'Missing: %s\n' "$1" >&2
    failed=1
    return
  fi
  printf '\n%s\n' "$(command -v "$1")"
  if ! "$@"; then
    printf 'Check failed: %s\n' "$1" >&2
    failed=1
  fi
}

optional() {
  if command -v "$1" >/dev/null 2>&1; then
    printf '\n%s\n' "$(command -v "$1")"
    "$@" || printf 'Optional check failed: %s\n' "$1" >&2
  else
    printf 'Optional tool unavailable: %s\n' "$1"
  fi
}

# Apple targets build only on macOS with Xcode. Anywhere else this is a blocked
# target, not a broken environment.
require_macos() {
  if [[ "$host" != Darwin ]]; then
    printf '\nNot applicable on %s: %s needs macOS with Xcode (BLOCKED here).\n' "$host" "$1"
    return 1
  fi
}

check_android() {
  local sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
  check java -version
  check "$root/apps/mobile/android/gradlew" --version
  if [[ -d "$sdk/platforms/android-36" ]]; then
    printf '\nAndroid API 36 SDK: %s\n' "$sdk"
  else
    printf 'Missing Android API 36 SDK under %s\n' "$sdk" >&2
    failed=1
  fi
  optional android info
  optional "$sdk/platform-tools/adb" version
  optional "$sdk/emulator/emulator" -accel-check
}

check_macos() {
  require_macos "apps/desktop-macos" || return 0
  check swift --version
  check xcodebuild -version
}

check_ios() {
  require_macos "apps/mobile/ios" || return 0
  check xcodebuild -version
  check xcodegen --version
}

usage() {
  printf 'Usage: %s [all|web|api|engine|ai|android|ios|desktop-linux|desktop-windows|desktop-macos|infra]\n' "$0" >&2
}

case "${1:-all}" in
  web) check bun --version ;;
  api) check bun --version ;;
  engine) check go version ;;
  ai) check python3 --version; check uv --version ;;
  android) check_android ;;
  ios) check_ios ;;
  desktop-linux) check dotnet --list-sdks; check pkg-config --modversion gtk4 libadwaita-1 ;;
  desktop-windows)
    # On Linux this covers editing, formatting, linting and unit tests only.
    # The Windows executable is built on Windows (see docs/development/desktop-windows.md).
    check rustup --version; check rustc --version; check cargo --version ;;
  desktop-macos) check_macos ;;
  infra) check docker compose version; check docker version ;;
  all)
    check git --version
    check curl --version
    check bun --version
    check go version
    check python3 --version
    check uv --version
    check_android
    check dotnet --list-sdks
    check pkg-config --modversion gtk4 libadwaita-1
    check rustup --version
    check rustc --version
    check cargo --version
    check_macos
    check_ios
    check docker compose version
    check docker version
    optional code --version
    ;;
  *) usage; exit 2 ;;
esac

exit "$failed"
