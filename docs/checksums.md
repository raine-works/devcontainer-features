# Checksums and verification

Each feature checks the SHA-256 of the release it downloads against the checksum its upstream publishes.

| Feature | Verification |
| :--- | :--- |
| `node` | SHA-256 of the Node.js tarball, against the release’s `SHASUMS256.txt` |
| `bun` | SHA-256 of the Bun archive, against the release’s `SHASUMS256.txt` (since `bun` 1.0.2) |
| `deno` | SHA-256 of the Deno archive, against the `.sha256sum` file published beside it (since `deno` 1.0.2) |

## Node.js

The `node` feature downloads the tarball and the release’s `SHASUMS256.txt` from the same directory on nodejs.org. It then runs:

```bash
grep " ${TARBALL}$" SHASUMS256.txt | sha256sum -c -
```

The script runs with `set -e`, so a mismatch fails the build before anything is extracted. A missing entry for the tarball in the checksum file also fails, because `sha256sum -c` receives no input and reports an error.

The checksum file comes from the same site as the tarball, so this guards against corrupt or truncated downloads and against a tarball that does not match its published checksum. It does not check a signature on `SHASUMS256.txt`.

The package managers (pnpm, yarn and bun through the `node` feature) are installed with `npm install -g`, so they get npm’s own integrity checks. The feature adds none.

## Bun and Deno

The `bun` and `deno` features download the release archive from the project’s GitHub releases themselves, rather than running the upstream installer script. `latest` is first resolved to an exact version, so the archive and its checksum come from the same release.

- **Bun**: `bun-linux-<arch>.zip` and `SHASUMS256.txt` from the `bun-v<version>` release. The archive’s line is picked out of `SHASUMS256.txt` and checked with `sha256sum -c`.
- **Deno**: `deno-<target>.zip` and `deno-<target>.zip.sha256sum` from the `v<version>` release. The hash in the `.sha256sum` file is checked against the archive with `sha256sum -c`.

As with Node.js, a mismatch, a missing entry or a missing checksum file fails the build before anything is extracted. Deno 2.0.0, for one, publishes no `.sha256sum` file, so the `deno` feature can't install it. The checksums come from the same GitHub release as the archives, so this guards against corrupt, truncated or altered downloads, not against a compromised release. Neither feature checks a signature (Bun also publishes `SHASUMS256.txt.asc`; it isn’t checked).

Before `bun` and `deno` 1.0.2, the features ran the upstream installers (`https://bun.sh/install`, `https://deno.land/install.sh`), which don’t check a checksum.
