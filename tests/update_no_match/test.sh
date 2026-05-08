#!/usr/bin/env bash
# --update against a query that matches nothing must error.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

out=$(run_script --update nonexistent 2>&1) && rc=0 || rc=$?
[[ $rc -ne 0 ]] || fail '--update should fail with no match'
assert_contains "$out" 'no matching'
