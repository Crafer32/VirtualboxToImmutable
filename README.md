# VirtualboxToImmutable

VirtualBox 7.2 with [Cyberus Technology's KVM backend](https://github.com/cyberus-technology/virtualbox-kvm).
It runs on the kernel's KVM, so no VirtualBox kernel modules are needed.
On Arch, use the original package in the AUR (`virtualbox-kvm`); this repo packages it for other distros.

Download the files from the [latest release](https://github.com/Crafer32/VirtualboxToImmutable/releases/latest).

## Install

### AppImage (any distro, including immutable ones)

```sh
chmod +x VirtualBox-KVM-*.AppImage
./VirtualBox-KVM-*.AppImage
```

### Flatpak (Alpine/musl and others)

```sh
flatpak install --user VirtualBox-KVM-*.flatpak
flatpak run io.github.cyberus_technology.VirtualBoxKVM
```

### Snap (Ubuntu)

```sh
sudo snap install --dangerous --classic virtualbox-kvm_*.snap
virtualbox-kvm
```

## Requirements

Your user must be in the `kvm` group (`sudo usermod -aG kvm $USER`, then log in again).
Only NAT networking, no USB passthrough. Tested on kernel 6.12.

## Build

`build.sh` compiles VirtualBox, `package-appimage.sh` makes the AppImage, and
`flatpak/` and `snap/` repackage it. `test/` has the boot tests.

## License

GPL-3.0-or-later. VirtualBox is GPL-3.0 (Oracle); the KVM backend is GPL (Cyberus).
