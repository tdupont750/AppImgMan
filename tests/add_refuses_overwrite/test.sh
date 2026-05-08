#!/usr/bin/env bash
# A second --add of the same AppImage must error and not modify the
# existing .desktop file.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Foo-1.0.AppImage
printf '\n\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1
desktop="$APPS_DIR/foo-1-0.desktop"
assert_file_exists "$desktop"
before=$(cat "$desktop")

if printf '\n\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/tmp/$$.out 2>&1; then
    fail '--add should refuse to overwrite an existing entry'
fi
assert_contains "$(cat /tmp/$$.out)" 'already exists'
rm -f /tmp/$$.out
assert_eq "$(cat "$desktop")" "$before" 'desktop file was modified after a refused overwrite'
