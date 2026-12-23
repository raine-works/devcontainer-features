## Notes

- Installs Node.js from the official nodejs.org binary tarball into `/usr/local`, verified against the published SHA-256 checksum, then installs the requested package managers globally with `npm`.
- Requires a Debian/Ubuntu based image on x86_64 or arm64 (`apt-get` fetches `curl`, `xz-utils`, `ca-certificates` and `libatomic1` when missing).
- `nodeVersion` accepts `lts` (default), `latest`, a major such as `22`, or an exact version such as `22.11.0`.
- npm is always installed (it ships with Node.js). Use the `pnpm`, `yarn` and `bun` options for the rest. Each accepts `none` (skip), `latest`, or a version such as `10.4.1`. `pnpm` defaults to `latest`; `yarn` and `bun` default to `none`.
- **Yarn:** `yarn` accepts `latest` (or `berry`) for modern Yarn, `classic` for Yarn 1.x, or a version. Versions 1.x use Yarn Classic; 2 and newer use `@yarnpkg/cli-dist`.
- npm itself is not upgraded; it is the version bundled with the selected Node.js.
- For global installs with `pnpm add -g`, run `pnpm setup` first so pnpm has a global bin directory.
- The official [`ghcr.io/devcontainers/features/node`](https://github.com/devcontainers/features/tree/main/src/node) feature also installs pnpm and yarn. Use this feature for a smaller, checksum-verified install without nvm, with bun available as well.

## Support

If this feature saves you time, you can support its upkeep:

<a href="https://buymeacoffee.com/raineworks"><img src="https://img.shields.io/badge/Buy%20Me%20a%20Coffee-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=black" alt="Buy Me a Coffee" /></a>
