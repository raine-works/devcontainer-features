#!/usr/bin/env bash
# Checks that the node feature's install script rejects invalid options: a
# `nodeVersion` that isn't "lts", "latest", a one or two digit major or an
# exact X.Y.Z, and `pnpm`, `yarn` or `bun` values with characters outside
# [A-Za-z0-9._-] (they end up on an npm command line).
#
# Usage: test/invalid-node-options.sh [path to src/node/install.sh]
#
# The dev container test runner can only assert that a build succeeds, so this
# failure path is tested outside it: CI runs the install script directly, as an
# unprivileged user, with each bad value. The script must fail with the
# option's error before installing or downloading anything. Exits 0 when every
# value is rejected that way, 1 otherwise.
set -euo pipefail

install_script="${1:-src/node/install.sh}"
status=0

# Runs the install script with the given environment and checks it fails with
# the expected error. $1 describes the case, $2 is the expected message, and
# the rest are NAME=value assignments for the script's environment.
expect_rejected() {
    local label="$1" message="$2"
    shift 2
    local output
    if output="$(env "$@" bash "${install_script}" 2>&1)"; then
        echo "FAIL: ${label} was accepted" >&2
        status=1
    elif ! grep -qF "${message}" <<< "${output}"; then
        echo "FAIL: ${label} failed without the '${message}' error:" >&2
        echo "${output}" >&2
        status=1
    else
        echo "PASS: ${label} rejected"
    fi
}

# Shell and path characters and whitespace, for each manager. (An empty value
# isn't tested: it means "unset", which takes the option's default.)
for option in PNPM YARN BUN; do
    for value in "10.0.0; echo injected" "../x" "a b" "\$(id)" "1.0.0 "; do
        expect_rejected "${option}='${value}'" \
            "Invalid package manager version '${value}'" \
            "${option}=${value}"
    done
done

# A partial version, a three digit major, a tag-like prefix, shell and path
# characters, and stray whitespace: none resolves to an exact X.Y.Z.
for value in "22.11" "100" "node-v22.11.0" "22.11.0; echo injected" "../22.11.0" "lts " "LTS"; do
    expect_rejected "NODEVERSION='${value}'" \
        "Invalid nodeVersion '${value}'" \
        "NODEVERSION=${value}"
done

exit "${status}"
