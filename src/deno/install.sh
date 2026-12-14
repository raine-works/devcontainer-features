#!/usr/bin/env bash
# Installs Deno system-wide into /usr/local from the official GitHub release
# archive, checked against the .sha256sum file published beside it.
#
# The dev container CLI runs this script as root during image build and exposes
# each feature option as an upper-case environment variable (option "version"
# becomes $VERSION).
set -e

RELEASES_URL="https://github.com/denoland/deno/releases"

# Fall back to the newest release when the option is unset or empty.
if [ -z "${VERSION}" ]; then
    VERSION=latest
fi

# The option is user input that ends up in the download URL, so accept only
# "latest" or a bare X.Y.Z release, and fail before installing or downloading
# anything.
if [ "${VERSION}" != "latest" ] && ! [[ "${VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Invalid version '${VERSION}': use 'latest' or an exact release such as '2.1.7'" >&2
    exit 1
fi

# Map the machine architecture to the target triple used in Deno's release
# archives, and stop on anything Deno doesn't publish a Linux build for before
# installing or downloading anything.
case "$(uname -m)" in
    x86_64)  TARGET="x86_64-unknown-linux-gnu" ;;
    aarch64) TARGET="aarch64-unknown-linux-gnu" ;;
    *)
        echo "Unsupported architecture: $(uname -m)" >&2
        exit 1
        ;;
esac

# Debian/Ubuntu only: curl downloads the release and unzip extracts it. Install
# them only if missing so the build stays fast and base images that already
# ship them are left untouched.
prerequisites=()

if ! command -v curl &> /dev/null; then
    prerequisites+=("curl")
fi

if ! command -v unzip &> /dev/null; then
    prerequisites+=("unzip")
fi

if [ ${#prerequisites[@]} -eq 0 ]; then
    echo "No packages to install"
else
    echo "Installing prerequisites: ${prerequisites[*]}"
    apt-get update
    apt-get install -y "${prerequisites[@]}"
fi

# Resolve "latest" to an exact version first, so the archive and the checksum
# file are both taken from the same release. GitHub redirects /releases/latest
# to the newest release's tag (vX.Y.Z).
if [ "${VERSION}" == "latest" ]; then
    LATEST_URL="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "${RELEASES_URL}/latest")"
    VERSION="${LATEST_URL##*/v}"
    if ! [[ "${VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "Could not resolve the latest Deno version (got '${LATEST_URL}')" >&2
        exit 1
    fi
fi

echo "Installing Deno ${VERSION} (${TARGET})"

# Download in a scratch directory that is removed on exit, even on failure.
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT
cd "${TMP_DIR}"

ARCHIVE="deno-${TARGET}.zip"
curl -fsSLO "${RELEASES_URL}/download/v${VERSION}/${ARCHIVE}"
curl -fsSLO "${RELEASES_URL}/download/v${VERSION}/${ARCHIVE}.sha256sum"

# Verify the archive against the published checksum before extracting. The
# .sha256sum file holds one "<hash>  <name>" line; only the hash is used, so
# the check doesn't depend on how the name is written. An empty or malformed
# file gives sha256sum no valid line, which fails too.
awk -v f="${ARCHIVE}" 'NR == 1 { print $1 "  " f }' "${ARCHIVE}.sha256sum" | sha256sum -c -

# The archive holds the deno binary alone. Install it to /usr/local/bin so it
# lands on PATH for every user.
unzip -q "${ARCHIVE}"
install -m 0755 deno /usr/local/bin/deno

echo "Installed: $(/usr/local/bin/deno --version | head -n1)"
