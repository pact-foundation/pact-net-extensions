#!/usr/bin/env bash
# This script enables testing with a local PactNet fork
# Usage: source use-pactnet-fork.sh [path/to/pactnet/artifacts]
# 
# Example:
#   source use-pactnet-fork.sh ../pact-net/artifacts
#   bash scripts/release.sh pack-local grpc

set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
fork_artifacts="${1:-./../pact-net/artifacts}"

if [[ ! -d "$fork_artifacts" ]]; then
    printf "Error: Fork artifacts directory not found: %s\n" "$fork_artifacts" >&2
    return 1
fi

if [[ ! -d "$fork_artifacts/packages" ]]; then
    printf "Error: Fork packages directory not found: %s/packages\n" "$fork_artifacts" >&2
    return 1
fi

printf "Using fork artifacts from: %s\n" "$fork_artifacts"
mkdir -p "$root/artifacts/packages"
rm -rf "$root/artifacts/packages"/*
cp -r "$fork_artifacts/packages"/* "$root/artifacts/packages/"

cp "$root/NuGet.config" "$root/NuGet.config.prod"
cp "$root/NuGet.fork.config" "$root/NuGet.config"

printf "Switched to fork testing mode.\n"
printf "Run: bash scripts/release.sh pack-local grpc\n"
printf "Restore with: cp NuGet.config.prod NuGet.config\n"
