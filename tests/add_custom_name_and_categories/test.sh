#!/usr/bin/env bash
# --add accepts a custom display Name and a multi-select for Categories.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Cursor-0.42.AppImage
printf 'Cursor IDE\n4,7\n' | run_script --add "$DATA_DIR/Cursor-0.42.AppImage" >/dev/null 2>&1

desktop="$APPS_DIR/cursor-0-42.desktop"
assert_file_exists "$desktop"
assert_eq "$(field "$desktop" Name)" 'Cursor IDE'
assert_eq "$(field "$desktop" Categories)" 'Development;Graphics;'
