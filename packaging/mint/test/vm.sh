#!/usr/bin/env bash
# Test the committed version in a throwaway Linux Mint VM, before anything is
# published: the one-line install on a clean Mint, a login through LightDM, the
# checks, `omarchy update` to a mock release, then Cinnamon again and uninstalling.
#
#   vm.sh                             Against $OU_VM_WORK/mint.qcow2, from image.sh
#   PLUGIN_URLS=urls.txt vm.sh        Also install these plugins (one git URL a line)
#   KEEP=1 vm.sh                      Leave the VM running
#
# On a machine that has to stay cool or responsive, cap it:
#   systemd-run --user -p CPUQuota=85% -p WorkingDirectory=$PWD packaging/mint/test/vm.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
WORK="${OU_VM_WORK:-$HOME/vms/omarchy-mint-ci}"
NAME="${NAME:-test}"
port="${PORT:-2251}"
run="$WORK/$NAME"
server_port=$((port + 100))
url="http://10.0.2.2:$server_port/omarchy-ubuntu"   # release-server.py's only path
version="$(git -C "$ROOT" show HEAD:VERSION)"
upstream="$(git -C "$ROOT" show HEAD:packaging/ubuntu/UPSTREAM)"
dist="$ROOT/packaging/ubuntu/dist"

say() { echo "[$(date +%T)] $*"; }
vm() { ssh -i "$WORK/id_ed25519" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR \
  -o ConnectTimeout=5 -o ServerAliveInterval=15 -p "$port" omarchy@127.0.0.1 "$@"; }
omarchy() { vm "export OMARCHY_PATH=/usr/share/omarchy OMARCHY_RELEASE_REPO=$url OMARCHY_PACKAGES_REPO=$url XDG_RUNTIME_DIR=/run/user/\$(id -u) HYPRLAND_INSTANCE_SIGNATURE=\$(ls -t /run/user/\$(id -u)/hypr 2>/dev/null | head -1) WAYLAND_DISPLAY=wayland-1 PATH=/usr/share/omarchy/bin:/usr/local/bin:\$PATH; $*"; }
wait_for() { local tries=$1; shift; for _ in $(seq "$tries"); do "$@" &>/dev/null && return; sleep 1; done; return 1; }
screenshot() { echo "screendump $run/$1.ppm" | socat - UNIX-CONNECT:"$run/monitor" >/dev/null; }
type_password() { for key in $(sed 's/./& /g' <<<"$1") ret; do echo "sendkey $key"; sleep 0.2; done | socat - UNIX-CONNECT:"$run/monitor" >/dev/null; sleep 5; }
failed=0
expect() {
  local what=$1 want=$2 got; shift 2
  got=$(omarchy "$*" 2>&1) || true
  # shellcheck disable=SC2053
  if [[ $got == $want ]]; then say "ok: $what"; else say "FAIL: $what: wanted '$want', got '${got:0:400}'"; failed=1; fi
}
cleanup() {
  if [[ ${KEEP:-0} == 1 ]]; then say "VM left running: ssh -i $WORK/id_ed25519 -p $port omarchy@127.0.0.1"; wait; fi
  [[ -z ${server:-} ]] || kill "$server" 2>/dev/null || true
  [[ ! -f $run/vm.pid ]] || kill "$(<"$run/vm.pid")" 2>/dev/null || true
}
trap cleanup EXIT
# Log in as LightDM does for a user who picks this session on the login screen.
login() {
  vm "printf '[Seat:*]\nautologin-user=omarchy\nautologin-session=$1\n' | sudo tee /etc/lightdm/lightdm.conf.d/99-test.conf >/dev/null
      sudo systemctl restart lightdm"
}

