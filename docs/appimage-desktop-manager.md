# AppImage Desktop Entry Manager

`appimgman` is a Bash script that manages XDG `.desktop`
launcher files in `~/.local/share/applications/` which point to AppImage
executables.

## Why

[AppImages][appimage] are self-contained Linux app binaries that don't
register themselves with the desktop. To make one show up in the
application menu / launcher / `xdg-open` you have to hand-write a
`.desktop` file in `~/.local/share/applications/` with the right
`Exec=` path, a `Type=Application` line, and (often) remember to
`chmod +x` the AppImage itself. Doing that by hand for every download
is tedious and easy to get wrong.

This script automates the three operations you actually want:

- `--list` — show every AppImage launcher you've already added.
- `--add <path>` — create a launcher for an AppImage in one step.
- `--update <name> [<new-path>]` — re-run the wizard against an
  existing entry, optionally swapping in a new AppImage path.
- `--remove <name>` — delete a launcher (with confirmation).

It deliberately does **not** manage the AppImage binaries themselves;
it only manages the small `.desktop` files that point at them.

[appimage]: https://appimage.org/

## Installation

The script is a single self-contained Bash file with no dependencies
beyond a normal POSIX userland (`grep`, `sed`, `basename`, `readlink`,
`chmod`, `rm`).

```sh
chmod +x appimgman
# Make it available on PATH (one option):
ln -s "$PWD/appimgman" ~/.local/bin/appimgman
```

## Usage

```
appimgman [--apps-dir <dir>] --list
appimgman [--apps-dir <dir>] --add <path-to-AppImage>
appimgman [--apps-dir <dir>] --update <name-or-filename> [<new-path>]
appimgman [--apps-dir <dir>] --remove <name-or-filename>
appimgman -h | --help
```

### Global options

| Flag | Purpose |
| --- | --- |
| `--apps-dir <dir>` | Override the applications directory. Defaults to `$XDG_DATA_HOME/applications`, falling back to `~/.local/share/applications`. Useful for tests and for managing system entries under `/usr/share/applications`. |
| `-h`, `--help` | Print usage and exit. |

### Examples

```sh
# Add a freshly downloaded AppImage (interactive)
appimgman --add ~/Downloads/Cursor-0.42.AppImage
# Name [Cursor]:                  ← Enter accepts inferred default
# Categories ... Select [Utility]: 4   ← Development
# → wrote /home/me/.local/share/applications/cursor-0-42.desktop

# Update an existing entry — defaults are the entry's current values
appimgman --update cursor-0-42
# Name [Cursor]:                            ← Enter keeps current
# Categories ... Select [keep 'Development']:   ← Enter keeps current
# → updated .../cursor-0-42.desktop

# Repoint the same entry at a newer AppImage on disk
appimgman --update cursor-0-42 ~/Downloads/Cursor-0.43.AppImage

# List launchers
appimgman --list
# Name        File                  AppImage
# Cursor 0.42 cursor-0-42.desktop   /home/me/Downloads/Cursor-0.42.AppImage

# Remove by display Name=
appimgman --remove "Cursor 0.42"
# File:     cursor-0-42.desktop
# Name:     Cursor 0.42
# AppImage: /home/me/Downloads/Cursor-0.42.AppImage
# Delete this entry? [y/N] y
# removed cursor-0-42.desktop

# Run against a sandbox directory (useful for tests)
appimgman --apps-dir /tmp/sandbox --list
```

## Subcommand behavior

### `--list`

Iterates `<apps-dir>/*.desktop`, keeps only AppImage-managed entries,
and prints a tab-separated table: `Name`, desktop filename, AppImage
path. If no entries are found, writes `(no AppImage desktop entries)`
to stderr (and the table is empty).

### `--add <path>`

1. Resolves `<path>` to an absolute path via `readlink -f`.
2. Errors if the file does not exist or its basename does not end in
   `.AppImage` (case-insensitive).
3. `chmod u+x` on the AppImage if not already executable.
4. Derives the **desktop filename**: lowercased, runs of non-alphanumerics
   collapsed to `-`, leading/trailing `-` stripped, then `.desktop`
   (`Foo-1.0.AppImage` → `foo-1-0.desktop`). The full basename
   (including version) is used so different versions of the same app
   don't collide. If the slug would be empty, falls back to
   `appimage.desktop`.
