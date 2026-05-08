#!/usr/bin/env bash
# Exercise the filename → display Name inference end-to-end by running
# --add and accepting the inferred default for several known patterns.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

# filename → expected Name
declare -a CASES=(
    'Foo-1.0.AppImage|Foo'
    'Foo-1.2.3-x86_64.AppImage|Foo'
    'Cursor-0.42.7-rc1-x86_64.AppImage|Cursor'
    'Bitwarden_2024.7.0_amd64.AppImage|Bitwarden'
    'firefox-120.0.AppImage|firefox'
    'simple.AppImage|simple'
)

for case in "${CASES[@]}"; do
    fname=${case%|*}
    expected=${case#*|}
    # Each case gets its own apps dir so .desktop names cannot collide.
    apps=$(mktemp -d -p "$TEST_DIR")
    make_appimage "$fname"
    printf '\n\n' | "$SCRIPT" --apps-dir "$apps" --add "$DATA_DIR/$fname" >/dev/null 2>&1
    desktop=$(ls "$apps"/*.desktop)
    actual=$(field "$desktop" Name)
    assert_eq "$actual" "$expected" "infer_name failed for $fname"
done
