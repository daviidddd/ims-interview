#!/bin/sh
set -e

REPO_URL="$1"
TARGET_DIR="$2"

if [ -z "$REPO_URL" ] || [ -z "$TARGET_DIR" ]; then
    echo "Usage: $0 <repo-url> <target-directory>"
    exit 1
fi

mkdir -p "$TARGET_DIR"
git clone --depth 1 "$REPO_URL" "$TARGET_DIR"

echo "Shallow clone completed into: $TARGET_DIR"