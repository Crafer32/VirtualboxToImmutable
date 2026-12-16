#!/bin/sh
# Clean Devuan excalibur: only what a normal desktop has (X/GL libs), then test the AppImage.
set -u
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null && apt-get install -y -qq --no-install-recommends xvfb x11-apps imagemagick libgl1 libegl1 libopengl0 libx11-xcb1 libxcb-cursor0 libxcb-icccm4 libxcb-image0 libxcb-keysyms1 libxcb-randr0 libxcb-render-util0 libxcb-shape0 libxcb-xinerama0 libxcb-xkb1 libxkbcommon-x11-0 libfontconfig1 libfreetype6 libxrandr2 libxcursor1 libxinerama1 libxmu6 libxcomposite1 libxdamage1 libasound2t64 libpulse0 libsdl2-2.0-0 libvpx9 libtpms0 libxml2 libvncserver1 libvorbis0a libpixman-1-0 libgsoap-2.8.135 fonts-dejavu-core libharfbuzz0b libcom-err2 procps >/dev/null 2>&1 || echo "apt partial"
cp /pkg/out/VirtualBox-KVM-*.AppImage /tmp/vb.AppImage
cd /tmp && ./vb.AppImage --appimage-extract >/dev/null && A=/tmp/squashfs-root/AppRun
echo "== missing libs =="
find /tmp/squashfs-root/usr/lib/virtualbox -maxdepth 1 -type f \( -name "*.so" -o -perm -u+x \) | LD_LIBRARY_PATH=/tmp/squashfs-root/usr/lib/virtualbox:/tmp/squashfs-root/usr/lib/deps xargs ldd 2>/dev/null | grep "not found" | sort -u
echo "== headless boot =="
VBOXMANAGE="$A VBoxManage" VBOXHEADLESS="$A VBoxHeadless" sh /test/boot-test.sh 2>&1 | tail -4
echo "== GUI =="
Xvfb :5 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 2
DISPLAY=:5 VBOX_USER_HOME=/tmp/vbhome $A > /tmp/gui.log 2>&1 & sleep 15
DISPLAY=:5 import -window root /test/gui.png && echo screenshot
pgrep -a VirtualBox | cut -c1-120; tail -5 /tmp/gui.log
