#!/usr/bin/env bash
set -euo pipefail

echo "==> Removing Omarchy Mint session & system tree (leaving Cinnamon/SSH untouched)..."
sudo rm -f \
  /usr/share/wayland-sessions/omarchy.desktop \
  /usr/local/bin/omarchy-session \
  /usr/local/bin/omarchy \
  /etc/fonts/conf.d/50-omarchy.conf \
  /usr/share/fontconfig/conf.avail/50-omarchy.conf \
  /usr/share/fonts/omarchy/omarchy.ttf \
  /usr/share/pixmaps/omarchy.png \
  /etc/pam.d/omarchy-lock-password \
  /etc/pam.d/omarchy-lock-fingerprint \
  /usr/share/slick-greeter/badges/omarchy.svg \
  /usr/share/icons/hicolor/256x256/apps/omarchy.png
if grep -q "Omarchy Ubuntu: pacman-to-apt" /usr/local/bin/pacman 2>/dev/null; then
  sudo rm -f /usr/local/bin/pacman
fi
for session in hyprland hyprland-uwsm; do
  if dpkg-divert --list "/usr/share/wayland-sessions/$session.desktop" | grep -q omarchy-hidden-sessions; then
    sudo dpkg-divert --quiet --local --rename --remove "/usr/share/wayland-sessions/$session.desktop"
  fi
done
sudo rm -rf /usr/share/omarchy /usr/share/omarchy-hidden-sessions /usr/share/fonts/omarchy
sudo fc-cache -f >/dev/null 2>&1 || true

if [[ "${1:-}" == "--purge-packages" ]]; then
  sudo apt-get remove -y \
    omarchy-hyprland-titlebars hyprland hyprland-guiutils aquamarine hyprutils hyprgraphics \
    hyprlang hyprcursor hyprwire hyprtoolkit hyprland-protocols hyprwayland-scanner \
    xdg-desktop-portal-hyprland hyprpicker hyprsunset quickshell \
    folio hype monologue disktree omawrite omaview omacalc omasnap owe qtengine \
    ttfx omarchy-screensaver omarchy-local-ai ttf-jetbrains-mono-nerd-basic \
    omarchy-themes-backgrounds omarchy-themes-intros omarchy-themes-loops || true
fi

echo "Done! Your other desktop sessions and SSH access remain intact."
