# Omarchy for Linux Mint 27

**Version 0.2.1 Beta**, based on Omarchy 4.6.3 · [Changelog](CHANGELOG.md) · [Releases](https://github.com/ccoussa717/omarchy-mint/releases)

> **An open-source port of [Omarchy Quattro](https://github.com/omacom/omarchy) (`v4.6.3`) to Linux Mint 27, installed next to Cinnamon.**

This repository brings the **Omarchy Quattro** desktop to **Linux Mint 27**: Hyprland, Quickshell, the 3D Theme Carousel with all 24 themes, the top bar, dock and menu, the `omarchy` command, and Omarchy's own apps. Mint 27 is built on Ubuntu 26.04, so this port builds on [Omarchy for Ubuntu](https://github.com/ccoussa717/omarchy-ubuntu) and uses its **33 prebuilt `.deb` packages**.

> **This is a beta.** It is tested on the Cinnamon edition in a virtual machine. Real graphics cards, the MATE and Xfce editions, fingerprint readers and Bluetooth pairing are untested. Please [report what breaks](https://github.com/ccoussa717/omarchy-mint/issues).

---

## Screenshots (Linux Mint 27)

| Desktop, Top Bar & Dock | Native Omarchy Menu |
| :---: | :---: |
| ![Omarchy Quattro Desktop on Linux Mint 27](docs/mint/screenshots/desktop.png) | ![Omarchy Menu on Linux Mint 27](docs/mint/screenshots/menu.png) |

| 3D Theme Carousel (24 Themes + Live Loops) | `disktree`, `Hype` & `Monologue` Live |
| :---: | :---: |
| ![Omarchy 3D Theme Carousel](docs/mint/screenshots/theme-carousel.png) | ![disktree, Hype, and Monologue on Linux Mint 27](docs/mint/screenshots/apps.png) |

| Terminal & `btop`, Following the Theme | `omarchy version` on Linux Mint 27 |
| :---: | :---: |
| ![Terminal with fastfetch and btop on Linux Mint 27](docs/mint/screenshots/terminal.png) | ![omarchy version and fastfetch showing Linux Mint 27](docs/mint/screenshots/version.png) |

---

## Quick Install (Linux Mint 27, `amd64`)

Linux Mint 22 and older, and LMDE, have older libraries that Omarchy cannot run on. The installer stops there without changing anything. [Upgrade to Mint 27](https://linuxmint-user-guide.readthedocs.io/en/latest/upgrade-to-mint-27.html) first.

### Option 1: One-Line `curl` Installer (Fastest)
Clones this repository to `~/.local/share/omarchy-mint`, downloads the 33 prebuilt `.deb` packages, installs everything, and adds **Omarchy** to the login screen:

```bash
curl -fsSL https://raw.githubusercontent.com/ccoussa717/omarchy-mint/mint/install/mint/boot.sh | bash
```

> Prefer inspecting the script first? View [`install/mint/boot.sh`](install/mint/boot.sh) and [`install/ubuntu/install.sh`](install/ubuntu/install.sh).

### Option 2: Clone & Run the Installer Yourself
```bash
git clone --depth=1 --branch mint https://github.com/ccoussa717/omarchy-mint.git
cd omarchy-mint
./install/ubuntu/install.sh
```
The installer downloads the `.deb` bundle from [Omarchy for Ubuntu's releases](https://github.com/ccoussa717/omarchy-ubuntu/releases) and checks it against the SHA256 digest in [`packaging/ubuntu/release.sha256`](packaging/ubuntu/release.sha256) before unpacking it.

### Option 3: Build All 33 `.deb` Packages From Source (Docker)
```bash
git clone --branch mint https://github.com/ccoussa717/omarchy-mint.git
cd omarchy-mint
./packaging/ubuntu/scripts/build-all.sh
./install/ubuntu/install.sh
```
Or pass `OMARCHY_MINT_BUILD_FROM_SOURCE=1` to the one-line installer.

---

## Logging Into Omarchy

After installation finishes:
1. Log out of your current desktop session.
2. On the login screen, click the session icon beside your name and choose **Omarchy**.
3. Log in. To go back, log out and choose **Cinnamon** the same way.

---

## Updating

```bash
omarchy update
```

This updates your Linux Mint packages and installs the newest release of this port. An update icon appears in the bar when a release is out. Updating never reboots the machine; it tells you when a restart or a new login is needed.

**On 0.1.0 with Arch's own `pacman` installed?** Run the one-line installer above once. 0.1.0 cannot update itself on such a machine.

**`Unknown Omarchy command` over SSH or in Cinnamon?** That is 0.2.0 or older. Run `omarchy update` inside Omarchy, or the one-line installer above, once.

`omarchy version` shows the Omarchy version and the version of this port, for example `4.6.3 (Mint port 0.2.1)`.

---

## Plugins

Plugins from [plugins.omarchy.org](https://plugins.omarchy.org) install the same way as on Arch:

```bash
omarchy plugin add https://github.com/28allday/Quattrolitaire --enable
```

- Mint's Qt (6.10) reserves a few names that newer Qt allows. Plugins that use them are adapted as they are installed, and still update normally.
- Plugins and their setup scripts call `pacman`. A small translator at `/usr/local/bin/pacman` turns the common forms into `apt`, using the [package map](packaging/ubuntu/pkg-map.tsv).
- Some plugins need a program Mint does not package. `omarchy pkg add gliff`, `hey-cli` and `plex-media-server` work. A plugin that builds from the AUR, or needs Arch itself, will not.

Plugins run unsandboxed code by their authors, so add only those you trust.

---

## Safety & Side-by-Side Guarantees

**Omarchy for Linux Mint** is a second desktop, not a new operating system:

- **Never enables LUKS full-disk encryption.**
- **Never modifies GRUB, EFI, or `initramfs`.** Omarchy's commands for those do nothing here.
- **Never disables `sshd` or `tailscaled`.**
- **Leaves Cinnamon and Mint's login screen in place**, along with your folders, bookmarks, default browser and keyring.
- **Leaves an existing `~/.config/hypr/hyprland.conf` alone.** If you have one, Omarchy uses `~/.config/omarchy-hypr/hyprland.lua` instead.

---

## What's Included (33 Prebuilt `.deb` Packages)

These are the packages of [Omarchy for Ubuntu](https://github.com/ccoussa717/omarchy-ubuntu), unchanged.

### Core Quattro Wayland & Shell Stack (16 `.deb`s)
| Package | Version | Notes |
| :--- | :--- | :--- |
| `hyprland` | `0.57.2` | Built with Lua config engine + all upstream Omarchy patches |
| `aquamarine` | `0.16.0` | Rendering backend with all Omarchy DRM/GBM/splash patches |
| `quickshell` | `0.3.2.r7.g2b4501a` | Powers Omarchy's top bar, dock, menu, OSD, notifications & 3D Theme Carousel (Qt 6.10.2) |
| `omarchy-hyprland-titlebars` | `0.7.4` | Native Omarchy Hyprland titlebar plugin |
| `xdg-desktop-portal-hyprland` | `1.5.0` | Screenshare & portal backend matched to Hyprland `0.57.2` |
| `hyprland-guiutils` | `0.2.2` | Hyprland's own dialogs, such as "app not responding" |
| `hyprtoolkit`, `hyprpicker`, `hyprsunset`, `hyprutils`, `hyprgraphics`, `hyprlang`, `hyprcursor`, `hyprwire`, `hyprland-protocols`, `hyprwayland-scanner` | Quattro `v4.6.3` | Full matched Hyprland ecosystem libraries & tools |

### Native Companion Apps, Fonts & Themes (17 `.deb`s)
| Package | Version | Purpose |
| :--- | :--- | :--- |
| **`folio`** | `0.8.7` | Omarchy native Qt6 file manager & FileChooser portal (`Super + Shift + F`) |
| **`hype`** | `0.7.1` | Markdown-native slide deck builder & presenter (`hype open`) |
| **`monologue`** | `0.4.1` | Native webcam & audio recorder |
| **`disktree`** | `0.11.0` | Fast visual disk-usage treemap utility |
| **`omawrite`**, **`omaview`**, **`omacalc`**, **`omasnap`** | Quattro `v4.6.3` | Omarchy writer, image viewer, calculator & screenshot suite |
| **`owe`** (`0.2.21`), **`qtengine`** (`0.2.4`), **`ttfx`** (`0.5.1`) | Quattro `v4.6.3` | Wallpaper engine, Qt theming engine & terminal text effects |
| **`omarchy-local-ai`** (`0.25.0`), **`omarchy-screensaver`** (`1.3.1`) | Quattro `v4.6.3` | Local AI integration & screensaver |
| **`ttf-jetbrains-mono-nerd-basic`** | `3.5.1` | JetBrainsMono Nerd Font glyphs + `omarchy.ttf` + `50-omarchy.conf` |
| **`omarchy-themes-backgrounds`**, **`omarchy-themes-intros`**, **`omarchy-themes-loops`** | `2026.12` | Complete 24-theme media library (stills, intro videos & live wallpaper loops) |

### Mint-Native Package Abstraction
- `bin/omarchy-pkg-*` and Quickshell's `MenuModel.js` natively use **`apt` / `dpkg-query`** with an Arch → Mint mapping table ([`packaging/ubuntu/pkg-map.tsv`](packaging/ubuntu/pkg-map.tsv)).
- New Omarchy releases arrive through Omarchy for Ubuntu, and changes to upstream files are kept few and small. [Maintaining](docs/mint/maintaining.md) describes how.

---

## Essential Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `Super + Space` (or click top-left Omarchy logo) | Open Omarchy Menu |
| `Super + Ctrl + T` (or `Super + Shift + Ctrl + Space`) | Open **3D Theme Carousel** (`omarchy-theme-switcher`) |
| `Super + Ctrl + W` (or `Super + Ctrl + Space`) | Open **Wallpaper / Background Carousel** |
| `Super + K` | Searchable Keybindings Cheat Sheet |
| `Super + Return` | Open Terminal |
| `Super + Esc` | System / Power Menu |

---

## Uninstalling

Remove the Omarchy session, fonts, and `/usr/share/omarchy` (leaves Cinnamon, other Hyprland configs, and SSH untouched):
```bash
~/.local/share/omarchy-mint/install/ubuntu/uninstall.sh
```

To also uninstall all 33 Omarchy `.deb` packages:
```bash
~/.local/share/omarchy-mint/install/ubuntu/uninstall.sh --purge-packages
```

---

## Upstream Omarchy Manual & Credits

This project is an independent Linux Mint port of [**Omarchy**](https://omarchy.org) by DHH and the [omacom/omarchy](https://github.com/omacom/omarchy) contributors (based on `v4.6.3`). It is not affiliated with Omarchy or Linux Mint.

The full upstream Omarchy Manual is included in [`manual/`](manual/):
- [Welcome to Omarchy!](manual/01-welcome-to-omarchy.md)
- [Getting Started](manual/02-getting-started.md) · [Navigation](manual/04-navigation.md) · [The Top Bar](manual/05-the-top-bar.md) · [Themes](manual/06-themes.md) · [Hotkeys](manual/07-hotkeys.md)
- [Omarchy CLI](manual/14-omarchy-cli.md) · [AI](manual/17-ai.md) · [Shell Plugins](manual/32-shell-plugins.md) · [Making Your Own Theme](manual/43-making-your-own-theme.md)

## License

Released under the [MIT License](LICENSE).
