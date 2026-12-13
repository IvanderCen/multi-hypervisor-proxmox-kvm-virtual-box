#!/bin/bash
# Pasang stress-ng dan htop di dalam VM tamu
sudo apt update
sudo apt install -y stress-ng htop

# Uji beban CPU (2 worker selama 300 detik)
stress-ng --cpu 2 --timeout 300s

# Uji beban RAM (alokasi 1 GB selama 300 detik)
stress-ng --vm 1 --vm-bytes 1G --timeout 300s
