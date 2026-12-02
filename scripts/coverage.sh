#!/usr/bin/env bash
# Runs the AgentUsageCore unit tests with code coverage and writes it as LCOV to
# build/coverage/lcov.info, for Codecov (CI's `Unit tests` job uploads it).
# Only the package's own sources count: the tests and .build are left out.
set -euo pipefail
cd "$(dirname "$0")/.."
PACKAGE=AgentUsageCore
OUT=build/coverage

swift test --package-path "$PACKAGE" --enable-code-coverage

BIN="$(swift build --package-path "$PACKAGE" --show-bin-path)"
PROFDATA="$BIN/codecov/default.profdata"
objects=()
for bundle in "$BIN"/*.xctest; do
  name="$(basename "$bundle" .xctest)"
  objects+=(-object "$bundle/Contents/MacOS/$name")
done

mkdir -p "$OUT"
xcrun llvm-cov export -format=lcov -instr-profile "$PROFDATA" \
  -ignore-filename-regex '(/Tests/|/\.build/)' \
  "${objects[@]}" > "$OUT/lcov.info"
xcrun llvm-cov report -instr-profile "$PROFDATA" \
  -ignore-filename-regex '(/Tests/|/\.build/)' \
  "${objects[@]}" | tail -n 1
echo "coverage: wrote $OUT/lcov.info"
