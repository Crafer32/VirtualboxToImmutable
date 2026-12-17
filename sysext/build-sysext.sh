#!/bin/sh
# Builds a systemd-sysext image (virtualbox-kvm.raw) from the AppDir made by package-appimage.sh.
# The image is a squashfs that systemd-sysext lays over /usr: the base system is not modified.
# ID=_any: works on any distro with systemd >= 252 and glibc >= 2.39 (it uses the host's GL, X and fonts).
set -eu
cd "$(dirname "$0")/.."
VER=7.2.22
KVM=dev-20261021
ROOT=sysext/root
rm -rf $ROOT; mkdir -p $ROOT/usr/lib/virtualbox-kvm $ROOT/usr/bin $ROOT/usr/lib/extension-release.d \
  $ROOT/usr/share/applications $ROOT/usr/share/icons/hicolor/128x128/apps
cp -a AppDir/usr/lib/virtualbox AppDir/usr/lib/deps $ROOT/usr/lib/virtualbox-kvm/

cat > $ROOT/usr/bin/virtualbox-kvm <<'RUN'
#!/bin/sh
# Usage: virtualbox-kvm [VBoxManage|VBoxHeadless|VirtualBoxVM|vboximg-mount ...] [args]
D=/usr/lib/virtualbox-kvm
VB=$D/virtualbox
export LD_LIBRARY_PATH="$VB:$D/deps${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export QT_PLUGIN_PATH="$VB/plugins"
export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-xcb;wayland}"
if [ ! -r /dev/kvm ] || [ ! -w /dev/kvm ]; then
  echo "virtualbox-kvm: no access to /dev/kvm. Add your user to the kvm group: sudo usermod -aG kvm $USER (then log in again)" >&2
fi
case "${1:-}" in
  VBoxManage|VBoxHeadless|VirtualBoxVM|VBoxBugReport|vboximg-mount|VBoxBalloonCtrl|VBoxAutostart)
    exe=$1; shift; exec "$VB/$exe" "$@" ;;
esac
exec "$VB/VirtualBox" "$@"
RUN
chmod 755 $ROOT/usr/bin/virtualbox-kvm

printf 'ID=_any\nARCHITECTURE=x86-64\nSYSEXT_LEVEL=1.0\n' > $ROOT/usr/lib/extension-release.d/extension-release.virtualbox-kvm
sed -i '/^SYSEXT_LEVEL/d' $ROOT/usr/lib/extension-release.d/extension-release.virtualbox-kvm
cp AppDir/virtualbox-kvm.png $ROOT/usr/share/icons/hicolor/128x128/apps/virtualbox-kvm.png
sed 's/^Exec=.*/Exec=virtualbox-kvm %U/' AppDir/virtualbox-kvm.desktop > $ROOT/usr/share/applications/virtualbox-kvm.desktop

mkdir -p out
OUTF=out/virtualbox-kvm-$VER-$KVM-x86_64.raw
rm -f $OUTF
mksquashfs $ROOT $OUTF -noappend -comp zstd -all-root -no-xattrs >/dev/null
rm -rf $ROOT
ls -l $OUTF
