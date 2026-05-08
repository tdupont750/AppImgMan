#!/usr/bin/env bash
# --add with Enter,Enter accepts inferred Name and default category,
# writes the expected file, and re-applies +x to the AppImage.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Foo-1.0.AppImage
chmod -x "$DATA_DIR/Foo-1.0.AppImage"

printf '\n\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1

desktop="$APPS_DIR/foo-1-0.desktop"
assert_file_exists "$desktop"
assert_eq "$(field "$desktop" Name)" 'Foo'
assert_eq "$(field "$desktop" Categories)" 'Utility;'
assert_eq "$(field "$desktop" Type)" 'Application'
assert_contains "$(field "$desktop" Exec)" "$DATA_DIR/Foo-1.0.AppImage"
[[ -x $DATA_DIR/Foo-1.0.AppImage ]] || fail 'AppImage was not made executable'
