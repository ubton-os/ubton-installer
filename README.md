# ubton-installer

Calamares configuration and branding for Ubton OS. The installer runs from
the live session, writes the squashfs to disk, creates the user and removes
the live-only packages from the target.

## What the package installs

| Path | Purpose |
| --- | --- |
| `/usr/bin/ubton-installer` | Launcher with a live-session guard |
| `/usr/share/applications/ubton-installer.desktop` | Desktop entry |
| `/etc/calamares/settings.conf` | Module sequence |
| `/etc/calamares/branding/ubton/` | Name, colours, logo, wallpaper, QSS |
| `/etc/calamares/modules/*.conf` | One config per module |

The post-install work lives in `ubton-tweaks` at
`/usr/lib/ubton/postinstall`, so the installer package can be removed from
the target without removing the script that finishes the target.

## Sequence

1. **welcome, locale, keyboard, partition, users, summary** — the six screens
   a user sees. Manual partitioning is available; erase-disk is the default.
2. **partition, mount, unpackfs** — create filesystems, mount them, unpack
   `/cdrom/casper/filesystem.squashfs`.
3. **machineid, fstab, locale, keyboard, localecfg, networkcfg, hwclock** —
   target configuration.
4. **services-systemd** — enable LightDM, NetworkManager and earlyoom.
5. **grubcfg, bootloader** — install GRUB for BIOS and UEFI.
6. **packages** — remove `ubton-live-meta`, `casper`, Calamares and
   `ubton-installer` from the target.
7. **plymouthcfg, initramfs, displaymanager** — boot splash, initrd, LightDM.
8. **shellprocess** — run `/usr/lib/ubton/postinstall` inside the target.
9. **umount, finished**.

## Live-session guard

`ubton-installer` refuses to start when `/etc/ubton/live` is missing. That
prevents an accidental second install from an installed system. The file is
created by the ISO build and removed by the post-install script.

## Build

```sh
dpkg-buildpackage -b -us -uc
```

The ISO pipeline builds this repository through
`ubton-packages/scripts/build-debs.sh`.

## Test

From a live ISO:

```sh
ubton-installer
```

In a VM with a blank disk, complete an install, reboot, and confirm:

```sh
test -f /etc/ubton/live && echo "still live" || echo "installed"
dpkg -l ubton-live-meta casper calamares ubton-installer   # none installed
dpkg -l ubton-meta ubton-desktop ubton-firefox             # installed
```

## Branding

Colours match the desktop: ink `#10231F`, teal `#0F8B78`, sand `#F4EFE6`.
`stylesheet.qss` styles every Calamares widget, including the partition
view, so the installer does not fall back to the Qt default light theme.
