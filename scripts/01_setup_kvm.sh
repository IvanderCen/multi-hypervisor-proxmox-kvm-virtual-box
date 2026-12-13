#!/bin/bash
# 1. Cek dukungan virtualisasi perangkat keras (AMD-V / Intel VT-x)
egrep -c '(vmx|svm)' /proc/cpuinfo

# 2. Perbarui repositori dan pasang paket KVM/QEMU serta virt-manager
sudo apt update
sudo apt install -y qemu-kvm libvirt-daemon-system libvirt-clients bridge-utils virt-manager

# 3. Aktifkan layanan libvirtd agar berjalan otomatis
sudo systemctl enable --now libvirtd
sudo systemctl is-active libvirtd

# 4. Tambahkan user ke grup libvirt dan kvm
sudo usermod -aG libvirt $USER
sudo usermod -aG kvm $USER
