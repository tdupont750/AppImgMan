# Shared helpers for appimgman unit tests.
#
# Source this file from each test.sh:
#
#   source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib.sh"
#   setup
#   ...assertions...
#
# After `setup` runs, the following are available:
#   $REPO_ROOT  — repo root (resolved via this file's location)
#   $SCRIPT     — absolute path to ./appimgman
#   $TEST_DIR   — ephemeral tempdir, removed on exit by trap
#   $APPS_DIR   — $TEST_DIR/apps   (passed via --apps-dir)
#   $DATA_DIR   — $TEST_DIR/data   (place to drop dummy AppImages)
#
# Helpers: make_appimage, run_script, field, fail,
#          assert_eq, assert_contains, assert_file_exists, assert_file_absent.

REPO_ROOT=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)
SCRIPT="$REPO_ROOT/appimgman"

setup() {
    TEST_DIR=$(mktemp -d -t appimgman-XXXXXX)
    APPS_DIR="$TEST_DIR/apps"
    DATA_DIR="$TEST_DIR/data"
    mkdir -p "$APPS_DIR" "$DATA_DIR"
    trap 'rm -rf "$TEST_DIR"' EXIT
}

# make_appimage <basename>
#   Drop a stub shell-script AppImage into $DATA_DIR. Caller can chmod
#   it -x first to verify --add re-applies +x.
make_appimage() {
    printf '#!/bin/sh\necho %s\n' "$1" > "$DATA_DIR/$1"
}

# run_script [args...]
#   Invoke the script under test with --apps-dir bound to the sandbox.
run_script() {
    "$SCRIPT" --apps-dir "$APPS_DIR" "$@"
}

# field <desktop-file> <key>
#   Echo the value of the first ^Key= line in the file, or empty.
field() {
    local file=$1 key=$2 line
    line=$(grep -m1 "^${key}=" "$file" || true)
    printf '%s\n' "${line#${key}=}"
}

fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

assert_eq() {
    local actual=$1 expected=$2 msg=${3:-values differ}
    [[ $actual == "$expected" ]] \
        || fail "$msg: got $(printf '%q' "$actual"), expected $(printf '%q' "$expected")"
}

assert_contains() {
    local haystack=$1 needle=$2 msg=${3:-substring missing}
    [[ $haystack == *"$needle"* ]] \
        || fail "$msg: $(printf '%q' "$needle") not in $(printf '%q' "$haystack")"
}

assert_file_exists() {
    [[ -f $1 ]] || fail "expected file to exist: $1"
}

assert_file_absent() {
    [[ ! -e $1 ]] || fail "expected file to not exist: $1"
}
