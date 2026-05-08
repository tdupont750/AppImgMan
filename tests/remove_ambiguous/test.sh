#!/usr/bin/env bash
# When two AppImage entries share the same Name=, --remove by Name must
# refuse to guess and ask for the exact filename.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Foo-1.0.AppImage
make_appimage Foo-2.0.AppImage
printf '\n\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1
printf '\n\n' | run_script --add "$DATA_DIR/Foo-2.0.AppImage" >/dev/null 2>&1

out=$(run_script --remove 'Foo' 2>&1) && rc=0 || rc=$?
[[ $rc -ne 0 ]] || fail '--remove should fail on ambiguous Name match'
assert_contains "$out" 'ambiguous'
assert_contains "$out" 'foo-1-0.desktop'
assert_contains "$out" 'foo-2-0.desktop'
[[ -f $APPS_DIR/foo-1-0.desktop && -f $APPS_DIR/foo-2-0.desktop ]] \
    || fail 'no entry should be deleted on ambiguous match'
