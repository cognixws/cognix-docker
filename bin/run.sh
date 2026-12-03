#!/bin/sh
# Runs the prebuilt binary shipped for this computer.
set -eu

EXT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OS=$(uname -s)
ARCH=$(uname -m)
PLATFORM="${OS}-${ARCH}"
case "$PLATFORM" in
  Linux-arm64) PLATFORM=Linux-aarch64 ;;
esac
PREBUILT="${EXT_DIR}/bin/cognix-docker-${PLATFORM}"

if [ -x "${PREBUILT}" ]; then
  exec "${PREBUILT}" "$@"
fi

printf 'Docker has no executable for %s (%s) in this package.\n' "${OS}" "${ARCH}" >&2
exit 1
