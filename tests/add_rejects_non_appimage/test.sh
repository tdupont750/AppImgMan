#!/usr/bin/env bash
# --add must reject paths whose basename does not end in .AppImage.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

printf '#!/bin/sh\n' > "$DATA_DIR/not-appimage.bin"
out=$(run_script --add "$DATA_DIR/not-appimage.bin" 2>&1) && rc=0 || rc=$?
[[ $rc -ne 0 ]] || fail '--add should fail for non-.AppImage extension'
assert_contains "$out" 'not an AppImage'
[[ -z $(ls "$APPS_DIR") ]] || fail 'apps dir should remain empty'
