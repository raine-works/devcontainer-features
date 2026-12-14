#!/usr/bin/env bash
# Installs Bun system-wide into /usr/local from the official GitHub release
# archive, checked against the release's published SHASUMS256.txt.
#
# The dev container CLI runs this script as root during image build and exposes
# each feature option as an upper-case environment variable (option "version"
# becomes $VERSION).
set -e

RELEASES_URL="https://github.com/oven-sh/bun/releases"

# Fall back to the newest release when the option is unset or empty.
if [ -z "${VERSION}" ]; then
    VERSION=latest
fi

# The option is user input that ends up in the download URL, so accept only
# "latest" or a bare X.Y.Z release, and fail before installing or downloading
# anything.
if [ "${VERSION}" != "latest" ] && ! [[ "${VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "Invalid version '${VERSION}': use 'latest' or an exact release such as '1.2.0'" >&2
    exit 1
fi

# Map the machine architecture to the name used in Bun's release archives, and
# stop on anything Bun doesn't publish a Linux build for before installing or
# downloading anything.
case "$(uname -m)" in
    x86_64)  ARCH="x64" ;;
    aarch64) ARCH="aarch64" ;;
    *)
        echo "Unsupported architecture: $(uname -m)" >&2
        exit 1
        ;;
esac

# Bun's default x64 build needs AVX2; on CPUs without it use the "baseline"
# build, as Bun's own installer does.
if [ "${ARCH}" = "x64" ] && ! grep -q avx2 /proc/cpuinfo 2> /dev/null; then
    ARCH="x64-baseline"
fi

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
# to the newest release's tag (bun-vX.Y.Z).
if [ "${VERSION}" == "latest" ]; then
    LATEST_URL="$(curl -fsSLI -o /dev/null -w '%{url_effective}' "${RELEASES_URL}/latest")"
    VERSION="${LATEST_URL##*/bun-v}"
    if ! [[ "${VERSION}" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "Could not resolve the latest Bun version (got '${LATEST_URL}')" >&2
        exit 1
    fi
fi

echo "Installing Bun ${VERSION} (linux-${ARCH})"

# Download in a scratch directory that is removed on exit, even on failure.
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT
cd "${TMP_DIR}"

ARCHIVE="bun-linux-${ARCH}.zip"
curl -fsSLO "${RELEASES_URL}/download/bun-v${VERSION}/${ARCHIVE}"
curl -fsSLO "${RELEASES_URL}/download/bun-v${VERSION}/SHASUMS256.txt"

# Verify the archive against the published checksum before extracting. A
# missing entry gives sha256sum no input, which fails too.
awk -v f="${ARCHIVE}" '$2 == f || $2 == "*" f { print $1 "  " f }' SHASUMS256.txt | sha256sum -c -

# The archive holds bun-linux-<arch>/bun. Install it to /usr/local/bin so it
# lands on PATH for every user, with bunx beside it as Bun's installer does.
unzip -q "${ARCHIVE}"
install -m 0755 "bun-linux-${ARCH}/bun" /usr/local/bin/bun
ln -sf bun /usr/local/bin/bunx

echo "Installed: bun $(/usr/local/bin/bun --version)"
