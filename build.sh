#!/bin/sh
# Builds VirtualBox + Cyberus KVM backend inside a debian:trixie container.
# Output: /work/VirtualBox-$VBOX/out/linux.amd64/release/bin
set -eux
VBOX=7.2.22
KVM=dev-20261021
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends ca-certificates curl git bzip2 patch build-essential \
  g++-multilib libc6-dev-i386 glslang-tools acpica-tools gsoap libgsoap-dev \
  libasound2-dev libcap-dev libcrypt-dev libcurl4-gnutls-dev libdevmapper-dev libdrm-dev \
  libegl1-mesa-dev libgl-dev libglu1-mesa-dev libjpeg-dev liblzf-dev liblzma-dev libogg-dev \
  libpam0g-dev libpixman-1-dev libpng-dev libpulse-dev libqt6opengl6-dev qt6-scxml-dev \
  qt6-tools-dev qt6-tools-dev-tools qt6-base-dev qt6-base-private-dev libsdl1.2-dev libsdl2-dev libssl-dev libtpms-dev \
  libvncserver-dev libvorbis-dev libvpx-dev libx11-dev libxcomposite-dev libxcursor-dev \
  libxdamage-dev libxext-dev libxi-dev libxinerama-dev libxml2-dev libxml2-utils libxmu-dev \
  libxrandr-dev libxrender-dev libxslt1-dev libxt-dev lsb-release makeself nasm python3-dev \
  python3-setuptools uuid-dev x11proto-gl-dev x11proto-xf86dri-dev xserver-xorg-dev xsltproc \
  zlib1g-dev yasm genisoimage libopus-dev
cd /work
[ -f VirtualBox-$VBOX.tar.bz2 ] || curl -fLO https://download.virtualbox.org/virtualbox/$VBOX/VirtualBox-$VBOX.tar.bz2
[ -f kvm-backend-7.2.22-$KVM.patch ] || curl -fLO https://github.com/cyberus-technology/virtualbox-kvm/releases/download/$KVM/kvm-backend-7.2.22-$KVM.patch
rm -rf VirtualBox-$VBOX && tar xf VirtualBox-$VBOX.tar.bz2
cd VirtualBox-$VBOX
patch -p1 < ../kvm-backend-7.2.22-$KVM.patch
./configure --with-kvm --disable-kmods --disable-docs --disable-hardening --disable-java
. ./env.sh
kmk -j20 VBOX_WITH_TESTCASES= VBOX_WITH_VALIDATIONKIT= VBOX_WITH_ADDITIONS= VBOX_WITH_EXTPACK_VBOXDTRACE=
ls out/linux.amd64/release/bin | head -50
echo BUILD-OK
