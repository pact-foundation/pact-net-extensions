#!/usr/bin/env bash
set -euo pipefail

# Optional script for plugin authors to test against an unreleased PactNet fork
# Usage: PACTNET_SOURCE_DIR=/path/to/pact-net bash scripts/use-pactnet-fork.sh
# 
# This builds PactNet from source and publishes it to the local package cache,
# allowing the wrapper to be tested against unreleased PactNet changes.

if [[ -z "${PACTNET_SOURCE_DIR:-}" ]]; then
    printf 'Error: PACTNET_SOURCE_DIR environment variable must be set\n' >&2
    printf 'Usage: PACTNET_SOURCE_DIR=/path/to/pact-net bash %s\n' "$0" >&2
    exit 1
fi

root=$(cd "$(dirname "$0")/.." && pwd)
source_dir=$(cd "$PACTNET_SOURCE_DIR" && pwd -P)

if [[ ! -d "$source_dir/.git" ]]; then
    printf 'Error: PACTNET_SOURCE_DIR does not contain a git repository\n' >&2
    exit 1
fi

printf 'Building PactNet from: %s\n' "$source_dir"

mkdir -p "$root/artifacts/packages"
bash "$source_dir/build/download-native-libs.sh"

# Determine version from PactNet's project
version=$(dotnet msbuild "$source_dir/src/PactNet/PactNet.csproj" -getProperty:Version)
printf 'Building PactNet version: %s\n' "$version"

# Build and pack PactNet packages locally
for package in PactNet.Abstractions PactNet PactNet.Output.Xunit; do
    dotnet pack "$source_dir/src/$package/$package.csproj" \
        --configuration Release --output "$root/artifacts/packages" \
        -p:ImportDirectoryBuildProps=false -p:ImportDirectoryBuildTargets=false
done

printf 'Successfully built PactNet packages in artifacts/packages\n'
printf 'The wrapper will now use the locally built packages instead of NuGet.org\n'
