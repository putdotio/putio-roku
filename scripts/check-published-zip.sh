#!/usr/bin/env bash
set -euo pipefail

repo=${GITHUB_REPOSITORY:?}
case "${GITHUB_EVENT_NAME:?}" in
  push) tag="v${VERSION:?}" ;;
  workflow_dispatch) tag=${REQUESTED_TAG:?} ;;
  *) exit 1 ;;
esac
if [[ ! "$tag" =~ ^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
  echo "Invalid stable release tag: $tag" >&2
  exit 1
fi

zip="putio-roku-$tag.zip"
release=$(gh api "repos/$repo/releases/tags/$tag")
jq -e --arg tag "$tag" '.tag_name == $tag and .immutable and (.draft or .prerelease | not)' \
  <<<"$release" >/dev/null
sha=$(gh api "repos/$repo/commits/tags/$tag" --jq .sha)
if [[ "$GITHUB_EVENT_NAME" == push ]]; then
  [[ "$sha" == "$GITHUB_SHA" ]] || exit 1
else
  # Redeploy only releases already in this main revision's history.
  [[ "$(gh api "repos/$repo/compare/$sha...$GITHUB_SHA" --jq .merge_base_commit.sha)" == "$sha" ]] || exit 1
fi
gh release verify "$tag" -R "$repo" --format json |
  jq -e --arg sha "$sha" --arg uri "pkg:github/$repo@$tag" \
    'any(.verificationResult.statement.subject[]; .uri == $uri and .digest.sha1 == $sha)' >/dev/null

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
gh release download "$tag" -R "$repo" --pattern "$zip" --dir "$dir"
gh release verify-asset "$tag" "$dir/$zip" -R "$repo"
bash scripts/verify-release-zip.sh "${tag#v}" "$dir/$zip"
digest=$(shasum -a 256 "$dir/$zip" | cut -d' ' -f1)
if [[ "$tag" == v2.28.8 && "$sha" == b6eb0ceba38643242ee1313d1d6a4f3cfac76a8f ]]; then
  # The last pre-Wax release has an immutable ZIP but no build attestation.
  [[ "$GITHUB_EVENT_NAME" == workflow_dispatch ]] || exit 1
  [[ "$digest" == 55d3fb3737a2b54138c7de499c131acb1facfd94399ad8a4520aa133ec473ccb ]] || exit 1
else
  gh attestation verify "$dir/$zip" -R "$repo" --source-digest "$sha" --source-ref refs/heads/main \
    --signer-workflow "$repo/.github/workflows/release.yml"
fi

# A recovered ZIP may carry the current signer in its backup slot.
keys=components/shared/UpdateCheck
trusts_signer() {
  unzip -p "$dir/$zip" "$keys/update-signing-$1.pem" | cmp -s "$keys/update-signing-active.pem" -
}
if ! trusts_signer active && ! trusts_signer backup; then
  echo "Neither update key in $zip matches the current active signing key" >&2
  exit 1
fi
printf 'version=%s\ndigest=%s\n' "${tag#v}" "$digest" >> "$GITHUB_OUTPUT"
