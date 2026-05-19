#!/bin/sh
set -e

IMAGE="$1"
REPO_URL="$2"
TARGET_DIR="$3"

if [ -z "$IMAGE" ] || [ -z "$REPO_URL" ] || [ -z "$TARGET_DIR" ]; then
    echo "Usage: ./run.sh <image> <repo-url> <target-directory>"
    exit 1
fi

docker run --rm \
  --entrypoint sh \
  -v "$(pwd)/clone.sh:/clone.sh:ro" \
  -v "$(pwd):/output" \
  "$IMAGE" \
  /clone.sh "$REPO_URL" "/output/$TARGET_DIR"