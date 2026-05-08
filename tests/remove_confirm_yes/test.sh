#!/usr/bin/env bash
# --remove with 'y' deletes the .desktop file but leaves the AppImage.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Foo-1.0.AppImage
printf '\n\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1
desktop="$APPS_DIR/foo-1-0.desktop"
assert_file_exists "$desktop"

printf 'y\n' | run_script --remove foo-1-0 >/dev/null 2>&1
assert_file_absent "$desktop"
[[ -f $DATA_DIR/Foo-1.0.AppImage ]] || fail 'AppImage should not be deleted by --remove'
