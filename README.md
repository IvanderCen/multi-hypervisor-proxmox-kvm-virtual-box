# Multi-Hypervisor Benchmark & Interoperability (Proxmox VE vs KVM/QEMU & VirtualBox)

![Proxmox VE](https://img.shields.io/badge/Proxmox_VE-9.2-E57000?style=for-the-badge&logo=proxmox&logoColor=white)
![KVM/QEMU](https://img.shields.io/badge/KVM%2FQEMU-libvirt-2496ED?style=for-the-badge&logo=linux&logoColor=white)
![VirtualBox](https://img.shields.io/badge/VirtualBox-7.0-183A61?style=for-the-badge&logo=virtualbox&logoColor=white)
![Alpine Linux](https://img.shields.io/badge/Guest_OS-Alpine_3.20-0D597F?style=for-the-badge&logo=alpinelinux&logoColor=white)
![Linux Mint](https://img.shields.io/badge/Host_%26_Guest-Linux_Mint-87CF3E?style=for-the-badge&logo=linuxmint&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

Dokumentasi teknis, hasil *benchmark* performa, skrip pengujian, dan laporan akhir proyek mata kuliah **Sistem Operasi** yang mengevaluasi perbandingan efisiensi sumber daya, manajemen siklus hidup mesin virtual (*snapshot*, *backup*, *restore*), serta interoperabilitas migrasi disk lintas *hypervisor* antara **Hypervisor Tipe-1 (Bare-Metal)** dan **Hypervisor Tipe-2 (Hosted)**.

> 📄 **Dokumen Laporan Lengkap:** [Laporan_Akhir_Multi-Hypervisor_Tim3.pdf](laporan/Laporan_Akhir_Multi-Hypervisor_Tim3.pdf)

---

## Informasi Akademik & Tim Penyusun

* **Mata Kuliah:** Sistem Operasi
* **Dosen Pengampu:** Feri Irawan, S.Kom., M.Kom.
* **Program Studi:** Teknik Informatika — Fakultas Teknik dan Teknologi Kemaritiman (FTTK)
* **Institusi:** Universitas Maritim Raja Ali Haji (UMRAH) — 2026

| No | Nama Anggota (Tim 3) | NIM |
| :--- | :--- | :--- |
| 1 | Fakhri Annassyah | 2501020066 |
| 2 | Nabil Andhika | 2501020075 |
| 3 | Ivander Cen | 2501020052 |
| 4 | Muhalimah Mulyanie | 2501020050 |
| 5 | Rezza Firnando | 2501020090 |
| 6 | M. Firzi Juanda | 2301020054 |

---

## Arsitektur & Spesifikasi Lingkungan Uji

Pengujian dijalankan pada dua lingkungan virtual terpisah untuk mengamati perilaku masing-masing arsitektur *hypervisor* menggunakan parameter pengukuran yang seragam.

![Rancangan Arsitektur Pengujian](dokumentasi/arsitektur-pengujian.jpg)

| Komponen | Spesifikasi Pengujian |
| :--- | :--- |
| **Perangkat Keras Uji** | Prosesor AMD Ryzen 7 7435HS (dukungan virtualisasi hardware aktif) |
| **Hypervisor Utama (Tipe-1)** | Proxmox VE 9.2 (berbasis kernel Linux KVM) |
| **Hypervisor Pembanding (Tipe-2)** | KVM/QEMU (`libvirt`/`virt-manager`) & Oracle VM VirtualBox 7.0 |
| **Sistem Operasi Host** | Linux Mint & Windows 11 |
| **Sistem Operasi Tamu (Guest)** | Alpine Linux 3.20 (2 vCPU, 2 GB RAM, 10 GB disk) & Linux Mint 22.3 (2–4 vCPU, 2–4 GB RAM, 20 GB disk) |
| **Format Virtual Disk** | `RAW`, `QCOW2`, dan `VDI` |

---

## Ringkasan Hasil Benchmark (Proxmox VE)

Pengujian beban kerja dilakukan menggunakan utilitas `stress-ng` dan pemantauan `htop`, sedangkan evaluasi keandalan pemulihan diuji melalui utilitas pencadangan `vzdump`.

| Parameter Pengujian | Metode / Perintah | Hasil Pengukuran | Analisis Singkat |
| :--- | :--- | :--- | :--- |
| **Beban CPU (Stress)** | `stress-ng --cpu 2` | Puncak **±152%** | Alokasi 2 vCPU bekerja optimal mengeksekusi instruksi ke inti fisik tanpa *bottleneck*. |
| **Beban RAM (Idle vs Stress)** | `stress-ng --vm 1 --vm-bytes 1G` | **806 MB** (Idle) → **3.248 MB** (Puncak) | Puncak penggunaan mencapai ~79% dari 4.096 MB dan langsung turun kembali ke **842 MB** setelah beban berhenti. |
| **Waktu Startup (Cold Boot)** | Pengukuran waktu *start* hingga respons `ping` | **± 3 detik** | Eksekusi langsung di atas kernel KVM meminimalkan latensi inisialisasi sistem. |
| **Backup Virtual Machine** | `vzdump` (mode *snapshot*, kompresi `.vma.zst`) | **2 menit 32 detik** (ukuran ~3,9–4,16 GB) | Kompresi Zstandard (`zst`) mempercepat proses pencadangan tanpa menghentikan VM. |
| **Restore Virtual Machine** | Pemulihan arsip `.vma.zst` ke storage `local-lvm` | **7 menit 31 detik** (431 detik) | Tingkat keberhasilan **100%**; waktu lebih lama karena proses dekompresi dan penulisan ulang I/O disk. |

---

## Visualisasi Grafik & Bukti Pengujian

### 1. Kurva Performa CPU & RAM
![Kurva Penggunaan CPU](dokumentasi/kurva-cpu.jpg)
![Kurva Penggunaan RAM](dokumentasi/kurva-ram.jpg)

### 2. Uji Interoperabilitas Lintas Hypervisor (Proxmox VE → KVM/QEMU)
Migrasi VM Alpine Linux dilakukan tanpa instalasi ulang sistem operasi dengan mengonversi virtual disk `scsi0` ke format `.qcow2` melalui fitur **Move disk** di Proxmox VE, lalu mengimpornya ke direktori `/var/lib/libvirt/images` pada Virtual Machine Manager hingga berkas uji `halo.txt` berhasil dibaca secara utuh.

![Konversi Disk ke QCOW2](dokumentasi/interoperabilitas-movedisk-qcow2.jpg)
![Verifikasi VM dan Berkas Uji di KVM](dokumentasi/interoperabilitas-kvm-verifikasi.jpg)

<details>
<summary><b>Klik untuk melihat dokumentasi Snapshot, Backup, dan Restore</b></summary>
<br>

**Konfigurasi Snapshot VM (`test-2`)**
![Snapshot VM Proxmox](dokumentasi/proxmox-snapshot.jpg)

**Hasil Backup (`vzdump` `.vma.zst`) & Verifikasi Direktori Dump**
![Backup VM Proxmox](dokumentasi/proxmox-backup.jpg)
![Verifikasi Shell Backup](dokumentasi/proxmox-backup-shell.jpg)

**Konfigurasi & Penyelesaian Proses Restore (100%)**
![Restore VM Proxmox](dokumentasi/proxmox-restore.jpg)
![Verifikasi Shell Restore](dokumentasi/proxmox-restore-shell.jpg)

</details>

---

## Struktur Repositori

```text
project-multi-hypervisor-so/
├── README.md                                       # Ringkasan proyek, matriks benchmark, dan dokumentasi visual
├── laporan/
│   └── Laporan_Akhir_Multi-Hypervisor_Tim3.pdf     # Dokumen lengkap laporan akhir proyek
├── scripts/
│   ├── 01_install_kvm.sh                           # Skrip cek virtualisasi CPU dan instalasi KVM/QEMU
│   ├── 02_download_iso.sh                          # Skrip pengunduhan ISO Alpine Linux dan Proxmox VE
│   ├── 03_interoperability.sh                      # Perintah konfigurasi guest dan verifikasi file halo.txt
│   └── 04_stress_test.sh                           # Skrip pemantauan htop dan pengujian beban CPU/RAM
└── dokumentasi/
    ├── arsitektur-pengujian.jpg                    # Diagram skema 2 lingkungan pengujian
    ├── interoperabilitas-kvm-verifikasi.jpg        # Verifikasi booting & file halo.txt di KVM/QEMU
    ├── interoperabilitas-movedisk-qcow2.jpg        # Konversi format virtual disk ke QCOW2
    ├── kurva-cpu.jpg                               # Grafik pengujian beban CPU
    ├── kurva-ram.jpg                               # Grafik pengujian beban RAM
    ├── proxmox-backup-shell.jpg                    # Verifikasi ukuran arsip .vma.zst di /var/lib/vz/dump
    ├── proxmox-backup.jpg                          # Tampilan antarmuka Backup pada Proxmox VE
    ├── proxmox-restore-shell.jpg                   # Output log penyelesaian proses Restore (431 detik)
    ├── proxmox-restore.jpg                         # Konfigurasi Overwrite Restore pada Proxmox VE
    └── proxmox-snapshot.jpg                        # Konfigurasi Snapshot titik pemulihan VM
```

---

## Referensi Utama
* Nuryadin, R. A., Ramadhani, T. A., Karaman, J., & Reza, M. (2023). *Analisis perbandingan performa virtualisasi server menggunakan VMware ESXi, Oracle Virtual Box, VMware Workstation 16 dan Proxmox*. METHOMIKA, 7(2), 175–180.
* Permadi, T., Mardamsyah, A., Tjahjadi, H., & Simatupang, J. W. (2026). *Analysis of the performance and stability of the Proxmox VE virtualization system in a nested virtualization environment using VMware Workstation, using CPU, RAM, and disk I/O benchmarks*. Infotronik, 10(1), 36–49.
* Restu Prayoga, H., & Latifah, N. (2026). *Analisis kinerja CPU dan RAM pada VirtualBox untuk validasi lingkungan IaaS lokal*. Jurnal Sistem Informasi Galuh, 4(1), 107–119.
