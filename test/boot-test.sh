#!/bin/sh
# Boot an Alpine ISO headless with the freshly built VirtualBox-KVM and look for the login prompt on the serial port.
set -u
B=${VBOXBIN:-/work/VirtualBox-7.2.22/out/linux.amd64/release/bin}
M=${VBOXMANAGE:-$B/VBoxManage}
export VBOX_USER_HOME=/tmp/vbhome; rm -rf $VBOX_USER_HOME /tmp/vms; mkdir -p /tmp/vms
ISO=$(ls /test/alpine-virt-*.iso)
$M --version
$M createvm --name t --ostype Linux_64 --basefolder /tmp/vms --register
$M modifyvm t --memory 512 --cpus 2 --uart1 0x3F8 4 --uartmode1 file /tmp/serial.log --nic1 nat --graphicscontroller vmsvga
$M storagectl t --name ide --add ide
$M storageattach t --storagectl ide --port 0 --device 0 --type dvddrive --medium "$ISO"
${VBOXHEADLESS:-$B/VBoxHeadless} --startvm t > /tmp/headless.log 2>&1 &
for i in $(seq 1 90); do sleep 2; grep -q 'login:' /tmp/serial.log 2>/dev/null && break; done
$M showvminfo t --machinereadable | grep -E '^VMState='
grep -m1 -iE 'kvm|NEM' /tmp/vms/t/Logs/VBox.log | cut -c1-200
grep -iE 'NEM.*(KVM|enabled|mode)|HM: HMR3Init' /tmp/vms/t/Logs/VBox.log | head -5 | cut -c1-200
tail -3 /tmp/serial.log
grep -q 'login:' /tmp/serial.log && echo BOOT-OK || { echo BOOT-FAIL; tail -20 /tmp/headless.log; }
$M controlvm t poweroff >/dev/null 2>&1; sleep 2
