#!/bin/bash
set -e

# Olean cache version validation.
# If the lean-toolchain version changed since oleans were cached,
# run `lake exe cache get` to download matching oleans.

CACHE_SENTINEL="/home/lean/.cache-version"
REPO_TOOLCHAIN="/repo/lean-toolchain"

if [ -f "$REPO_TOOLCHAIN" ]; then
    TOOLCHAIN_VERSION=$(cat "$REPO_TOOLCHAIN" | tr -d '[:space:]')
    echo "Project toolchain: $TOOLCHAIN_VERSION"

    # Check if cached oleans match the current toolchain
    if [ -f "$CACHE_SENTINEL" ]; then
        CACHED_VERSION=$(cat "$CACHE_SENTINEL" | tr -d '[:space:]')
        if [ "$TOOLCHAIN_VERSION" = "$CACHED_VERSION" ]; then
            echo "Olean cache matches toolchain. Skipping cache refresh."
        else
            echo "Toolchain changed ($CACHED_VERSION -> $TOOLCHAIN_VERSION). Refreshing olean cache..."
            cd /repo && lake exe cache get || echo "Warning: cache get failed, oleans may rebuild from source"
            echo "$TOOLCHAIN_VERSION" > "$CACHE_SENTINEL"
        fi
    else
        echo "No cache sentinel found. Running initial olean cache download..."
        cd /repo && lake exe cache get || echo "Warning: cache get failed, oleans may rebuild from source"
        echo "$TOOLCHAIN_VERSION" > "$CACHE_SENTINEL"
    fi
else
    echo "No lean-toolchain file found in /repo. Skipping cache validation."
fi

# Execute the CMD (lean --server or whatever was passed)
exec "$@"
