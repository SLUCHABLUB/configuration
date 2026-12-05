# My configuration (dot files)

## Dependencies

- [dotter](https://github.com/SuperCuber/dotter)
    For deploying
- [esh](https://github.com/jirutka/esh)
    For building

Each package may have additional dependencies but these are checked by dotter in pre-deploy.

## Installation

> The deployment locations are read from the `XDG_*_HOME` variables. The deployed `.profile` exports the XDG variables as they were at build time, so later builds from a login shell keep using the same locations.
>
> To use an XDG-user-directories style of naming for the XDG base directories, source `user-style-directories.sh` before running `./build`.

Building generates the templates' outputs and dotter's configuration, including a template for `local.toml`:
```sh
./build
```

Dotter needs a `local.toml` that selects the packages for this machine.
The template lists every package, so copy it and remove the ones this machine should not have:
```sh
cp .dotter/local.toml.template .dotter/local.toml
edit .dotter/local.toml
```

```sh
dotter deploy
```

### Packages

A package is a directory with a `package.toml`, and its files are deployed by where they are in it (see `generate-dotter-configuration`):

| In the package   | Deployed to         |
| ---------------- | ------------------- |
| `configuration/` | `XDG_CONFIG_HOME`   |
| `data/`          | `XDG_DATA_HOME`     |
| `executables/`   | `XDG_BIN_HOME`      |
| `home/`          | `~`                 |

The `package.toml` holds the package's dotter settings that its files cannot say, such as `depends` and `variables`,
and `machine = true` for a package that belongs to a single machine.

A package lists what it needs from the system under its own name in these variables,
which pre-deploy checks for by what they install rather than by a package manager's package names:

| Variable      | Checked by                                                 |
| ------------- | ---------------------------------------------------------- |
| `commands`    | being executable                                           |
| `fonts`       | being found by `fc-list`                                   |
| `portals`     | a `<name>.portal` file in `XDG_DATA_DIRS`                  |
| `gtk_themes`  | a `themes/<name>` directory in `XDG_DATA_DIRS`             |
| `pam_modules` | being in a PAM module directory (only the system packages) |

## System Configuration

The system packages live in the `system` directory, which has its own dotter configuration. They are deployed from a separate clone owned by root, so `/etc` never links into a user's home directory.
Their packages work like the user packages, except that every file is deployed to the same path under `/`.

```
GitHub                       origin
  |  clone as user
~/.../configuration          for editing
  |  pull as root
/.../configuration           what /etc actually links to
```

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
- back up XDG_DATA_HOME to oak?
- Bitwarden: unlock with only a fingerprint after the app starts (Linux requires the master password or PIN first)
- find a nice serif/math font that isn't just the typst default
- fix whatever is going on the the btop config
- kitten ssh copies kitty's own terminfo to other machines, which cannot clear the scrollback
- look over fastfetch (it also prints the C locale)
- picard (with chromaprint)
- network manager with LU vpn and eduroam (passwords not committed)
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
- nicotine+
- reaper
- steam?
- tailscale?
- yetris?
- disallow processes from reading other processes memory (ptrace_scope=2, core dump disable)
- disc encryption?
- encrypted swap?

### Pre migration

- a package that set's the host name from local.toml or that warns if none is set
- a package that sets up a user `nelli` and warns if no password is set
- an audio package (PipeWire and WirePlumber, checked by their commands and units)
- browser extensions
- fstab validation?
- general browser setting
- hibernation?
- list of enabled services that are started by post-deploy (with a pre-deploy check that the units exist), currently enabled by hand:
    - system: `avahi-daemon` (with nss-mdns), `bluetooth`, `docker`, `fstrim.timer`, `joycond`, `NetworkManager`, `systemd-oomd`, `systemd-resolved`, `systemd-timesyncd`, `tailscaled` and `waydroid-container`
    - user: `autoclickerd`, `batsignal`, `darkman`, `pipewire`, `pipewire-pulse`, `wireplumber` and `xdg-user-dirs`
- makepkg config
- `nsswitch.conf` with `mdns_minimal` (currently edited by hand)
- reflector config (Arch)
- sudo configuration
- the root user's configuration (another clone?)

### Theme

- the big theme refactor (json & jinja)

- discord (vesktop)
- GRUB
- KDE apps
    - kdeconnect
    - kdenlive
    - ksudoku
    - kwalletmanager
- prismlauncher
- audacity

- better nu prompt character
- fix JS/TS doc comments in zed

blocked on the big theme refactor:
- delta: diff backgrounds (`plus-style`, `minus-style` and their `emph` variants) from tints
- zed: `created` and `deleted` backgrounds from tints (currently invisible in dark mode)
- zed & textadept: strong yellow tint for search results

### Key-Bindings

- bash line editor?
- kitty: `ctrl+c` copies the entire prompt if nothing is selected (probably needs shell integration or readline)
- moor (or other page) key-binds

### Potential Additions

- `/etc/skel`
- `/etc/systemd/system/<unit>.d` overrides
- a login manager
- modprobe config
- quickshell
- switch shell
- switch to LibreWolf
- sysctl config
- zram

## External Content

### Wallpapers

All wallpapers are taken from the [Rosé Pine Wallpaper repository](https://github.com/rose-pine/wallpapers) and are not licensed from here.

### Textadept LSP module

The LSP module in `textadept/configuration/textadept/modules/lsp/` is copied unmodified from the [Textadept 13.0 modules release](https://github.com/orbitalquark/textadept/releases/tag/textadept_13.0) and is not licensed from here.
