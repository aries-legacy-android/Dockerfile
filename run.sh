#!/bin/bash
# Build or enter the AOSP build container for this branch.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# Defaults assume the repo is cloned as <workspace>/Dockerfile and the AOSP
# tree is checked out as <workspace>/<branch>. Override with environment variables.
BRANCH="${TARGET_BRANCH:-android-2.3.7}"
IMG="${IMG:-aosp-build:${BRANCH}}"
SRC="${SRC:-${WORKSPACE_ROOT}/${BRANCH}}"
CACHE="${CACHE:-${WORKSPACE_ROOT}/ccache}"

if docker info >/dev/null 2>&1; then
    DOCKER=(docker)
else
    DOCKER=(sudo docker)
fi

mkdir -p "$CACHE"

RUN_FLAGS=(-i)
if [[ -t 0 ]]; then
    RUN_FLAGS+=(-t)
fi

if [[ "${1:-}" == "build" ]]; then
    exec "${DOCKER[@]}" build \
        --build-arg "TARGET_BRANCH=${BRANCH}" \
        -t "$IMG" "$SCRIPT_DIR"
fi

if [[ ! -d "$SRC" ]]; then
    echo "Source directory not found: $SRC" >&2
    echo "Set SRC or sync the ${BRANCH} tree first." >&2
    exit 1
fi

exec "${DOCKER[@]}" run --rm "${RUN_FLAGS[@]}" \
    -v "$SRC":/home/builder/${BRANCH} \
    -v "$CACHE":/ccache \
    -e USE_CCACHE=1 -e CCACHE_DIR=/ccache \
    "$IMG" "$@"
