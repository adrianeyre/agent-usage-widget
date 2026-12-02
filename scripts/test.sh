#!/usr/bin/env bash
# Builds both targets in Debug and Release and runs every unit test (B2): everything
# CI checks, in one go on your Mac. CI runs the same steps as separate jobs
# (scripts/coverage.sh, then scripts/build.sh for each configuration).
set -euo pipefail
cd "$(dirname "$0")/.."

echo "::group::Unit tests (AgentUsageCore and app logic)"
swift test --package-path AgentUsageCore
echo "::endgroup::"

for config in Debug Release; do
  scripts/build.sh "$config"
done
