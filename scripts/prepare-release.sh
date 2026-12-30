#!/usr/bin/env bash
set -euo pipefail

version=${1:?expected release version}
[[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] || {
  echo "Invalid release version: $version" >&2
  exit 1
}
PUTIO_ROKU_RELEASE_VERSION="$version" pnpm artifact
zip="putio-roku-v$version.zip"
rm -rf dist/release
mkdir -p dist/release
cp dist/apps/putio-roku-v2.zip "dist/release/$zip"
bash scripts/verify-release-zip.sh "$version" "dist/release/$zip"
cd dist/release
shasum -a 256 "$zip" > "$zip.sha256"
