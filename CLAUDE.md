# Repository: appimgman

Single-file Bash tool that manages XDG `.desktop` launcher entries
pointing at AppImage executables. Subcommands: `--list`, `--add`,
`--update`, `--remove`, plus a global `--apps-dir <dir>` override.
`--add` and `--update` run an interactive Name + Categories wizard.

## Layout

- `appimgman` — the script. The whole tool. `bash`, `set -euo pipefail`.
- `docs/appimage-desktop-manager.md` — canonical reference. Update this
  whenever you change behavior; the script's own header doc-comment
  must stay in sync too.
- `tests/` — folder-per-test suite. `tests/lib.sh` is shared helpers,
  `tests/run_all.sh` is the runner.
- `.github/workflows/tests.yml` — runs the suite on push + PR.
- `README.md` — public-facing entry point; keep it short and link to
  `docs/` for details.

## Conventions

- No dependencies beyond standard userland (`grep`, `sed`, `basename`,
  `readlink`, `chmod`, `rm`). Don't introduce `jq`, `awk`-heavy
  pipelines, etc. without reason.
- The argument loop in `appimgman` parses `--apps-dir` repeatedly until
  it hits a subcommand, then dispatches and exits. Add new subcommands
  there.
- The `CATEGORIES` array and `DEFAULT_CATEGORY_INDEX` define the
  FreeDesktop main category picker. Keep the order matching the spec.
- `read` calls use `|| reply=''` so EOF on a non-TTY stdin doesn't
  trip `set -e`. Preserve that pattern when adding new prompts.
- Tests assert against substrings of stderr (e.g. `'no matching'`,
  `'already exists'`, `'ambiguous'`). If you change an error message,
  grep `tests/` and update the matching test.
- Comments in the script should explain *why*, not *what*. Function
  doc-comments describe the contract (args, return, side effects).

## Testing

- `bash tests/run_all.sh` — run all tests.
- `bash tests/run_all.sh 'remove_*'` — filter by glob (matched against
  test directory names).
- Each test lives in `tests/<name>/test.sh`, sources `tests/lib.sh`,
  calls `setup` (creates tempdir, registers EXIT trap to remove it),
  drops dummy AppImages into `$DATA_DIR`, and runs `run_script ...`
  which forwards `--apps-dir "$APPS_DIR"`. Helpers: `make_appimage`,
  `field`, `assert_eq`, `assert_contains`, `assert_file_exists`,
  `assert_file_absent`, `fail`.
- Adding a new test: create `tests/<name>/test.sh` (executable), follow
  the pattern of an existing test. The runner discovers it
  automatically.

## When making changes

- Behavior change → update the script's header doc-comment AND
  `docs/appimage-desktop-manager.md`. The README only needs touching
  if the public-facing usage shape changes.
- Run `bash tests/run_all.sh` before committing; CI runs the same.
- Commits in this repo use the trailer
  `Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>`.
