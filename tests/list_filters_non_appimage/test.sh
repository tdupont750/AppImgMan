#!/usr/bin/env bash
# --list must include AppImage entries and exclude any other .desktop
# files that happen to live in the apps dir.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

# Pre-existing non-AppImage entry the script must ignore.
cat > "$APPS_DIR/something-else.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Something Else
Exec=/usr/bin/cat %u
EOF

make_appimage Foo-1.0.AppImage
printf '\n\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1

out=$(run_script --list 2>&1)
assert_contains "$out" 'foo-1-0.desktop'
assert_contains "$out" "$DATA_DIR/Foo-1.0.AppImage"
[[ $out != *something-else* ]] || fail 'non-AppImage entry leaked into --list output'
