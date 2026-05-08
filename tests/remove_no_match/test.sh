#!/usr/bin/env bash
# --remove with no matching entry must error.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

out=$(run_script --remove nonexistent 2>&1) && rc=0 || rc=$?
[[ $rc -ne 0 ]] || fail '--remove should fail with no match'
assert_contains "$out" 'no matching'
