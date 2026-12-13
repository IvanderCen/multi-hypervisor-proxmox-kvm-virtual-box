#!/bin/bash
# Buat direktori penyimpanan ISO
mkdir -p ~/Downloads/ISO
cd ~/Downloads/ISO

# Unduh ISO Alpine Linux 3.20.3
wget -c https://dl-cdn.alpinelinux.org/alpine/v3.20/releases/x86_64/alpine-virt-3.20.3-x86_64.iso

# Unduh ISO Proxmox VE 9.2-1
wget -c https://enterprise.proxmox.com/iso/proxmox-ve_9.2-1.iso
