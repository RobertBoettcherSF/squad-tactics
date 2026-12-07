#!/bin/sh
# File: run-tests.sh | Version: 0.1.0 | Updated: 2026-12-07
# Entry point. Works from a fresh clone. One summary line per suite, "smoke ok" last,
# exit code is the verdict. Warnings fail the build (-gnatwa -gnatwe, D-012, D-015).
# Pick the compiler with GNATMAKE=<path>; default is gnatmake, else gnatmake-14.
set -e
cd "$(dirname "$0")"
GM=${GNATMAKE:-$(command -v gnatmake || command -v gnatmake-14)}
[ -n "$GM" ] || { echo "no gnatmake found; set GNATMAKE=" >&2; exit 2; }
echo "compiler: $("$GM" --version | head -1)"
OUT=obj/$(echo "$GM" | tr '/' '_')
mkdir -p "$OUT"
FLAGS="-q -gnat2022 -gnata -gnatwa -gnatwe -g -Isrc -D $OUT"
# shellcheck disable=SC2086
"$GM" $FLAGS src/squad_tactics_main.adb -o "$OUT/main" -bargs -E -static
# shellcheck disable=SC2086
"$GM" $FLAGS tests/smoke.adb -o "$OUT/smoke" -bargs -E -static
echo "build ok (0 warnings)"

"$OUT/main" | grep -q '^banner hash ' || { echo "main printed no banner hash" >&2; exit 1; }
echo "main ok"
if "$OUT/main" --fail-demo >"$OUT/fail.out" 2>"$OUT/fail.err"; then
  echo "fail-demo must exit non-zero" >&2; exit 1
fi
grep -q 'VALIDATION/CRASH: .*squad_tactics_main.adb:[0-9]' "$OUT/fail.err" || { echo "no file:line in failure" >&2; exit 1; }
grep -q '^Stack trace:' "$OUT/fail.err" || { echo "no stack trace" >&2; exit 1; }
grep -q 'squad_tactics-diagnostics.adb:[0-9]' "$OUT/fail.err" || { echo "trace has no source lines" >&2; exit 1; }
echo "stack_trace ok"

"$OUT/smoke"
