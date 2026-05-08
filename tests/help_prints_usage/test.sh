#!/usr/bin/env bash
# `-h`, `--help`, and no-args invocation all print usage and exit 0.
# An unknown flag prints usage to stderr and exits 2.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

for arg in '-h' '--help'; do
    out=$("$SCRIPT" "$arg")
    assert_contains "$out" '--list'
    assert_contains "$out" '--add'
    assert_contains "$out" '--update'
    assert_contains "$out" '--remove'
done

out=$("$SCRIPT" --bogus 2>&1) && rc=0 || rc=$?
assert_eq "$rc" '2' 'unknown flag should exit 2'
assert_contains "$out" '--list'