# The packages come from Omarchy for Ubuntu's release: fetch the bundle once.
read -r sha asset <"$ROOT/packaging/ubuntu/release.sha256"
mkdir -p "$dist" "$run"
packages="${asset#omarchy-ubuntu-debs-}"
[[ -f $dist/$asset ]] || curl -fL --retry 3 -o "$dist/$asset" "https://github.com/ccoussa717/omarchy-ubuntu/releases/download/${packages%-amd64.tar.gz}/$asset"
echo "$sha  $dist/$asset" | sha256sum --check --quiet

rm -rf "$run/repo.git" "$run/mock" "$run/disk.qcow2"
git clone -q --bare "$ROOT" "$run/repo.git"
git -C "$run/repo.git" tag -l 'v*' | xargs -r git -C "$run/repo.git" tag -d >/dev/null
git -C "$run/repo.git" branch -qf mint "$(git -C "$ROOT" rev-parse HEAD)"
git -C "$run/repo.git" branch -qf ubuntu mint   # the branch release-server.py serves files from
git -C "$run/repo.git" tag "v$version" mint
python3 "$ROOT/packaging/ubuntu/test/release-server.py" "$server_port" "$run/repo.git" "$dist" &
server=$!

qemu-img create -q -f qcow2 -F qcow2 -b "$WORK/mint.qcow2" "$run/disk.qcow2" 60G
qemu-system-x86_64 -name "om-$NAME" -enable-kvm -cpu host -smp 8 -m 8192 -machine q35,accel=kvm \
  -drive file="$run/disk.qcow2",if=virtio,format=qcow2,cache=unsafe \
  -netdev user,id=net0,hostfwd=tcp:127.0.0.1:"$port"-:22 -device virtio-net-pci,netdev=net0 \
  -device virtio-vga,xres=1920,yres=1080 -device virtio-tablet-pci -display none \
  -monitor unix:"$run/monitor",server,nowait -serial file:"$run/console.log" -pidfile "$run/vm.pid" -daemonize
wait_for 300 vm true || { say "FAIL: the VM did not start"; exit 1; }

# Other systems must be refused before anything changes.
git -C "$ROOT" archive HEAD | vm 'mkdir -p /tmp/refuse && tar xf - -C /tmp/refuse'
expect "refuses Mint 22, LMDE and Ubuntu" "refused refused refused " 'for os in "ID=linuxmint VERSION_ID=22.3 UBUNTU_CODENAME=noble" "ID=linuxmint VERSION_ID=7 DEBIAN_CODENAME=trixie" "ID=ubuntu VERSION_ID=26.04 UBUNTU_CODENAME=resolute"; do
  tr " " "\n" <<<"$os" >/tmp/os-release; sudo mount --bind /tmp/os-release /etc/os-release
  if /tmp/refuse/install/ubuntu/install.sh 2>&1 | grep -q "needs Linux Mint 27"; then printf "refused "; else printf "ACCEPTED "; fi
  sudo umount /etc/os-release; done'

# What Cinnamon and Omarchy share in the home folder, as Cinnamon set it up.
home="(cd; ls -d */; cat .config/user-dirs.dirs .config/gtk-3.0/bookmarks; ls -d .XCompose .claude .codex .agents; ls .local/share/keyrings
  xdg-mime query default x-scheme-handler/https; gsettings get org.gnome.desktop.wm.preferences button-layout) 2>/dev/null"
login cinnamon
wait_for 90 vm 'pgrep -u omarchy -x cinnamon && test -d ~/Desktop' || { say "FAIL: Cinnamon did not start"; exit 1; }
sleep 5
omarchy "$home" >"$run/home-before"

say "installing $version with the one-line installer"
vm "sudo sh -c 'dpkg-query -W >/root/packages-before; systemctl list-unit-files --state=enabled --no-legend >/root/units-before; find /boot /etc/default/grub /etc/ssh /etc/lightdm /etc/initramfs-tools -type f | sort | xargs md5sum >/root/files-before'"
vm "curl -fsSL $url/raw/install/mint/boot.sh | OMARCHY_MINT_GIT_URL=$url OMARCHY_PACKAGES_REPO=$url bash" >"$run/install.log" 2>&1 ||
  { say "FAIL: installer"; tail -15 "$run/install.log"; exit 1; }

