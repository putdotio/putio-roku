#!/usr/bin/env bash
set -euo pipefail

gh() {
  case "$1 $2" in
    "api repos/$GITHUB_REPOSITORY/releases/tags/$REQUESTED_TAG")
      printf '{"tag_name":"%s","immutable":true,"draft":false,"prerelease":false}\n' "$REQUESTED_TAG" ;;
    "api repos/$GITHUB_REPOSITORY/commits/tags/$REQUESTED_TAG"|"api repos/$GITHUB_REPOSITORY/compare/$FIXTURE_SHA...$GITHUB_SHA")
      echo "$FIXTURE_SHA" ;;
    "release verify")
      printf '{"verificationResult":{"statement":{"subject":[{"uri":"pkg:github/%s@%s","digest":{"sha1":"%s"}}]}}}\n' \
        "$GITHUB_REPOSITORY" "$REQUESTED_TAG" "$FIXTURE_SHA" ;;
    "release download") cp "$FIXTURE_ZIP" "${!#}/" ;;
    "release verify-asset") return 0 ;;
    "attestation verify")
      [[ " $* " == *" --source-digest $FIXTURE_SHA "* ]] || return 1
      [[ " $* " == *" --signer-workflow $GITHUB_REPOSITORY/.github/workflows/release.yml "* ]] || return 1
      [[ " $* " == *" --source-ref $FIXTURE_REF "* ]] || return 1 ;;
    *) echo "Unexpected gh invocation: $*" >&2; return 1 ;;
  esac
}

source scripts/check-published-zip.sh
