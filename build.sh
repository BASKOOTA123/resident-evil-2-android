#!/bin/sh
# One-command clean-room Android APK build for Resident Evil 2 (Lazy JIT, zero game files).
#   ./build.sh --lazy      (runs inside Docker using docker/Dockerfile)
set -e
ROOT=$(cd "$(dirname "$0")" && pwd)
cd "$ROOT"

IMAGE=${RE2_DOCKER_IMAGE:-re2recomp-build:1}
if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
  echo "== building Docker image $IMAGE"
  docker build -t "$IMAGE" -f docker/Dockerfile docker
fi

docker run --rm -v "$ROOT:/w" -w /w \
  -e FORCE="${FORCE:-}" \
  -e RE2_KEYSTORE="${RE2_KEYSTORE:-}" \
  -e RE2_KEYSTORE_PASSWORD="${RE2_KEYSTORE_PASSWORD:-}" \
  -e RE2_KEY_ALIAS="${RE2_KEY_ALIAS:-}" \
  -e RE2_KEY_PASSWORD="${RE2_KEY_PASSWORD:-}" \
  "$IMAGE" sh tools/build.sh --lazy
