#!/usr/bin/env bash
# When the user changes only Name= (Enter for Categories), the
# Categories= line and all other lines must remain byte-for-byte
# unchanged in the file.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

make_appimage Foo-1.0.AppImage
printf '\n4\n' | run_script --add "$DATA_DIR/Foo-1.0.AppImage" >/dev/null 2>&1
desktop="$APPS_DIR/foo-1-0.desktop"

# Append a manual line so we can verify it's preserved too.
echo 'Icon=foo' >> "$desktop"

# Capture every line except Name= as the "must-not-change" set.
before_others=$(grep -v '^Name=' "$desktop")

# Type a new Name; Enter to keep categories.
printf 'Renamed Foo\n\n' | run_script --update foo-1-0 >/dev/null 2>&1

# Name was changed.
assert_eq "$(field "$desktop" Name)" 'Renamed Foo'

# Everything else is unchanged.
after_others=$(grep -v '^Name=' "$desktop")
[[ $before_others == "$after_others" ]] || {
    diff <(printf '%s\n' "$before_others") <(printf '%s\n' "$after_others") >&2 || true
    fail 'non-Name lines were modified by --update'
}
