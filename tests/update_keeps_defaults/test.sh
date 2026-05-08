#!/usr/bin/env bash
# --update with Enter,Enter must preserve the entry's current Name= and
# Categories= verbatim.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Foo-1.0.AppImage
printf 'My Foo\n4,7\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1
desktop="$APPS_DIR/foo-1-0.desktop"

printf '\n\n' | run_script --update foo-1-0 >/dev/null 2>&1
assert_eq "$(field "$desktop" Name)" 'My Foo'
assert_eq "$(field "$desktop" Categories)" 'Development;Graphics;'
