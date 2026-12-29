# Maintaining the Mint port

This repository is [Omarchy for Ubuntu](https://github.com/ccoussa717/omarchy-ubuntu)
plus what differs on Linux Mint. New Omarchy releases arrive through it:

    omacom/omarchy  ->  omarchy-ubuntu  ->  omarchy-mint

Fix anything that is not specific to Mint in omarchy-ubuntu, then merge it here.

## Bringing in an Omarchy for Ubuntu release

```bash
packaging/mint/sync-ubuntu.sh check    # is there one?
packaging/mint/sync-ubuntu.sh merge    # merge it, without committing
```

Resolve the conflicts it lists, write the changelog entry, update the README and
commit. Then test and release.

## Testing

```bash
packaging/mint/test/image.sh linuxmint-27-cinnamon-64bit.iso   # once per Mint release
packaging/mint/test/vm.sh             # a clean install
packaging/mint/test/vm.sh upgrade     # from the released 0.1.0, with omarchy update
packaging/mint/test/vm.sh reinstall   # from 0.1.0 with Arch's pacman, with the installer
```

`image.sh` runs Mint's own installer unattended in a VM. `vm.sh` installs the
committed version on a copy of that disk, logs in through LightDM, runs the checks,
updates to a mock release, and logs in to Cinnamon again.

## Releasing

Date the changelog entry, commit, then:

```bash
packaging/mint/release.sh    # public: tag, release, then the mint branch
```

## What differs from the Ubuntu port

| File | Purpose |
| :--- | :--- |
| `install/mint/boot.sh` | The one-line installer |
| `install/ubuntu/install.sh` | Requires Mint 27, takes packages from omarchy-ubuntu's release |
| `packaging/mint/UBUNTU_PORT` | The Omarchy for Ubuntu release this is based on |
| `packaging/ubuntu/release.sha256` | Names and pins the package bundle; arrives with each merge |
| `VERSION`, `CHANGELOG.md`, `README.md` | This port's own; merges never change them |
