# VirtualBox-KVM as AppImage and Flatpak

VirtualBox 7.2.22 with [Cyberus Technology's KVM backend](https://github.com/cyberus-technology/virtualbox-kvm)
(patch `dev-20261021`), packaged as an AppImage and a Flatpak. VirtualBox runs on the kernel's KVM
instead of its own `vboxdrv` modules, so nothing has to be compiled for the kernel.

## Status (16-12-2026)

Tested on the build server (Ryzen, kernel 6.12):
- ✅ **AppImage** in a clean Devuan excalibur container: the manager window opens, and an Alpine
  ISO boots to the login prompt both headless and in a VM window. The VM log shows `Provider = "KVM"`.
- ✅ **Flatpak** (Flatpak 1.16.6, freedesktop 25.08 runtime): the same Alpine boot in a VM window.
- ✅ **AppImage** on the author's Devuan desktop (17-12-2026): runs well in a first try.
- ❌ Not tested with Windows guests, 3D, shared folders or Guest Additions.

## Limits

- Networking: **NAT only**. Bridged and host-only networking need VirtualBox's kernel modules.
- **No USB passthrough** ("Can't enumerate USB devices" is expected).
- Your user must be in the `kvm` group: `sudo usermod -aG kvm $USER`, then log in again.
- Intel 11th gen or newer: boot with `split_lock_detect=off` (upstream's note).
- The Flatpak needs Flatpak ≥ 1.15.11 for `--device=kvm`.

## Use

```sh
./VirtualBox-KVM-7.2.22-dev-20261021-x86_64.AppImage                 # manager
./VirtualBox-KVM-7.2.22-dev-20261021-x86_64.AppImage VBoxManage list vms

flatpak install --user VirtualBox-KVM-7.2.22-dev-20261021-x86_64.flatpak
flatpak run io.github.cyberus_technology.VirtualBoxKVM
flatpak run io.github.cyberus_technology.VirtualBoxKVM VBoxManage --version
```

## Build

1. `build.sh`: compiles in a `debian:trixie` container (`./configure --with-kvm --disable-kmods
   --disable-docs --disable-hardening --disable-java`, then `kmk`). About 10 min on 20 threads.
2. `package-appimage.sh`: copies the runtime files, strips them, bundles Qt6 plugins and every
   library not on the AppImage excludelist, then runs `appimagetool`.
3. `flatpak/build-flatpak.sh`: repackages the same AppDir on the freedesktop 25.08 runtime with
   `flatpak-builder` (manifest in `flatpak/`).
4. `test/`: the boot tests used above.

## License

The scripts are GPL-3.0-or-later. VirtualBox is GPL-3.0 (Oracle); the KVM backend is GPL (Cyberus).
