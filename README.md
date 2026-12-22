# Omarchy for Linux Mint 27

**Version 0.1.0**, based on Omarchy 4.6.1 · [Changelog](CHANGELOG.md) · [Releases](https://github.com/ccoussa717/omarchy-mint/releases)

This is [Omarchy Quattro](https://github.com/omacom/omarchy) running on Linux Mint 27: the Hyprland desktop, the bar, dock and menu, all 24 themes, the `omarchy` command, and Omarchy's own apps. It installs next to Cinnamon as a second desktop you pick on the login screen.

It is built on [Omarchy for Ubuntu](https://github.com/ccoussa717/omarchy-ubuntu) and uses its packages, because Mint 27 is itself built on Ubuntu 26.04.

![Omarchy on Linux Mint 27](docs/mint/screenshots/desktop.png)

## Install

You need Linux Mint 27 on a 64-bit Intel or AMD computer.

```bash
curl -fsSL https://raw.githubusercontent.com/ccoussa717/omarchy-mint/mint/install/mint/boot.sh | bash
```

To read it first, see [`install/mint/boot.sh`](install/mint/boot.sh) and [`install/ubuntu/install.sh`](install/ubuntu/install.sh). Or clone and run it yourself:

```bash
git clone --depth=1 --branch mint https://github.com/ccoussa717/omarchy-mint.git
cd omarchy-mint
./install/ubuntu/install.sh
```

The installer downloads one bundle of 32 `.deb` packages from Omarchy for Ubuntu's release and checks it against the checksum in this repository. To build them yourself in Docker, run `./packaging/ubuntu/scripts/build-all.sh` before `install.sh`.

Linux Mint 22 and older, and LMDE, have older libraries that Omarchy cannot run on. The installer stops there without changing anything. [Upgrade to Mint 27](https://linuxmint-user-guide.readthedocs.io/en/latest/upgrade-to-mint-27.html) first.

## Log in

1. Log out.
2. On the login screen, click the session icon beside your name and choose **Omarchy**.
3. Log in. To go back, log out and choose **Cinnamon** the same way.

## Update

```bash
omarchy update
```

This updates your Linux Mint packages and installs the newest release of this port. An icon appears in the bar when a release is out. It never reboots the computer; it tells you when a restart or new login is needed.

`omarchy version` shows both versions, for example `4.6.1 (Mint port 0.1.0)`.

## Plugins

Plugins from [plugins.omarchy.org](https://plugins.omarchy.org) install the usual way:

```bash
omarchy plugin add https://github.com/28allday/Quattrolitaire --enable
```

Plugins that install what they need with `pacman` get the matching packages through `apt`. A plugin that builds from the AUR, or needs Arch itself, will not work. Plugins run unsandboxed code by their authors, so add only those you trust.

## What it leaves alone

- The bootloader, EFI, `initramfs` and disk encryption. Omarchy's commands for those do nothing here.
- The SSH server and Tailscale.
- Cinnamon, MATE or Xfce, their settings, and Mint's login screen.
- An existing `~/.config/hypr/hyprland.conf`. If you have one, Omarchy uses `~/.config/omarchy-hypr/hyprland.lua` instead.

## Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `Super + Space` | Omarchy menu |
| `Super + Return` | Terminal |
| `Super + K` | All keybindings |
| `Super + Ctrl + T` | Themes |
| `Super + Ctrl + W` | Backgrounds |
| `Super + Esc` | Lock, log out, restart, shut down |

The full Omarchy manual is in [`manual/`](manual/01-welcome-to-omarchy.md).

## Uninstall

```bash
~/.local/share/omarchy-mint/install/ubuntu/uninstall.sh                    # the desktop
~/.local/share/omarchy-mint/install/ubuntu/uninstall.sh --purge-packages   # and its packages
```

## Credits

An independent port of [Omarchy](https://omarchy.org) by DHH and the [omacom/omarchy](https://github.com/omacom/omarchy) contributors. Not affiliated with Omarchy or Linux Mint. [Maintaining](docs/mint/maintaining.md) describes how it stays current. Released under the [MIT License](LICENSE).
