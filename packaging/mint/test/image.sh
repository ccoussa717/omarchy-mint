#!/usr/bin/env bash
# Install Linux Mint from its ISO into a disk image for vm.sh, unattended.
#
#   image.sh ISO     Writes $OU_VM_WORK/mint.qcow2 and the ssh key for it
#
# Check the ISO against Mint's signed sha256sum.txt first. On a machine that has
# to stay cool or responsive, cap it: systemd-run --user -p CPUQuota=85% ...
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="${OU_VM_WORK:-$HOME/vms/omarchy-mint-ci}"
iso="$(realpath "${1:?the Linux Mint ISO}")"
mkdir -p "$WORK/live/cd"
cd "$WORK"

[[ -f id_ed25519 ]] || ssh-keygen -q -t ed25519 -N '' -C omarchy-mint-test -f id_ed25519
cp "$HERE/install-mint.py" id_ed25519.pub live/cd/
xorriso -as mkisofs -quiet -V MINTAUTO -J -r -o live/auto.iso live/cd
xorriso -osirrox on -indev "$iso" -extract /casper/vmlinuz live/vmlinuz -extract /casper/initrd.lz live/initrd.lz 2>/dev/null

unit=$(base64 -w0 <<'UNIT'
[Unit]
Wants=network-online.target
After=network-online.target multi-user.target
[Service]
Type=oneshot
Environment=HOME=/root LC_ALL=C.UTF-8
StandardOutput=journal+console
StandardError=journal+console
ExecStart=/bin/sh -c 'mkdir -p /run/auto && mount -o ro /dev/disk/by-label/MINTAUTO /run/auto && python3 -u /run/auto/install-mint.py /run/auto/id_ed25519.pub'
ExecStopPost=/usr/bin/systemctl poweroff --no-block
UNIT
)

rm -f mint.partial.qcow2
qemu-img create -q -f qcow2 mint.partial.qcow2 60G
qemu-system-x86_64 -name mint-install -enable-kvm -cpu host -smp 4 -m 6144 -machine q35,accel=kvm \
  -kernel live/vmlinuz -initrd live/initrd.lz \
  -append "boot=casper noprompt username=mint hostname=mint console=ttyS0 systemd.wants=mint-auto.service systemd.mask=lightdm.service" \
  -smbios "type=11,value=io.systemd.credential.binary:systemd.extra-unit.mint-auto.service=$unit" \
  -drive file="$iso",media=cdrom,readonly=on -drive file=live/auto.iso,media=cdrom,readonly=on \
  -drive file=mint.partial.qcow2,if=virtio,format=qcow2,discard=unmap,cache=unsafe \
  -netdev user,id=net0 -device virtio-net-pci,netdev=net0 \
  -display none -no-reboot -serial file:live/console.log
grep -aq "MINT-INSTALL COMPLETE" live/console.log || { echo "Install failed, see $WORK/live/console.log" >&2; exit 1; }
mv -f mint.partial.qcow2 mint.qcow2
chmod a-w mint.qcow2
echo "Wrote $WORK/mint.qcow2"
