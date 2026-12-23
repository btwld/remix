#!/usr/bin/env bash
# Runs the Fortal review matrix over every Widgetbook route, including the
# planted defects that prove each check fires, then writes matrix.md and
# issues.md. Takes about 6 minutes.
# Usage: apps/demo/tool/review.sh <out dir> [--against <earlier out dir>]
# FORTAL_REVIEW_ONLY=<substring> limits the run to matching routes.
set -euo pipefail

out="$(mkdir -p "$1" && cd "$1" && pwd -P)"
report=("$out")
if [[ "${2:-}" == --against ]]; then
  against="$(cd "$3" && pwd -P)"
  # This run would overwrite the baseline's findings and then compare the new
  # file with itself.
  if [[ "$against" == "$out" ]]; then
    echo "review.sh: $1 is the baseline; write this run somewhere else" >&2
    exit 64
  fi
  report+=(--against "$against")
fi
cd "$(dirname "$0")/.."

rm -f "$out"/observations-*.jsonl
flutter test --no-pub test/review/review_matrix_test.dart -r failures-only \
  --dart-define=FORTAL_REVIEW_OUT="$out" \
  --dart-define=FORTAL_REVIEW_ONLY="${FORTAL_REVIEW_ONLY:-}" \
  --dart-define=FORTAL_REVIEW_PLANTED=true
dart run tool/review_report.dart "${report[@]}"