5. Refuses if `<apps-dir>/<filename>` already exists; the caller must
   `--remove` first. There is no `--force` flag.
6. Runs an **interactive two-step prompt**:

   **Step 1 — Name.** Offers a default inferred from the filename by
   stripping `.AppImage`, then iteratively stripping recognized tail
   tokens until none match:
   - **Arch suffix**: `x86_64`, `amd64`, `aarch64`, `arm64`, `i686`,
     `i386`.
   - **Pre-release tag**: `rc<n>`, `beta<n>`, `alpha<n>`, `dev`,
     `preview`, `pre`.
   - **Version segment**: any tail starting with a digit (e.g. `-1.2.3`,
     `_2024.7.0`).

   Remaining `_` and `-` are replaced with spaces. Examples:

   | Filename | Inferred Name |
   | --- | --- |
   | `Foo-1.0.AppImage` | `Foo` |
   | `Foo-1.2.3-x86_64.AppImage` | `Foo` |
   | `Cursor-0.42.7-rc1-x86_64.AppImage` | `Cursor` |
   | `Bitwarden_2024.7.0_amd64.AppImage` | `Bitwarden` |
   | `simple.AppImage` | `simple` |

   The prompt is `Name [<inferred>]:`. Pressing Enter accepts the
   default; any other text becomes the `Name=` value verbatim.

   **Step 2 — Categories.** Lists the FreeDesktop main categories with
   numbers and prompts for a comma-separated selection:

   ```
   Categories (FreeDesktop main categories — comma-separated numbers):
      1) AudioVideo       8) Network
      2) Audio            9) Office
      3) Video           10) Science
      4) Development     11) Settings
      5) Education       12) System
      6) Game            13) Utility
      7) Graphics
   Select [13]:
   ```

   Pressing Enter selects `Utility` (the default). Multiple categories
   are joined with `;`, deduplicated, and written in the order entered.
   Invalid input (non-numeric, out of range) re-prompts.
7. Writes:
   ```
   [Desktop Entry]
   Type=Application
   Name=<chosen>
   Exec="<absolute path>" %U
   Terminal=false
   Categories=<chosen>;
   ```
8. `chmod 644` on the new file and prints `wrote <path>`.

Both prompts read from stdin, so the flow can be driven non-interactively
by piping responses (one line each):

```sh
printf 'Cursor IDE\n4,7\n' | appimgman --add ~/Downloads/Cursor-0.42.AppImage
```

### `--update <name-or-filename> [<new-path>]`

Re-runs the `--add` wizard against an existing entry. The desktop
filename itself is **never** changed.

Edits are line-aware: only `Name=`, `Exec=`, and `Categories=` may
change, and only when the user actually changes them. Every other
line in the file — `Icon=`, `Comment=`, `MimeType=`, `Keywords=`,
blank lines, custom `[Desktop Action …]` groups, anything you've
edited by hand — is preserved verbatim.

1. Locates the entry by the same matching rules as `--remove`
   (filename with or without `.desktop`, or `Name=` field — exact,
   case-sensitive). Errors on zero matches; lists candidates and aborts
   on multiple matches.
2. Resolves the new `Exec=` value:
   - With `<new-path>`: validates it exists and ends in `.AppImage`,
     `chmod u+x`, and uses its absolute path. The first `Exec=` line
     in the file is replaced.
   - Without `<new-path>`: the existing `Exec=` line is left untouched.
3. Runs the wizard with the entry's current values as defaults:
   - Name prompt: `Name [<current>]:`. Pressing Enter keeps the current
     name (and the existing `Name=` line is left untouched). Typing
     anything else replaces the first `Name=` line.
   - Categories prompt: `Select [keep '<current>']:`. Pressing Enter
     leaves the existing `Categories=` line alone — including any
     non-main categories you've added by hand. Entering numbers
     replaces the first `Categories=` line with the fresh selection.
4. If a field was changed but the file has no such line (e.g., a
   hand-written entry that never had a `Categories=` line), the new
   `Key=Value` line is appended at the end of the file.
5. Prints `updated <path>`.

### `--remove <name-or-filename>`

1. Considers only AppImage-managed entries under `<apps-dir>`.
2. Treats the argument as an exact, case-sensitive match against any of:
   - the desktop filename (`foo.desktop`),
   - the desktop filename without `.desktop` (`foo`),
   - the `Name=` field (`Foo 1.0`).
