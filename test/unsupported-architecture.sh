#!/usr/bin/env bash
# Checks that a feature's install script stops on an unsupported architecture.
#
# Usage: test/unsupported-architecture.sh <path to the feature's install.sh>
#
# The dev container test runner can only assert that a build succeeds, so this
# failure path is tested outside it: the install script is run directly, as an
# unprivileged user, with stand-ins on PATH for uname (reporting each
# unsupported machine) and for curl, apt-get and unzip (which record that they
# were called and fail). The script must fail with "Unsupported architecture:
# <arch>" before installing or downloading anything. Exits 0 when every
# architecture is rejected that way, 1 otherwise.
set -euo pipefail

install_script="$1"
status=0

fake_bin="$(mktemp -d)"
trap 'rm -rf "${fake_bin}"' EXIT

for tool in curl apt-get unzip; do
    printf '#!/bin/sh\necho "called %s" >&2\nexit 1\n' "${tool}" > "${fake_bin}/${tool}"
    chmod +x "${fake_bin}/${tool}"
done

# 32-bit x86 and ARM, and other 64-bit machines: none has a Bun or Deno build.
for arch in i686 armv7l riscv64 ppc64le s390x; do
    printf '#!/bin/sh\necho %s\n' "${arch}" > "${fake_bin}/uname"
    chmod +x "${fake_bin}/uname"

    if output="$(PATH="${fake_bin}:${PATH}" VERSION=latest bash "${install_script}" 2>&1)"; then
        echo "FAIL: '${arch}' was accepted" >&2
        status=1
    elif ! grep -qF "Unsupported architecture: ${arch}" <<< "${output}"; then
        echo "FAIL: '${arch}' failed without the 'Unsupported architecture' error:" >&2
        echo "${output}" >&2
        status=1
    elif grep -q '^called ' <<< "${output}"; then
        echo "FAIL: '${arch}' installed or downloaded something before failing:" >&2
        echo "${output}" >&2
        status=1
    else
        echo "PASS: '${arch}' rejected"
    fi
done

exit "${status}"
