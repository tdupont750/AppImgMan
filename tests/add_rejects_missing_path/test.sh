#!/usr/bin/env bash
# --add must error when the path does not exist.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

out=$(run_script --add "$DATA_DIR/does-not-exist.AppImage" 2>&1) && rc=0 || rc=$?
[[ $rc -ne 0 ]] || fail '--add should fail for missing path'
assert_contains "$out" 'not a regular file'
