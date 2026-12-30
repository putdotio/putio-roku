#!/usr/bin/env bash
set -euo pipefail

version=${1:?expected release version}
zip=${2:?expected sideload ZIP}
[[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] || exit 1
expected=$(printf 'major_version=%s\nminor_version=%s\nbuild_version=%05d' \
  "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}" "${BASH_REMATCH[3]}")

unzip -tq "$zip"
[[ "$(unzip -Z1 "$zip" | grep -cx manifest)" == 1 ]]
actual=$(unzip -p "$zip" manifest | grep -E '^(major|minor|build)_version=')
if [[ "$(LC_ALL=C sort <<<"$actual")" != "$(LC_ALL=C sort <<<"$expected")" ]]; then
  echo "Packaged manifest does not match $version: $actual" >&2
  exit 1
fi
