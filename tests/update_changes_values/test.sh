#!/usr/bin/env bash
# --update can change Name= and re-select Categories=. Match by Name=
# also works (not just by filename).
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Foo-1.0.AppImage
printf '\n\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1

printf 'Foo Renamed\n9\n' | run_script --update 'Foo' >/dev/null 2>&1

desktop="$APPS_DIR/foo-1-0.desktop"
assert_eq "$(field "$desktop" Name)" 'Foo Renamed'
assert_eq "$(field "$desktop" Categories)" 'Office;'
