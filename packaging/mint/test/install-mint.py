#!/usr/bin/python3
"""Install Linux Mint unattended, with Mint's own installer engine.

Runs as root in the live session, started by image.sh. It calls the same code
as the installer window, so the result is a normal Mint install. After it, the
installed system gets an ssh server and a passwordless sudo user for the tests.
"""
import os
import subprocess
import sys

sys.path.insert(0, "/usr/lib/live-installer")
import installer  # noqa: E402
import partitioning  # noqa: E402

DISK = "/dev/vda"
KEY = sys.argv[1]


class Window:
    """The one attribute partitioning.py reads from the installer window."""


setup = installer.Setup()
setup.is_mint = True
setup.language, setup.timezone = "en_US", "Etc/UTC"
setup.keyboard_model, setup.keyboard_layout, setup.keyboard_variant = "pc105", "us", ""
setup.real_name = setup.username = setup.hostname = "omarchy"
setup.password1 = setup.password2 = "omarchy"
setup.disk = setup.diskname = setup.target_disk = setup.grub_device = DISK
setup.automated, setup.luks, setup.swapfile = True, False, False
setup.gptonefi = os.path.exists("/sys/firmware/efi")

partitioning.installer = Window()
partitioning.installer.setup = setup

failed = []
last = [None]


def progress(_percentage, _pulse, _done, message):
    if message != last[0]:
        last[0] = message
        print("MINT-INSTALL %s" % message, flush=True)


engine = installer.InstallerEngine(setup)
engine.set_progress_hook(progress)
engine.set_error_hook(lambda message="", **_: failed.append(message))
engine.start_installation()
if not failed:
    engine.finish_installation()
if failed:
    sys.exit("MINT-INSTALL FAILED %s" % failed)


def run(*command, **kwargs):
    subprocess.run(command, check=True, **kwargs)


subprocess.run(["umount", "-R", "/target"], stderr=subprocess.DEVNULL)
run("mount", engine.auto_root_partition, "/target")
for path in ("dev", "proc", "sys", "run"):
    run("mount", "--rbind", "--make-rslave", "/" + path, "/target/" + path)
run("chroot", "/target", "sh", "-c", "apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq openssh-server")
os.makedirs("/target/home/omarchy/.ssh", mode=0o700, exist_ok=True)
with open(KEY) as source, open("/target/home/omarchy/.ssh/authorized_keys", "w") as target:
    target.write(source.read())
run("chroot", "/target", "chown", "-R", "omarchy:omarchy", "/home/omarchy/.ssh")
with open("/target/etc/sudoers.d/test", "w") as sudoers:
    sudoers.write("omarchy ALL=(ALL) NOPASSWD:ALL\n")
os.chmod("/target/etc/sudoers.d/test", 0o440)
os.sync()
print("MINT-INSTALL COMPLETE", flush=True)
