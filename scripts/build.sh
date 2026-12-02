#!/usr/bin/env bash
# Builds both targets in one configuration (B1), and checks a Release build (#18):
#
#   scripts/build.sh Debug|Release
#
# CI builds each configuration in its own job, side by side; scripts/test.sh runs both.
set -euo pipefail
cd "$(dirname "$0")/.."
CONFIG="${1:?usage: build.sh Debug|Release}"
DERIVED="${DERIVED_DATA:-build/DerivedData}"

scripts/generate-project.sh

echo "::group::xcodebuild $CONFIG"
xcodebuild -project AgentUsage.xcodeproj -scheme AgentUsage -configuration "$CONFIG" \
  -derivedDataPath "$DERIVED" build | tail -n 20
echo "::endgroup::"

if [[ "$CONFIG" == "Release" ]]; then
  scripts/check-release-build.sh "$DERIVED/Build/Products/Release/Agent Usage.app"
fi
