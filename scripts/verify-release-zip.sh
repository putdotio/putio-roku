#!/usr/bin/env bash
set -euo pipefail

version=${1:?expected release version}
zip=${2:?expected sideload ZIP}
if [[ ! "$version" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
  echo "Invalid release version: $version" >&2
  exit 1
fi
expected=$(printf 'major_version=%s\nminor_version=%s\nbuild_version=%05d' \
  "$((10#${BASH_REMATCH[1]}))" "$((10#${BASH_REMATCH[2]}))" "$((10#${BASH_REMATCH[3]}))")

unzip -tq "$zip"
if [[ "$(unzip -Z1 "$zip" | grep -cx manifest)" != 1 ]]; then
  echo "Expected exactly one root manifest in $zip" >&2
  exit 1
fi
actual=$(unzip -p "$zip" manifest | sed -nE '/^(major|minor|build)_version=/p')
if [[ "$(LC_ALL=C sort <<<"$actual")" != "$(LC_ALL=C sort <<<"$expected")" ]]; then
  echo "Packaged manifest does not match $version: $actual" >&2
  exit 1
fi
