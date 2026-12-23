# Troubleshooting

Feature install scripts run during the image build, so errors appear in the container build log. The build stops on the first error.

## `apt-get: command not found`

The features need a Debian or Ubuntu based image, because they use `apt-get` to fetch missing prerequisites (`curl` and `unzip` for Bun and Deno; `curl`, `xz-utils`, `ca-certificates` and `libatomic1` for Node.js). Use a Debian or Ubuntu base image.

## `Unsupported architecture`

Every feature supports x86_64 and aarch64 (arm64) only. Since `bun` and `deno` 1.0.2 they stop with this error before installing or downloading anything; earlier versions left the check to the upstream installers.

## `libatomic.so.1: cannot open shared object file`

The `node` binary needs `libatomic1`, which bare `debian:latest` and `ubuntu:latest` images don’t include. Since `node` 1.0.1 the feature installs it when it’s missing; on 1.0.0, use `ghcr.io/raine-works/devcontainer-features/node:1` to get the fix, or install `libatomic1` in the image first.

## `Invalid nodeVersion '…'`

The `nodeVersion` value is not `lts`, `latest`, a one or two digit major such as `22`, or a full version such as `22.11.0` (a leading `v` is allowed). Values like `22.11` are not accepted. Since `node` 1.0.2 the feature rejects it before installing anything.

## `Could not resolve Node.js version from '…'`

The `nodeVersion` value could not be turned into an exact `X.Y.Z` version. A nonexistent major (such as `99`) resolves to nothing and fails this way. On `node` 1.0.1 and earlier, a malformed value such as `22.11` also fails here, after the prerequisites are installed.

## `Invalid package manager version '…'`

A `pnpm`, `yarn` or `bun` value contains characters other than letters, digits, `.`, `_` and `-`. Use `none`, `latest`, or a plain version. Since `node` 1.0.2 the feature rejects it before installing anything.

## A checksum failure

`sha256sum -c` prints `FAILED` when the downloaded Node.js tarball, or Bun or Deno archive, does not match the published checksum. Retry the build. If it persists, the download is being altered or truncated, for example by a proxy. `no properly formatted checksum lines found` means the checksum file had no entry for the archive.

## `Invalid version '…'`

The Bun or Deno `version` value is neither `latest` nor a bare `X.Y.Z` release. Since `bun` and `deno` 1.0.1 the features reject it before installing anything. Drop any prefix (`v`, `bun-v`) and give all three parts, such as `1.2.0`.

## Pinned version not found

For Bun, Deno and an exact Node.js version, a version that does not exist makes the download fail (`curl -f` exits with an error). Give a bare version such as `1.2.0`, without a prefix, for Bun and Deno. A Deno release that doesn’t publish a `.sha256sum` file beside its archive fails the same way, since the feature won’t install an archive it can’t verify.

## `Could not resolve the latest Bun version` / `Deno version`

The GitHub `releases/latest` redirect didn’t lead to a release tag. Retry the build, or pin an exact `version`. When GitHub is unreachable or refuses the request, the build stops on curl’s own error instead (`curl: (6) …`, `curl: (22) …`); the same applies.

## `pnpm add -g` fails

Run `pnpm setup` first so pnpm has a global bin directory.

## An upstream release layout changed

The Bun and Deno features download release archives by name from GitHub (`bun-linux-<arch>.zip`, `deno-<target>.zip`). If upstream renames them or changes what’s inside, a build can break without any change here. The scheduled weekly CI run exists to catch this, so check its results in the repository’s Actions tab.
