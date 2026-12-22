# Changelog

Omarchy for Linux Mint has its own version numbers. Each entry names the
[Omarchy release](https://github.com/omacom/omarchy/releases) it is built on.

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
