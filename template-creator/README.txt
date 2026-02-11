# Proxmox Simple Template Creator

1. download iso ke folder isos/
contoh untuk jammy (ubuntu-22.04): https://cloud-images.ubuntu.com/jammy/current/
wget https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img

2. tambahkan pubkey ke file sshkeys jika diperlukan

3. edit make-template.sh, di bagian EDIT ME, sesuaikan

4. jalankan make-template.sh
contoh: ./make-template.sh ubuntu22 ./isos/ubuntu22.img

5. template akan terbuat di panel proxmox, untuk menggunakan template, tinggal full-clone dari template. dan atur kebutuhan lewat panel langsung seperti:
  - nama instance
  - ram dan cpu (default 1core 512ram)
  - disk, silakan diresize (default 10G x1)
  - network, silakan dibuat lagi kalo ada
  - ip nya diset static lewat menu cloud-init di bagian ip config
  - user dan password bisa diatur lewat menu cloud-init

Template yang dihasilkan dari skrip ini adalah mode BIOS. Belum UEFI. silakan edit sesuai kebutuhan ya :)

Keterangan file/folder:
- isos : tempat untuk file .img, qcow2 sebagai source base image yang akan dibuat template
- index.txt: untuk mencatat id saat bikin template
- sshkeys: untuk menaruh ssh pubkey yang akan didaftarkan langsung ketika template dibuat
- make-template.sh: script utama untuk bikin template

ISOS
====
ini beberapa link yang biasa saya pakai untuk bikin template:
- debian (trixie): https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.qcow2
- ubuntu (22.04) : https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img
- rocky (10): https://dl.rockylinux.org/pub/rocky/10/images/x86_64/Rocky-10-GenericCloud-Base.latest.x86_64.qcow2