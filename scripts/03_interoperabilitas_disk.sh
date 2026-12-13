#!/bin/bash
# Salin file disk .qcow2 hasil ekspor Proxmox ke direktori libvirt
sudo cp vm-100-disk-0.qcow2 /var/lib/libvirt/images/

# Atur kepemilikan file menjadi root agar terbaca oleh QEMU/KVM
sudo chown root:root /var/lib/libvirt/images/vm-100-disk-0.qcow2
ls -lh /var/lib/libvirt/images/
