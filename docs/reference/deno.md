# Deno

Installs the [Deno](https://deno.com) JavaScript runtime system-wide.

```json
"ghcr.io/raine-works/devcontainer-features/deno:1": { "version": "2.1.7" }
```

## Options

| Option | Type | Default | What it does |
| :--- | :--- | :--- | :--- |
| `version` | string | `latest` | The Deno version to install. `latest` installs the newest release. Otherwise it must be an exact release such as `2.1.7`. An empty value falls back to `latest`. |

Give `version` a bare `X.Y.Z` version number. The script adds the `v` release-tag prefix itself, so `2.1.7` becomes `v2.1.7`. Any other value (`2.1`, `v2.1.7`) fails the build with `Invalid version '…'` before anything is installed.

## What the feature does

1. Checks that `version` is `latest` or a bare `X.Y.Z` release, and stops the build otherwise.
2. Maps the machine architecture (`x86_64` to `x86_64-unknown-linux-gnu`, `aarch64` to `aarch64-unknown-linux-gnu`). Any other architecture stops the build with `Unsupported architecture: <arch>`, before anything is installed or downloaded.
3. Installs `curl` and `unzip` with `apt-get` if either is missing. Nothing is installed when both are already there.
4. Resolves `latest` to the newest release’s exact version (from the GitHub `releases/latest` redirect).
5. Downloads `deno-<target>.zip` and the `deno-<target>.zip.sha256sum` beside it from the `v<version>` release on GitHub (`denoland/deno`), and checks the archive’s SHA-256 with `sha256sum -c`.
6. Installs the `deno` binary to `/usr/local/bin`, on `PATH` for all users.

## Verification

The feature checks the archive against the release’s published `.sha256sum` file before extracting it. A release that doesn’t publish one fails the build. See [Checksums and verification](../checksums.md).

## Requirements

A Debian or Ubuntu based image on x86_64 or aarch64 (arm64).
