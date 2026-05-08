#!/usr/bin/env bash
#
# Discover and run every tests/<name>/test.sh script. Each test runs in
# its own bash process so a failing test cannot poison the runner. Exit
# code is 0 if all tests pass, 1 otherwise.
#
# Usage:
#   bash tests/run_all.sh           # run every test
#   bash tests/run_all.sh add_*     # run only matching subdirs

set -uo pipefail

cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

if [[ -t 1 ]]; then
    GREEN=$'\033[32m'
    RED=$'\033[31m'
    DIM=$'\033[2m'
    RESET=$'\033[0m'
else
    GREEN= RED= DIM= RESET=
fi

shopt -s nullglob
patterns=("$@")
if (( ${#patterns[@]} == 0 )); then
    patterns=('*')
fi

declare -a tests=()
for pattern in "${patterns[@]}"; do
    for dir in $pattern/; do
        [[ -f "${dir}test.sh" ]] || continue
        tests+=("${dir%/}")
    done
done

if (( ${#tests[@]} == 0 )); then
    echo 'no tests matched' >&2
    exit 1
fi

passed=0
failed=0
failed_names=()
for name in "${tests[@]}"; do
    output=$(bash "$name/test.sh" 2>&1)
    rc=$?
    if [[ $rc -eq 0 ]]; then
        printf '[ %sOK%s ] %s\n' "$GREEN" "$RESET" "$name"
        ((passed++))
    else
        printf '[%sFAIL%s] %s (exit %d)\n' "$RED" "$RESET" "$name" "$rc"
        printf '%s%s%s\n' "$DIM" "$(printf '%s\n' "$output" | sed 's/^/         /')" "$RESET"
        ((failed++))
        failed_names+=("$name")
    fi
done

total=$((passed + failed))
echo
if (( failed == 0 )); then
    printf '%s%d passed%s (%d total)\n' "$GREEN" "$passed" "$RESET" "$total"
    exit 0
else
    printf '%s%d passed%s, %s%d failed%s (%d total)\n' \
        "$GREEN" "$passed" "$RESET" "$RED" "$failed" "$RESET" "$total"
    printf 'Failed: %s\n' "${failed_names[*]}"
    exit 1
fi