3. **0 matches** → prints an error to stderr, exits 1.
4. **2+ matches** → lists the matches on stderr and exits 1; the user
   must re-run with the exact filename.
5. **1 match** → prints `File:`, `Name:`, `AppImage:`, then prompts
   `Delete this entry? [y/N]` on stdout. Only `y` or `Y` confirms;
   anything else prints `aborted` and exits 1.
6. On confirm: `rm` the `.desktop` file (the AppImage binary itself is
   never touched) and prints `removed <basename>`.

## Identifying "AppImage" desktop files

A `.desktop` file is considered AppImage-managed when its `Exec=` line
resolves to an executable path ending in `.AppImage` (case-insensitive).
Parsing rules:

- The first `Exec=` line in the file is used.
- Surrounding double quotes around the executable path are stripped.
- A trailing field code (one of `%u`, `%U`, `%f`, `%F`, `%i`, `%c`,
  `%k`) is removed along with the whitespace separating it from the
  path.

This means launchers added by hand still get picked up by `--list` and
`--remove` as long as they follow the conventional `Exec="<path>" %U`
shape. Launchers whose `Exec=` points at a wrapper script or symlink
are not detected as AppImages, even if the wrapper itself invokes one.

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Success. |
| `1` | Runtime error: missing file, no match, ambiguous match, non-AppImage path passed to `--add` / `--update`, or user declined a `--remove` confirmation. |
| `2` | Usage error: bad/missing arguments or unknown flag. |

## Design decisions

- **Icons**: skipped. The generated `.desktop` file has no `Icon=` line
  and launchers fall back to a generic icon. Auto-extracting an icon
  from the AppImage was considered but is significantly more complex
  and not worth the maintenance burden for this script.
- **`--remove` matching**: filename or `Name=`, exact and case-sensitive.
  Ambiguous matches abort instead of guessing.
- **No `--force` on `--add`**: overwriting an existing entry is an
  explicit two-step (`--remove` then `--add`) so updates can't silently
  clobber a launcher with a different `Exec=` path.
- **AppImage binary is never modified beyond `chmod u+x`**: the script
  manages launchers, not application installs.
- **Single-file Bash, no dependencies**: easy to drop on any Linux box
  with a normal userland.

## Edge cases and non-goals

- The script does not detect or migrate launchers when an AppImage is
  moved on disk. The `Exec=` path is recorded as the absolute path at
  the time of `--add`; if you move the file you must `--remove` and
  `--add` again.
- Symlinks to AppImages are followed by `readlink -f`, so the
  `.desktop` file points at the real file, not the symlink.
- Filenames containing characters that resolve to an empty slug after
  normalization fall back to `appimage.desktop`. In practice this only
  happens with pathological names like `___.AppImage`.
- The script does not run `update-desktop-database`; modern desktop
  environments pick up changes in `~/.local/share/applications/`
  automatically.

## Verification

End-to-end manual test from the repo root:

1. Make a dummy AppImage:
   ```sh
   printf '#!/bin/sh\necho hi\n' > /tmp/Foo-1.0.AppImage
   chmod -x /tmp/Foo-1.0.AppImage
   ```
2. `printf '\n\n' | appimgman --add /tmp/Foo-1.0.AppImage` —
   accepts the inferred Name (`Foo`) and default category (`Utility`);
   creates `~/.local/share/applications/foo-1-0.desktop`; AppImage is
   now executable; `Exec=` contains the absolute path; `Name=Foo` and
   `Categories=Utility;`.
3. `printf '\n\n' | appimgman --add /tmp/Foo-1.0.AppImage`
   — errors "already exists" (exit 1).
4. `appimgman --list` — shows the entry; pre-existing
   non-AppImage entries do not appear.
5. `appimgman --remove foo-1-0` — prompts; answer `n` →
   "aborted" (exit 1), file still exists.
6. `appimgman --remove "Foo"` — prompts; answer `y` →
   file removed (exit 0).
7. `appimgman --remove foo-1-0` — "no matching" error
   (exit 1).
8. `appimgman --list` — entry gone; AppImage binary still
   present at `/tmp/Foo-1.0.AppImage`.
9. Sandbox: `appimgman --apps-dir "$(mktemp -d)" --list`
   should print only the header row and a `(no AppImage desktop
   entries)` notice; the real `~/.local/share/applications/` is
   untouched.
