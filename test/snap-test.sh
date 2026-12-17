#!/bin/sh
# How the snap was tested (17-12-2026): Ubuntu 24.04 cloud image in QEMU (nested KVM), snapd 2.x.
#   sudo snap install --dangerous --classic virtualbox-kvm_7.2.22-dev-20261021_amd64.snap
#   VBOXMANAGE=/snap/bin/virtualbox-kvm.vboxmanage VBOXHEADLESS=/snap/bin/virtualbox-kvm.vboxheadless sh boot-test.sh
#   (boot-test.sh with the ISO path pointed at $HOME) -> BOOT-OK, NEM/KVM in VBox.log
#   GUI: Xvfb :5 + DISPLAY=:5 /snap/bin/virtualbox-kvm -> manager window (snap-gui.png).
#   A minimal server image lacked libOpenGL.so.0/libEGL.so.1 (apt install libopengl0 libegl1); desktops have them.
