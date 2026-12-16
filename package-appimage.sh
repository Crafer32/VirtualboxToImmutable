#!/bin/sh
# Builds VirtualBox-KVM-<ver>-x86_64.AppImage from the kmk output. Runs inside the builder container.
set -eu
VER=7.2.22
KVM=dev-20261021
SRC=/work/VirtualBox-$VER/out/linux.amd64/release/bin
OUT=/pkg/out; APPDIR=/pkg/AppDir; LIB=$APPDIR/usr/lib/virtualbox
apt-get install -y -qq --no-install-recommends qt6-wayland qt6-svg-plugins qt6-image-formats-plugins file binutils >/dev/null 2>&1 || apt-get install -y --no-install-recommends qt6-wayland file binutils
rm -rf $APPDIR; mkdir -p $LIB $APPDIR/usr/lib/deps $OUT

# 1. VirtualBox runtime files (what the official .run installs), without SDK, tests and webservice
cd $SRC
for f in *.so *.r0 *.fd VirtualBox VirtualBoxVM VBoxManage VBoxHeadless VBoxSVC VBoxNetDHCP VBoxNetNAT \
         VBoxExtPackHelperApp VBoxBalloonCtrl VBoxAutostart VBoxBugReport vboximg-mount VBoxVMMPreload \
         components nls icons UnattendedTemplates VBox.png virtualbox.xml; do
  [ -e "$f" ] && cp -a "$f" $LIB/
done
# 2. Strip debug info (the build is unstripped: ~1 GB)
find $LIB -type f \( -name '*.so' -o -perm -u+x \) -exec sh -c 'file -b "$1" | grep -q ELF && strip --strip-unneeded "$1"' _ {} \; 2>/dev/null || true

# 3. Qt plugins
Q=/usr/lib/x86_64-linux-gnu/qt6/plugins
mkdir -p $LIB/plugins
for d in platforms platforminputcontexts xcbglintegrations wayland-decoration-client wayland-graphics-integration-client wayland-shell-integration imageformats iconengines platformthemes tls egldeviceintegrations; do
  [ -d $Q/$d ] && cp -a $Q/$d $LIB/plugins/
done

# 4. Shared libraries used by any bundled ELF, minus the AppImage excludelist (glibc, GL, X core...)
EXCL=$(grep -v '^#' /pkg/excludelist | sed 's/ *#.*//' | grep . | tr '\n' '|' | sed 's/|$//')
find $LIB -type f -exec sh -c 'file -b "$1" | grep -q ELF && echo "$1"' _ {} \; > /tmp/elfs
LD_LIBRARY_PATH=$LIB xargs -a /tmp/elfs ldd 2>/dev/null | awk '/=> \//{print $1" "$3}' | sort -u > /tmp/deps
while read name path; do
  case "$path" in $LIB/*) continue ;; esac
  echo "$name" | grep -qE "^($EXCL)$" && continue
  [ -e $APPDIR/usr/lib/deps/$name ] || cp -L "$path" $APPDIR/usr/lib/deps/
done < /tmp/deps
echo "bundled libs: $(ls $APPDIR/usr/lib/deps | wc -l)"

# 5. Launcher, desktop file, icon
cat > $APPDIR/AppRun <<'RUN'
#!/bin/sh
# VirtualBox with the KVM backend. Usage: ./VirtualBox-KVM.AppImage [VBoxManage|VBoxHeadless|VirtualBoxVM ...] [args]
HERE=$(dirname "$(readlink -f "$0")")
VB=$HERE/usr/lib/virtualbox
export LD_LIBRARY_PATH="$VB:$HERE/usr/lib/deps${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export QT_PLUGIN_PATH="$VB/plugins"
export QT_QPA_PLATFORM="${QT_QPA_PLATFORM:-xcb;wayland}"
if [ ! -r /dev/kvm ] || [ ! -w /dev/kvm ]; then
  echo "VirtualBox-KVM: no access to /dev/kvm. Add your user to the kvm group: sudo usermod -aG kvm $USER (then log in again)" >&2
fi
case "${1:-}" in
  VBoxManage|VBoxHeadless|VirtualBoxVM|VBoxBugReport|vboximg-mount|VBoxBalloonCtrl|VBoxAutostart)
    exe=$1; shift; exec "$VB/$exe" "$@" ;;
esac
exec "$VB/VirtualBox" "$@"
RUN
chmod +x $APPDIR/AppRun
cat > $APPDIR/virtualbox-kvm.desktop <<'DESK'
[Desktop Entry]
Type=Application
Name=VirtualBox (KVM)
GenericName=Virtual Machine Manager
Comment=VirtualBox using the Linux KVM hypervisor, no kernel modules
Exec=VirtualBox-KVM %U
Icon=virtualbox-kvm
Categories=Emulator;System;
Terminal=false
DESK
cp $SRC/icons/128x128/virtualbox.png $APPDIR/virtualbox-kvm.png 2>/dev/null || cp $SRC/VBox.png $APPDIR/virtualbox-kvm.png
cd /pkg
ARCH=x86_64 ./appimagetool-x86_64.AppImage --appimage-extract-and-run --no-appstream AppDir $OUT/VirtualBox-KVM-$VER-$KVM-x86_64.AppImage
ls -la $OUT
