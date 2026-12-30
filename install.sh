#!/usr/bin/env bash
set -euo pipefail

fail() {
  printf '::error::%s\n' "$1" >&2
  exit 1
}

repo=https://github.com/edgee-ai/edgee
version=${EDGEE_VERSION:-latest}
build=${EDGEE_BUILD:-false}
temp=$RUNNER_TEMP
binary=edgee

case "$RUNNER_OS/$RUNNER_ARCH" in
  Linux/X64)     target=x86_64-unknown-linux-musl ;;
  Linux/ARM64)   target=aarch64-unknown-linux-musl ;;
  macOS/X64)     target=x86_64-apple-darwin ;;
  macOS/ARM64)   target=aarch64-apple-darwin ;;
  Windows/X64)
    target=x86_64-pc-windows-msvc.exe
    binary=edgee.exe
    temp=$(cygpath -u "$temp")
    ;;
  *) fail "Unsupported Edgee runner: $RUNNER_OS/$RUNNER_ARCH" ;;
esac

root=$(mktemp -d "$temp/edgee.XXXXXXXX")
cd "$root"
case "$build" in
  true)
    [[ "$version" == latest ]] || fail "Use build: true without a pinned version."
    cargo install --locked --root "$root" --git "$repo.git" --branch main --bin edgee edgee-cli
    ;;
  false)
    if [[ "$version" == latest ]]; then
      base="$repo/releases/latest/download"
    elif [[ "$version" =~ ^v?[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
      base="$repo/releases/download/v${version#v}"
    else
      fail "Expected latest or a release version such as v0.23.1."
    fi

    asset="edgee.$target"
    download() {
      curl --proto '=https' --fail --silent --show-error --location --retry 3 "$base/$1" --output "$1"
    }
    download "$asset"
    download "$asset.sha256"
    expected=$(tr -d '\r\n' < "$asset.sha256")
    [[ "$expected" =~ ^[0-9a-f]{64}$ ]] || fail "Invalid checksum for $asset."
    if command -v sha256sum >/dev/null; then
      actual=$(sha256sum "$asset")
    else
      actual=$(shasum -a 256 "$asset")
    fi
    [[ "${actual%% *}" == "$expected" ]] || fail "Checksum mismatch for $asset."
    mkdir bin
    mv "$asset" "bin/$binary"
    chmod +x "bin/$binary"
    ;;
  *) fail "The build input must be true or false." ;;
esac

bin_dir="$root/bin"
if [[ "$RUNNER_OS" == Windows ]]; then
  bin_dir=$(cygpath -w "$bin_dir")
fi
printf '%s\n' "$bin_dir" >> "$GITHUB_PATH"
