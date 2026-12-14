# Bun

Installs the [Bun](https://bun.sh) JavaScript runtime system-wide.

```json
"ghcr.io/raine-works/devcontainer-features/bun:1": { "version": "1.2.0" }
```

## Options

| Option | Type | Default | What it does |
| :--- | :--- | :--- | :--- |
| `version` | string | `latest` | The Bun version to install. `latest` installs the newest release. Otherwise it must be an exact release such as `1.2.0`. An empty value falls back to `latest`. |

Give `version` a bare `X.Y.Z` version number. The script adds the `bun-v` release-tag prefix itself, so `1.2.0` becomes the `bun-v1.2.0` release. Any other value (`1.2`, `v1.2.0`, `bun-v1.2.0`) fails the build with `Invalid version '…'` before anything is installed.

## What the feature does

1. Checks that `version` is `latest` or a bare `X.Y.Z` release, and stops the build otherwise.
2. Maps the machine architecture (`x86_64` to `x64`, `aarch64` to `aarch64`). Any other architecture stops the build with `Unsupported architecture: <arch>`, before anything is installed or downloaded. On an x86_64 CPU without AVX2 it uses Bun’s `x64-baseline` build, as Bun’s own installer does.
3. Installs `curl` and `unzip` with `apt-get` if either is missing. Nothing is installed when both are already there.
4. Resolves `latest` to the newest release’s exact version (from the GitHub `releases/latest` redirect).
5. Downloads `bun-linux-<arch>.zip` and `SHASUMS256.txt` from the `bun-v<version>` release on GitHub (`oven-sh/bun`), and checks the archive’s SHA-256 with `sha256sum -c`.
6. Installs the `bun` binary to `/usr/local/bin`, on `PATH` for all users, with a `bunx` symlink beside it.

## Verification

The feature checks the archive against the release’s published `SHASUMS256.txt` before extracting it. See [Checksums and verification](../checksums.md).

## Requirements

A Debian or Ubuntu based image on x86_64 or aarch64 (arm64).
