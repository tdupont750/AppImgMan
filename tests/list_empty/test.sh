#!/usr/bin/env bash
# --list against an empty apps dir prints the header on stdout and a
# notice on stderr; exit status is 0.
set -euo pipefail
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
setup

stdout=$(run_script --list 2>/dev/null)
stderr=$(run_script --list 2>&1 >/dev/null)
assert_contains "$stdout" 'Name'
assert_contains "$stderr" 'no AppImage desktop entries'
