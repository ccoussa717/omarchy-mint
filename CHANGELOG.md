# Changelog

Omarchy for Linux Mint has its own version numbers. Each entry names the
[Omarchy release](https://github.com/omacom/omarchy/releases) it is built on.

## 0.2.1 Beta (2027-01-01)

Based on Omarchy 4.6.3, from [Omarchy for Ubuntu](https://github.com/ccoussa717/omarchy-ubuntu) 0.3.2.

### Fixed

- `omarchy update` and the other `omarchy` commands work over SSH and from Cinnamon.
  They answered `Unknown Omarchy command` anywhere outside Omarchy's own session. To
  get this version, run `omarchy update` inside Omarchy, or the one-line installer
  from anywhere else.
- Shift + Caps Lock is the compose key, as in Omarchy. The rule it needs was missing.
  It applies in Omarchy only, not in Cinnamon.
- Logging out puts the power profile back to what it was. Omarchy picks one for the
  whole machine, so Cinnamon could be left in performance mode.

## 0.2.0 Beta (2026-12-28)

Based on Omarchy 4.6.3, from [Omarchy for Ubuntu](https://github.com/ccoussa717/omarchy-ubuntu) 0.3.0.

**Installed Arch's own `pacman`?** Then 0.1.0 cannot update itself. Run the one-line
installer from the README once.

This brings two Omarchy releases, mostly fixes: [4.6.2](https://github.com/omacom/omarchy/releases/tag/v4.6.2)
and [4.6.3](https://github.com/omacom/omarchy/releases/tag/v4.6.3). Much of them is for
Arch's kernel, boot and specific laptops, and does not apply here. These are the parts
you may notice on Mint:

### Changed

- The bar checks for updates once, not once per monitor. A check that fails, for
  example offline, no longer counts as being up to date.
- The audio panel names the port in use, such as headphones or line out.
- Wi-Fi sign-in pages open in their own browser window, also when more than one
  network is connected. Tailscale DNS pauses until you are signed in.
- The menu and the app grid in the dock no longer open over each other, and
  closing all windows also closes open panels.
- Touch and pen scroll the app launcher.

### Fixed

- Hyprland no longer shows two warnings at login: that `hyprland-guiutils` is not
  installed, and that it was started without `start-hyprland`. The first is now
  included. The second does not apply: this port starts Hyprland directly on purpose,
  so that you get the login screen back after a crash.
- Your theme stays. Every login and every update put Tokyo Night back.
- Update > Omarchy no longer fails when Arch's own `pacman` is installed, for
  example to build a package by hand.
- Installing Mint updates no longer freezes the screen for users in the `video`
  group, when the update restarts `seatd`. This takes effect at your next login. If
  it happens while you update to this version, let the update finish and restart.
- Hermes Desktop, installed from its makers, shows up in the app launcher.
- The power key no longer opens the system menu behind the lock screen.
- Minimizing a window leaves the pointer where it is.
- Notification buttons stay in place while you reach for them.
- The theme picker in the terminal applies the theme you pick, and removing the
  theme in use switches to another one first.
- Restarting the shell works over SSH and when the shell has frozen.
- A terminal or editor that fails to install no longer becomes the default.

## 0.1.0 Beta (2026-12-22)

Based on Omarchy 4.6.1, from [Omarchy for Ubuntu](https://github.com/ccoussa717/omarchy-ubuntu) 0.1.1.

First version, as a beta. Tested on the Cinnamon edition in a virtual machine. Real
graphics cards, the MATE and Xfce editions, fingerprint readers and Bluetooth pairing
are untested.

- Omarchy Quattro on Linux Mint 27, installed next to Cinnamon and started from
  Mint's login screen.
- `omarchy update` updates Linux Mint's packages and this port. It downloads
  Omarchy's own packages again only when they changed.
- Plugins from [plugins.omarchy.org](https://plugins.omarchy.org) work.
- The screen locks from the menu, when idle and before sleep, and opens with your Mint password.
- Log Out in the menu works, and leaves nothing behind that affects Cinnamon.
- The first login leaves your folders, bookmarks, default browser and keyring as they are.
- Terminals follow the theme, with the older `foot` that Mint has.
- Chromium installs from Mint's own package. Google Chrome, Edge and Brave are not in
  Mint's repositories, so Omarchy's menu cannot install them.
- The installer checks for Linux Mint 27 before it changes anything.
- The bootloader, disk encryption, SSH, Tailscale and Mint's login screen are
  left alone.
