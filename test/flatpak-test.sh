#!/bin/sh
set -u
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq >/dev/null && apt-get install -y -qq --no-install-recommends flatpak xvfb imagemagick ca-certificates >/dev/null
flatpak --version
flatpak install --user -y --noninteractive /pkg/out/VirtualBox-KVM-*.flatpak 2>&1 | tail -1
R="flatpak run --command=/app/bin/virtualbox-kvm io.github.cyberus_technology.VirtualBoxKVM"
mkdir -p /root/vms; cp /test/alpine-virt-*.iso /root/a.iso
$R VBoxManage --version
$R VBoxManage createvm --name t --ostype Linux_64 --basefolder /root/vms --register >/dev/null
$R VBoxManage modifyvm t --memory 512 --cpus 2 --uart1 0x3F8 4 --uartmode1 file /root/serial.log --nic1 nat --graphicscontroller vmsvga
$R VBoxManage storagectl t --name ide --add ide
$R VBoxManage storageattach t --storagectl ide --port 0 --device 0 --type dvddrive --medium /root/a.iso
Xvfb :5 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 2
DISPLAY=:5 $R VirtualBoxVM --startvm t > /root/vm.log 2>&1 &
for i in $(seq 1 60); do sleep 2; grep -q 'login:' /root/serial.log 2>/dev/null && break; done
DISPLAY=:5 import -window root /test/flatpak-gui.png
grep -q 'login:' /root/serial.log && echo FLATPAK-BOOT-OK || { echo FLATPAK-BOOT-FAIL; tail /root/vm.log; }
grep -m1 'Provider' /root/vms/t/Logs/VBox.log
