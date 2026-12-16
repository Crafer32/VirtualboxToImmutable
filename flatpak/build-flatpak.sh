#!/bin/sh
# Runs in a privileged debian:trixie container: installs flatpak-builder + runtime, builds a .flatpak bundle.
set -eux
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq && apt-get install -y -qq --no-install-recommends flatpak flatpak-builder ca-certificates >/dev/null
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y --noninteractive flathub org.freedesktop.Platform//25.08 org.freedesktop.Sdk//25.08
cd /pkg/flatpak
flatpak-builder --user --force-clean --repo=repo --disable-rofiles-fuse build-dir io.github.cyberus_technology.VirtualBoxKVM.yml
flatpak build-bundle repo /pkg/out/VirtualBox-KVM-7.2.22-dev-20261021-x86_64.flatpak io.github.cyberus_technology.VirtualBoxKVM
ls -la /pkg/out
