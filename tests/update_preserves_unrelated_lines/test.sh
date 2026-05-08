#!/usr/bin/env bash
# After --add, hand-edit the .desktop file to add Icon=, Comment=,
# MimeType=, Keywords=, a blank line, and a custom [Desktop Action ...]
# group. Run --update with Enter+Enter (no changes) and verify every
# unrelated line survives byte-for-byte. Only Name=/Exec=/Categories=
# may be touched, and they must also remain unchanged when the user
# kept the defaults.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Foo-1.0.AppImage
printf '\n4\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1
desktop="$APPS_DIR/foo-1-0.desktop"

# Append manual fields and a custom action group.
cat >> "$desktop" <<'EOF'
Icon=foo
Comment=An example
MimeType=text/plain;application/json;
Keywords=demo;example;

[Desktop Action open-new-window]
Name=New Window
Exec=/usr/bin/true
EOF

# Snapshot before the update.
before=$(cat "$desktop")

# No new path; Enter+Enter at both prompts.
printf '\n\n' | run_script --update foo-1-0 >/dev/null 2>&1

# Whole file should be byte-for-byte identical.
after=$(cat "$desktop")
[[ $before == "$after" ]] || {
    diff <(printf '%s\n' "$before") <(printf '%s\n' "$after") >&2 || true
    fail 'desktop file was modified despite Enter,Enter on --update'
}
