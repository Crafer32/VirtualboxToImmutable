# VirtualboxToImmutable: VirtualBox-KVM for immutable (and any) Linux

VirtualBox 7.2.22 with [Cyberus Technology's KVM backend](https://github.com/cyberus-technology/virtualbox-kvm)
(patch `dev-20261021`), packaged as an AppImage, a Flatpak, a Snap, a systemd-sysext image and a Distrobox image. VirtualBox runs on the kernel's KVM
instead of its own `vboxdrv` modules, so nothing has to be compiled for the kernel.

## Status (16-12-2026)

Tested on the build server (Ryzen, kernel 6.12):
- ✅ **AppImage** in a clean Devuan excalibur container: the manager window opens, and an Alpine
  ISO boots to the login prompt both headless and in a VM window. The VM log shows `Provider = "KVM"`.
- ✅ **Flatpak** (Flatpak 1.16.6, freedesktop 25.08 runtime): the same Alpine boot in a VM window.
- ✅ **AppImage** on the author's Devuan desktop (17-12-2026): runs well in a first try.
- ✅ **Snap** (classic) installed with snapd in an Ubuntu 24.04 VM (17-12-2026): the Alpine ISO boots
  headless, and the manager window opens.
- ✅ **systemd-sysext** in the same Ubuntu 24.04 VM (17-12-2026): `systemd-sysext merge` adds it to
  `/usr`, the Alpine ISO boots headless, the manager opens, and `unmerge` removes it cleanly.
- ✅ **Distrobox** 1.8.1.2 on Debian 13 (17-12-2026): Alpine boots headless inside the box.
- ❌ Not tested yet: the sysext on Fedora Atomic itself, `distrobox-export` of the menu entry, and NixOS
  (nixpkgs has its own build, see below).
- ❌ Not tested with Windows guests, 3D, shared folders or Guest Additions.

## Limits

- Networking: **NAT only**. Bridged and host-only networking need VirtualBox's kernel modules.
- **No USB passthrough** ("Can't enumerate USB devices" is expected).
- Your user must be in the `kvm` group: `sudo usermod -aG kvm $USER`, then log in again.
- Intel 11th gen or newer: boot with `split_lock_detect=off` (upstream's note).
- The Flatpak needs Flatpak ≥ 1.15.11 for `--device=kvm`.
- The Snap uses **classic** confinement (it runs on the host's libraries, like the AppImage), so it
  installs with `--classic`. It is not in the Snap Store: classic snaps need a manual review there.
- The AppImage, the Snap and the sysext need the host's OpenGL/EGL (`libopengl0`, `libegl1`): desktops have them.

## Which one?

| System | Use |
|---|---|
| Fedora Atomic (Silverblue, Kinoite…), GNOME OS, any systemd distro | **systemd-sysext** (system-wide, base untouched) or Flatpak |
| Any distro with Podman (Bazzite, Aurora, SteamOS with Distrobox…) | **Distrobox** image |
| Ubuntu / snap distros | **Snap** |
| NixOS | nixpkgs' own option (below) |
| Anything else | **AppImage** |

## Use

```sh
./VirtualBox-KVM-7.2.22-dev-20261021-x86_64.AppImage                 # manager
./VirtualBox-KVM-7.2.22-dev-20261021-x86_64.AppImage VBoxManage list vms

flatpak install --user VirtualBox-KVM-7.2.22-dev-20261021-x86_64.flatpak
flatpak run io.github.cyberus_technology.VirtualBoxKVM
flatpak run io.github.cyberus_technology.VirtualBoxKVM VBoxManage --version

sudo snap install --dangerous --classic virtualbox-kvm_7.2.22-dev-20261021_amd64.snap
virtualbox-kvm
virtualbox-kvm.vboxmanage list vms

# systemd-sysext (systemd >= 252, glibc >= 2.39)
sudo mkdir -p /var/lib/extensions
sudo cp virtualbox-kvm-7.2.22-dev-20261021-x86_64.raw /var/lib/extensions/virtualbox-kvm.raw
sudo systemctl enable --now systemd-sysext   # merge now and at every boot
virtualbox-kvm                               # manager; virtualbox-kvm VBoxManage list vms
sudo systemd-sysext unmerge                  # take it out again (then delete the .raw)

# Distrobox
zstd -d virtualbox-kvm-7.2.22-dev-20261021-distrobox.oci.tar.zst
podman load -i virtualbox-kvm-7.2.22-dev-20261021-distrobox.oci.tar
distrobox create --name virtualbox-kvm --image localhost/virtualbox-kvm:7.2.22-dev-20261021
distrobox enter virtualbox-kvm -- distrobox-export --app virtualbox-kvm   # menu entry on the host
distrobox enter virtualbox-kvm -- VBoxManage list vms
```

### NixOS

nixpkgs already builds VirtualBox with this same KVM backend (7.2.22 + `20261021` on nixos-unstable),
so no package from here is needed:

```nix
virtualisation.virtualbox.host = {
  enable = true;
  enableKvm = true;             # experimental upstream
  addNetworkInterface = false;  # required with enableKvm: NAT only
};
users.users.<you>.extraGroups = [ "vboxusers" "kvm" ];
```

Arch has the AUR package `virtualbox-kvm`.

## Build

1. `build.sh`: compiles in a `debian:trixie` container (`./configure --with-kvm --disable-kmods
   --disable-docs --disable-hardening --disable-java`, then `kmk`). About 10 min on 20 threads.
2. `package-appimage.sh`: copies the runtime files, strips them, bundles Qt6 plugins and every
   library not on the AppImage excludelist, then runs `appimagetool`.
3. `flatpak/build-flatpak.sh`: repackages the same AppDir on the freedesktop 25.08 runtime with
   `flatpak-builder` (manifest in `flatpak/`).
4. `snap/build-snap.sh`: puts the same AppDir in a classic snap (`mksquashfs`, no snapcraft needed).
5. `sysext/build-sysext.sh`: the same AppDir as a squashfs sysext image under `/usr/lib/virtualbox-kvm`.
6. `distrobox/Containerfile`: Debian 13 + the AppDir + the desktop libraries; `podman save` gives the archive.
7. `test/`: the boot tests used above.

## License

The scripts are GPL-3.0-or-later. VirtualBox is GPL-3.0 (Oracle); the KVM backend is GPL (Cyberus).
