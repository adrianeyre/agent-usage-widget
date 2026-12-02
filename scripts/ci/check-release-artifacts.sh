#!/usr/bin/env bash
# Checks that the release zip built for <version> is in dist/ and matches its
# checksum, before semantic-release attaches them (release.yml's `publish` job).
# release.yml's `build` job builds, signs and checks them with
# scripts/build-release.sh, side by side with CI.
#
#   scripts/ci/check-release-artifacts.sh <version>
set -euo pipefail
cd "$(dirname "$0")/../.."
VERSION="${1:?usage: check-release-artifacts.sh <version>}"
ZIP="AgentUsage-$VERSION.zip"

fail() { echo "check-release-artifacts: $*" >&2; exit 1; }

[[ -f "dist/$ZIP" ]] || fail "dist/$ZIP is missing: the build job built a different version"
[[ -f "dist/$ZIP.sha256" ]] || fail "dist/$ZIP.sha256 is missing"
(cd dist && shasum -a 256 -c "$ZIP.sha256") || fail "dist/$ZIP doesn't match its checksum"
echo "check-release-artifacts: OK (dist/$ZIP)"
