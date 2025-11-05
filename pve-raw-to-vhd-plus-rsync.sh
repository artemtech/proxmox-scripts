#!/bin/bash

# INFO:
# script ini akan melakukan backup VM dengan mode suspend
# setelah itu akan mengkonversi RAW storage ke VHD
# bonusnya akan melakukan rsync untuk masing-masing VHD ke Sambashare windows

# diisi dengan pool storage target
TARGET_STORAGE_POOL="ssd-generic"

# lokasi dimana smb path dimounting
TARGET_DIR=/mnt/winshare

set -e

for vmid in 101 102 103 105 106 107 108 116 117 118 120 121 122 123 124 125 126 127; do
    name=$(qm config $vmid | grep 'name:' | awk '{print $2}')
    echo "Backuping VM $vmid: $name ..."
    vzdump $vmid --mode suspend --storage $TARGET_STORAGE_POOL
    echo "[1/4 DONE] Backup VM $vmid: $name ..."
    if [-d "$vmid-$name"]; then
        continue
    fi
    echo "Extracting VM $vmid ..."
    vma extract "$(ls -1 vzdump-qemu-$vmid*.vma | head -1)" "$vmid-$name"
    echo "[2/4 DONE] Extract VM $vmid"
    pushd $vmid-$name > /dev/null
        list_disks=$(ls -1 *.raw)
        echo "Converting to VHD"
        diskid=1
        for istorage in $list_disks; do
            qemu-img convert -f raw -O vpc $istorage $vmid-$name-$diskid.vhd
            diskid=$((diskid+1))
        done
        echo "Rsync to MPM"
        mkdir -p "$TARGET_DIR/VM_IMPORT/VM_$name/"
        time rsync -avz --progress $vmid-$vmname-*.vhd "$TARGET_DIR/VM_$name/"
        echo "[3/4 Done] Rsync VHD for $vmid_$name"
    popd > /dev/null
    echo "cleaning up VM $vmid_$name folder"
    rm -rf $vmid_$name
    rm $(ls vzdump-qemu-$vmid*)
    echo "[4/4 DONE] $vmid"
    echo "==========================="
done
