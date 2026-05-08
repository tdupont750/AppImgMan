#!/usr/bin/env bash
# --update with an optional <new-path> repoints Exec= at the new
# AppImage, marks it executable, keeps the existing .desktop filename,
# and does not touch the previous AppImage on disk.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Foo-1.0.AppImage
printf '\n\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1

make_appimage Foo-2.0.AppImage
chmod -x "$DATA_DIR/Foo-2.0.AppImage"

printf '\n\n' | run_script --update foo-1-0 "$DATA_DIR/Foo-2.0.AppImage" >/dev/null 2>&1

desktop="$APPS_DIR/foo-1-0.desktop"
assert_file_exists "$desktop"
assert_contains "$(field "$desktop" Exec)" "$DATA_DIR/Foo-2.0.AppImage"
[[ -x $DATA_DIR/Foo-2.0.AppImage ]] || fail 'new AppImage was not made executable'
[[ -f $DATA_DIR/Foo-1.0.AppImage ]] || fail 'old AppImage should not have been deleted'
