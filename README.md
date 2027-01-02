# My configuration (dot files)

## Dependencies

- [dotter](https://github.com/SuperCuber/dotter)
    For deploying
- [minijinja-cli](https://github.com/mitsuhiko/minijinja/tree/main/minijinja-cli)
    For building
- Python 3
    For building the theme's colours

Each package may have additional dependencies but these are checked by dotter in pre-deploy.

## Installation

> The deployment locations are read from the `XDG_*_HOME` variables. The deployed `.profile` exports the XDG variables as they were at build time, so later builds from a login shell keep using the same locations.
>
> To use an XDG-user-directories style of naming for the XDG base directories, source `user-style-directories.sh` before running `./build`.

Building generates the templates' outputs and dotter's configuration, including a template for `local.toml`:
```sh
./build
```

Dotter needs a `local.toml` that selects the packages for this machine. The template lists every package, so copy it and remove the ones this machine should not have:

```sh
cp .dotter/local.toml.template .dotter/local.toml
edit .dotter/local.toml
```

Then deploy with:

```sh
dotter deploy
```

### Packages

The configuration is broken up into "packages". These will in the future be replaced with real packages.

The `package.toml` holds some extra setting for each package, such as `depends`, `variables`, and `machine` for a package that is machine-specific.

A package lists what it needs from the system in these variables which are checked by pre-deploy:

| Variable      | Checked by                                                             |
| ------------- | ---------------------------------------------------------------------- |
| `commands`    | being executable                                                       |
| `fonts`       | being found by `fc-list`                                               |
| `portals`     | a `<name>.portal` file in `XDG_DATA_DIRS`                              |
| `gtk_themes`  | a `themes/<name>` directory in `XDG_DATA_DIRS`                         |
| `libraries`   | being known to the dynamic linker (`ldconfig -p`)                      |
| `files`       | existing, for files with the same path everywhere                      |
| `pam_modules` | being in a PAM module directory (only the system packages)             |
| `processes`   | `pgrep` finding it (the user's own for the user packages)              |
| `sockets`     | a socket at the path (which may use variables like `$XDG_RUNTIME_DIR`) |

## System Configuration

The system configuration lives in the `system` directory, which has its own dotter configuration. It is deployed from a separate clone owned by root, so `/etc` never links to user owned files.

| Repository            | Creation                  | Role      |
| --------------------- | ------------------------- | --------- |
| GitHub                |                           | origin    |
| `~/.../configuration` | clone as user from GitHub | editing   |
| `/.../configuration`  | clone as root from user   | deploying |

### Installation

> NOTE: The root clone needs to be cloned with `--no-hardlinks`.

For example if the system configuration is put into `/opt` and the user configuration is in `~/Projects`:

```sh
cd /opt
sudo git clone --no-hardlinks ~/Projects/configuration
cd configuration
sudo ./generate-dotter-configuration system
cd system
sudo cp .dotter/local.toml.template .dotter/local.toml
sudoedit .dotter/local.toml
sudo dotter deploy
```

## To-Do List

- a clipboard manager or at least wl-clip-persist
- a console font (of jetbrains mono)
- a keyboard layout (console && Wayland)
- Bitwarden: unlock with only a fingerprint after the app starts (Linux requires the master password or PIN first)
- find a nice serif/math font that isn't just the typst default
- fix whatever is going on the the btop config
- kitten ssh copies kitty's own terminfo to other machines, which cannot clear the scrollback
- look over fastfetch (it also prints the C locale)
- picard (with chromaprint)
- auto clicker configuration
- bacon
- bluetui?
- claude-code?
- harper
- inkscape
- jolt
- kdenlive
- ksudoku
- mpv
- reaper
- steam?
- yetris?
- fstrim (weekly SSD trimming)
- caligua
- share clipboard on tailnet
- prepare message git hook 'Initial commit' on first commit
- prepare message git hook Add TODO/WIP if commit contains some specific TODO marker
- move git hooks to the config directory
- set up a better data backup solution
- figure out what to do with nicotine
- auto unlock once with disc encryption
- document sync
- paru chroot
- DNS/TLS
- plymouth

### New Software

- unit conversion
- unicode explorer
- wikipedia & wiktionary
- posix spec
- regex explorer
- typst repl
- emoji picker

### Theme

- finish the big theme refactor

- discord (vesktop)
- GRUB
- KDE apps
    - kdeconnect
    - kdenlive
    - ksudoku
    - kwalletmanager
- prismlauncher
- audacity
- Zed TO-DOs
- Zed buttons in popups look weird.
- fix Alpine prompt emoji

- better nu prompt character
- fix JS/TS doc comments in zed

blocked on the big theme refactor:
- delta: diff backgrounds (`plus-style`, `minus-style` and their `emph` variants) from tints
- zed: `created` and `deleted` backgrounds from tints (currently invisible in dark mode)
- zed & textadept: strong yellow tint for search results

### Key-Bindings

- browser
- bash line editor?
- kitty: `ctrl+c` copies the entire prompt if nothing is selected (probably needs shell integration or readline)
- moor (or other page) key-binds

### Potential Additions

- `/etc/skel`
- a login manager
- modprobe config
- quickshell
- switch shell
- sysctl config

## External Content

### Wallpapers

All wallpapers are taken from the [Rosé Pine Wallpaper repository](https://github.com/rose-pine/wallpapers) and are not licensed from here.

### Textadept LSP module

The LSP module in `textadept/configuration/textadept/modules/lsp/` is copied unmodified from the [Textadept 13.0 modules release](https://github.com/orbitalquark/textadept/releases/tag/textadept_13.0) and is not licensed from here.
