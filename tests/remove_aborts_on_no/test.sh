#!/usr/bin/env bash
# --remove with 'n' aborts (exit 1) and the .desktop file remains.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Foo-1.0.AppImage
printf '\n\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1
desktop="$APPS_DIR/foo-1-0.desktop"

if printf 'n\n' | run_script --remove foo-1-0 >/dev/null 2>&1; then
    fail '--remove should exit non-zero when user answers no'
fi
assert_file_exists "$desktop"
