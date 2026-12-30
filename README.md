# Install Edgee CLI

Install the [Edgee CLI](https://github.com/edgee-ai/edgee) in a GitHub Actions job.
The action puts `edgee` on `PATH` for subsequent steps. Installation requires no
Edgee account, API key or administrator privileges.

## Quickstart

```yaml
name: Check Edgee
on: [push, pull_request]

permissions:
  contents: read

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: edgee-ai/install-edgee-cli@main
      - run: edgee --version
      - run: edgee launch --help
      - run: edgee reflex --help
```

By default, the action downloads the latest [official release](https://github.com/edgee-ai/edgee/releases)
and verifies its SHA-256 checksum before adding the binary to the job’s path.
It leaves your shell aliases and project files alone.

## Pin a CLI version

```yaml
- uses: edgee-ai/install-edgee-cli@main
  with:
    version: "0.23.1"
```

`version` selects the CLI release. Both `0.23.1` and `v0.23.1` work.
The reference after `@` selects the installer itself. For reproducible builds,
replace `main` with a reviewed action commit SHA and pin the CLI version.

## Build from source

```yaml
- uses: edgee-ai/install-edgee-cli@main
  with:
    build: true
```

This installs stable Rust and builds the `edgee` binary from the current
`main` branch of `edgee-ai/edgee` using the repository’s Cargo lockfile.
Leave `version` at its default (`latest`) when building from source.

## Runners

| Runner | Release architectures |
| --- | --- |
| Linux | x64 and ARM64 (musl) |
| macOS | Intel and Apple silicon |
| Windows | x64 |

GitHub-hosted runners include Bash, curl and a SHA-256 tool. Self-hosted runners
need the same tools, including Git Bash on Windows. The `edgee reflex` commands
are available on macOS and Linux. Installing the CLI does not download model weights.

## Migrating from the legacy CLI

The `v1.0.0` tag of this action targets the retired Edgee proxy CLI. Update the
action reference to use the current CLI. Workflows using `edgee components build`
depend on the old component toolchain and need a separate migration.
