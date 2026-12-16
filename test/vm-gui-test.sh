#!/bin/sh
set -u
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null && apt-get install -y -qq --no-install-recommends xvfb imagemagick libgl1 libegl1 libopengl0 libx11-xcb1 libxcb-cursor0 libxcb-icccm4 libxcb-image0 libxcb-keysyms1 libxcb-randr0 libxcb-render-util0 libxcb-shape0 libxcb-xinerama0 libxcb-xkb1 libxkbcommon-x11-0 libfontconfig1 libfreetype6 libxrandr2 libxcursor1 libxinerama1 libxmu6 libxcomposite1 libxdamage1 libasound2t64 libpulse0 libsdl2-2.0-0 libvpx9 libtpms0 libxml2 libvncserver1 libvorbis0a libpixman-1-0 fonts-dejavu-core libharfbuzz0b libcom-err2 >/dev/null 2>&1
cp /pkg/out/VirtualBox-KVM-*.AppImage /tmp/vb.AppImage; cd /tmp && ./vb.AppImage --appimage-extract >/dev/null; A=/tmp/squashfs-root/AppRun
export VBOX_USER_HOME=/tmp/vbhome; mkdir -p /tmp/vms
$A VBoxManage createvm --name t --ostype Linux_64 --basefolder /tmp/vms --register >/dev/null
$A VBoxManage modifyvm t --memory 512 --cpus 2 --graphicscontroller vmsvga --nic1 nat
$A VBoxManage storagectl t --name ide --add ide
$A VBoxManage storageattach t --storagectl ide --port 0 --device 0 --type dvddrive --medium /test/alpine-virt-*.iso
Xvfb :5 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 2
DISPLAY=:5 $A VirtualBoxVM --startvm t > /tmp/vm.log 2>&1 & sleep 45
DISPLAY=:5 import -window root /test/vm-gui.png && echo screenshot
$A VBoxManage showvminfo t --machinereadable | grep VMState=
