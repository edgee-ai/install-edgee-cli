#!/usr/bin/env bash
set -euo pipefail

temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
export RUNNER_TEMP="$temp/runner temp" GITHUB_PATH="$temp/path"
export RUNNER_OS=Linux RUNNER_ARCH=X64
mkdir "$RUNNER_TEMP"
# Serve local fixtures so failures cannot depend on GitHub availability.
cat > "$temp/curl" <<'STUB'
#!/usr/bin/env bash
set -eu
file=${!#}
case "$file" in
  edgee.x86_64-unknown-linux-musl) printf 'fixture' > "$file" ;;
  edgee.x86_64-unknown-linux-musl.sha256) printf '%s\n' "$CHECKSUM" > "$file" ;;
  *) exit 1 ;;
esac
STUB
chmod +x "$temp/curl"
export PATH="$temp:$PATH"

reject() {
  local error=$1
  shift
  if env "$@" bash install.sh > "$temp/log" 2>&1; then
    echo "Expected failure: $error" >&2
    exit 1
  fi
  grep -Fq "$error" "$temp/log" || { cat "$temp/log" >&2; exit 1; }
  echo "Rejected as expected: $error"
  test ! -s "$GITHUB_PATH"
}

reject "Unsupported Edgee runner" RUNNER_ARCH=ARM
reject "Expected latest" EDGEE_VERSION='../main'
reject "build input" EDGEE_BUILD=maybe
reject "without a pinned version" EDGEE_BUILD=true EDGEE_VERSION=0.23.1
reject "Invalid checksum" CHECKSUM=malformed
reject "Checksum mismatch" CHECKSUM="$(printf '%064d' 0)"
