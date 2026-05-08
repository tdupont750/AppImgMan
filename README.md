# AppImgMan

AppImage Manager (or AIM for millennials) is my ~~dumbest~~ simpliest vibe code project yet: a Bash script to update XDG `.desktop` launcher entries for AppImages.

![AppImgMan](imgs/AppImgMan_small.png)


## Why

[AppImages](https://appimage.org/) are self-contained Linux app binaries that don't
register themselves with the desktop. To make one show up in your
application menu / launcher / `xdg-open`, you have to hand-write a
`.desktop` file in `~/.local/share/applications/` with the right
`Exec=` path, a `Type=Application` line, and remember to `chmod +x` the
AppImage itself. Doing that by hand for every download is tedious and
easy to get wrong.

`appimgman` automates the four operations you actually want.

## Install & Usage

```sh
chmod +x appimgman
```

```
appimgman --list
appimgman --add <path-to-AppImage>
appimgman --update <name-or-filename> [<new-path>]
appimgman --remove <name-or-filename>
appimgman -h | --help
```

`--add` and `--update` run an interactive two-step wizard:

1. **Name** — defaults to a best-guess inferred from the filename with
   version numbers, arch suffixes (`x86_64`, `amd64`, …), and
   pre-release tags (`rc1`, `beta`, …) stripped.
2. **Categories** — picked by number from the 13 FreeDesktop main
   categories (Development, Graphics, Office, Utility, …); accepts
   comma-separated multi-select.

Pressing Enter at either prompt accepts the default. Both prompts read
from stdin, so you can drive the script non-interactively:

```sh
printf 'Cursor IDE\n4,7\n' | appimgman --add ~/Downloads/Cursor-0.42.AppImage
```

`--remove` matches against either the desktop filename or the `Name=`
field and prompts y/N before deleting; the AppImage binary itself is
never touched. `--update` re-runs the wizard against an existing
entry, with the entry's current values offered as defaults; an
optional second argument repoints `Exec=` at a new AppImage path
without changing the `.desktop` filename.

`--apps-dir <dir>` overrides the default applications directory
(`$XDG_DATA_HOME/applications`, falling back to
`~/.local/share/applications`). Useful for sandboxed testing or for
managing entries under `/usr/share/applications`.

## Examples

```sh
# Add a freshly downloaded AppImage
appimgman --add ~/Downloads/Cursor-0.42.AppImage

# List everything appimgman manages
appimgman --list

# Repoint an existing entry at a newer AppImage
appimgman --update cursor-0-42 ~/Downloads/Cursor-0.43.AppImage

# Remove by display Name=
appimgman --remove "Cursor 0.42"
```

## Documentation

[`docs/appimage-desktop-manager.md`](docs/appimage-desktop-manager.md)
is the canonical reference: full subcommand semantics, parsing rules,
inference table, exit codes, edge cases, and an end-to-end
verification recipe.

## Development

Tests live under `tests/`, one folder per case. Each test creates an
ephemeral tempdir (auto-cleaned on exit) and exercises the script via
`--apps-dir`.

```sh
bash tests/run_all.sh              # run everything
bash tests/run_all.sh 'remove_*'   # run a subset
```

The same suite runs on every push and pull request via
`.github/workflows/tests.yml`.