expect "boot, SSH and login screen files unchanged" "" "sudo md5sum --quiet -c /root/files-before 2>&1"
expect "no package removed" "" "export LC_ALL=C; comm -23 <(sudo cut -f1 /root/packages-before | sort) <(dpkg-query -W | cut -f1 | sort)"
expect "no service disabled" "" "export LC_ALL=C; comm -23 <(sudo awk '{print \$1}' /root/units-before | sort) <(systemctl list-unit-files --state=enabled --no-legend | awk '{print \$1}' | sort)"

say "logging in to Omarchy through LightDM"
login omarchy
if ! wait_for 120 omarchy 'omarchy-plugin-list --json | jq -e length'; then
  screenshot failed
  say "FAIL: the desktop did not start"; vm 'journalctl -b --no-pager -t omarchy-session | tail -20; sudo tail -20 /var/log/lightdm/lightdm.log'; exit 1
fi
expect "version" "${upstream#v} (Mint port $version)" omarchy version
expect "packages match packages.tsv" "" "$(awk -F'\t' '!/^#/ { printf "[[ $(dpkg-query -W -f=\"\\${Version}\" %s) == \"%s-%s\" ]] || echo %s; ", $1, $2, $3, $1 }' "$ROOT/packaging/ubuntu/scripts/packages.tsv")"
expect "no Omarchy file fails to load" "" "quickshell log -p /usr/share/omarchy/shell --newest 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | grep -E 'file:///usr/share/omarchy.*(Expected token|Unexpected token|not installed|unavailable|not a type)'"
expect "no migrations left, none from Arch" "" "omarchy-migrate --pending; ls ~/.local/state/omarchy/migrations | grep -vxF -f <(ls /usr/share/omarchy/migrations-ubuntu)"
expect "up to date" "Omarchy is up to date" omarchy-update-available
expect "pacman translator" "jq *" pacman -Q jq
# Omarchy's menus install by Arch name. Mint has no snaps, and names Ubuntu only has as one.
mapped="cut -f2 /usr/share/omarchy/packaging/ubuntu/pkg-map.tsv | tr ' ' '\n' | grep -vE '^(#|SKIP$|tailscale$|ubuntu_pkgs|$)' | grep -vxF -f <(cut -f1 /usr/share/omarchy/packaging/ubuntu/extras.tsv) | sort -u"
expect "every mapped package exists on Mint" "" "$mapped | xargs apt-cache show 2>&1 >/dev/null | grep '^[EN]:'; $mapped | xargs apt-cache depends 2>/dev/null | grep 'Depends: snapd$'"
expect "sshd untouched" "active" systemctl is-active ssh
expect "login screen lists Omarchy, not plain Hyprland" "cinnamon-wayland.desktop omarchy.desktop" "ls /usr/share/wayland-sessions | xargs"
expect "every package resolves" "" "sudo apt-get check 2>&1 | grep -iE '^E:|unmet'"
expect "first login finished" "ok active" "for _ in {1..30}; do omarchy-done check first-run-user && break; sleep 1; done; omarchy-done check first-run-user && echo ok \$(systemctl --user is-active omarchy-sleep-lock)"
expect "home folder as Cinnamon left it" "$(<"$run/home-before")" "$home"
sleep 8; screenshot omarchy
expect "changing the theme" "0" "omarchy-theme-set catppuccin >/dev/null 2>&1; echo \$?"
expect "terminals accept the theme" "" "foot --check-config 2>&1; ghostty +validate-config 2>&1; grep -q theme ~/.config/btop/themes/current.theme || echo btop"
expect "no theme step failed" "" "grep -iE 'fail|not found|no such' ~/.local/state/omarchy/theme-set.log"

locked="omarchy-hyprland-session-locked && echo locked || echo unlocked"
omarchy omarchy-system-lock; sleep 3
expect "the screen locks" locked "$locked"
type_password wrong
expect "a wrong password does not unlock it" locked "$locked"
type_password omarchy
expect "the right password does" unlocked "$locked"

next="${version%.*}.$(( ${version##*.} + 1 ))"
say "publishing a mock $next and running omarchy update"
git clone -q --branch mint "$run/repo.git" "$run/mock"
echo "$next" >"$run/mock/VERSION"
git -C "$run/mock" -c user.name=t -c user.email=t@example.com commit -qam "Mock $next"
git -C "$run/mock" tag "v$next"
git -C "$run/mock" push -q origin mint "v$next"
expect "update offered" "omarchy-mint $version -> $next" omarchy-update-available
omarchy 'omarchy update -y' >"$run/update.log" 2>&1 || { say "FAIL: omarchy update"; tail -15 "$run/update.log"; failed=1; }
expect "updated" "${upstream#v} (Mint port $next)" omarchy version
expect "up to date after updating" "Omarchy is up to date" omarchy-update-available
if grep -q "Downloading prebuilt" "$run/update.log"; then say "FAIL: downloaded packages that were already installed"; failed=1; else say "ok: unchanged packages not downloaded again"; fi

if [[ -n ${PLUGIN_URLS:-} ]]; then
  say "plugins"
  vm 'sudo apt-get install -y -qq qt6-declarative-dev-tools >/dev/null 2>&1; cat >plugins.sh' <"$ROOT/packaging/ubuntu/test/plugins.sh"
  vm 'bash plugins.sh' <"$PLUGIN_URLS" 2>&1 || failed=1
fi

say "logging out from Omarchy's menu, then in to Cinnamon"
omarchy omarchy-system logout || true
if wait_for 20 vm '! pgrep -x Hyprland'; then say "ok: Log Out ends the session"; else say "FAIL: Log Out does nothing"; failed=1; fi
login cinnamon
if wait_for 90 vm 'pgrep -u omarchy -x cinnamon'; then say "ok: Cinnamon still starts"; else say "FAIL: Cinnamon does not start"; failed=1; fi
sleep 12; screenshot cinnamon
# This ssh connection keeps the user's systemd and D-Bus running between the two sessions.
expect "Omarchy's environment does not reach Cinnamon" "" "systemctl --user show-environment | grep -E '^(HYPR|WAYLAND_DISPLAY|OZONE|QT_QPA|MOZ_ENABLE_WAYLAND|OMARCHY)'"
expect "nothing of Omarchy keeps running in Cinnamon" "" "ps -u omarchy -o args= | grep -E '^[^ ]*(Hyprland|quickshell|owed|folio|xdg-desktop-portal-hyprland)( |$)|omarchy-system-[s]leep'"

say "uninstalling"
vm '~/.local/share/omarchy-mint/install/ubuntu/uninstall.sh --purge-packages' >"$run/uninstall.log" 2>&1 || { say "FAIL: uninstall"; tail -5 "$run/uninstall.log"; failed=1; }
expect "nothing of Omarchy left" "" "ls -d /usr/share/omarchy* /etc/pam.d/omarchy* /usr/local/bin/{omarchy*,pacman} /usr/share/wayland-sessions/{omarchy,hypr}* /usr/share/slick-greeter/badges/omarchy.svg 2>/dev/null; dpkg-divert --list | grep omarchy; dpkg-query -W -f '\${db:Status-Abbrev} \${Package}\n' hyprland quickshell folio 2>/dev/null | grep ^ii"
expect "Mint's own packages all still there" "" "export LC_ALL=C; comm -23 <(sudo cut -f1 /root/packages-before | sort) <(dpkg-query -W | cut -f1 | sort)"

if (( failed )); then say "FAILED"; else say "PASSED"; fi
exit $failed
