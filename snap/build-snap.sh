#!/bin/sh
# Builds a classic-confinement .snap from the AppDir made by package-appimage.sh.
# No snapcraft needed: a snap is a squashfs with meta/snap.yaml. Needs mksquashfs (squashfs-tools).
# Classic: the app sees the host like the AppImage does (host glibc, GL, X); install with --classic.
set -eu
cd "$(dirname "$0")/.."
VER=7.2.22
KVM=dev-20261021
ROOT=snap/root
rm -rf $ROOT; mkdir -p $ROOT/meta/gui $ROOT/bin
cp -a AppDir/usr $ROOT/
cp AppDir/virtualbox-kvm.png $ROOT/meta/gui/icon.png

cat > $ROOT/bin/launch <<'RUN'
#!/bin/sh
# Usage: launch <VirtualBox|VBoxManage|VBoxHeadless|VirtualBoxVM|...> [args]
VB=$SNAP/usr/lib/virtualbox
export LD_LIBRARY_PATH="$VB:$SNAP/usr/lib/deps${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export QT_PLUGIN_PATH="$VB/plugins"
export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-xcb;wayland}"
if [ ! -r /dev/kvm ] || [ ! -w /dev/kvm ]; then
  echo "virtualbox-kvm: no access to /dev/kvm. Add your user to the kvm group: sudo usermod -aG kvm $USER (then log in again)" >&2
fi
exe=$1; shift
exec "$VB/$exe" "$@"
RUN
chmod 755 $ROOT/bin/launch

cat > $ROOT/meta/snap.yaml <<YAML
name: virtualbox-kvm
version: '$VER-$KVM'
summary: VirtualBox on the Linux KVM hypervisor, no kernel modules
description: |
  VirtualBox $VER with Cyberus Technology's KVM backend ($KVM).
  NAT networking only, no USB passthrough. Your user must be in the kvm group.
architectures: [amd64]
base: core24
confinement: classic
grade: devel
apps:
  virtualbox-kvm:
    command: bin/launch VirtualBox
  vboxmanage:
    command: bin/launch VBoxManage
  vboxheadless:
    command: bin/launch VBoxHeadless
YAML

cat > $ROOT/meta/gui/virtualbox-kvm.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=VirtualBox (KVM)
GenericName=Virtual Machine Manager
Comment=VirtualBox using the Linux KVM hypervisor, no kernel modules
Exec=virtualbox-kvm %U
Icon=${SNAP}/meta/gui/icon.png
Categories=Emulator;System;
Terminal=false
DESK

mkdir -p out
OUTF=out/virtualbox-kvm_$VER-${KVM}_amd64.snap
rm -f $OUTF
mksquashfs $ROOT $OUTF -noappend -comp xz -all-root -no-xattrs -no-fragments >/dev/null
rm -rf $ROOT
ls -l $OUTF
