#!/bin/bash

NAME=$1
IMAGE=$2

if [[ -z $NAME || -z $IMAGE ]]; then
    echo "pemakaian: $0 nama lokasi-image"
    echo "contoh: $0 ubuntu22 ./isos/ubuntu22.img"
    exit 10
fi

if [[ ! -e $IMAGE ]]; then
    echo "Image tidak ditemukan. Pastikan ada $IMAGE"
    exit 11
fi

# EDIT ME
TEMPLATE_DISK_SIZE="10G"
TEMPLATE_CPU_SIZE=1
TEMPLATE_RAM_SIZE=512
TEMPLATE_STOAGE_POOL="local-lvm"
TEMPLATE_CI_USER="sofyan"
TEMPLATE_CI_PASS="sofyan"
# END EDIT

PREVIOUS_TEMPLATE_ID=$(cat index.txt)
CURRENT_TEMPLATE_ID=$(($PREVIOUSE_TEMPLATE_ID + 1))

# injecting guest-agent
virt-customize -a $IMAGE --install qemu-guest-agent --run-command "cat /dev/null > /etc/machine-id"

# create new vm
qm create $CURRENT_TEMPLATE_ID \
    --memory $TEMPLATE_RAM_SIZE \
    --name "template-$NAME" \
    --net0 virtio,bridge=vmbr0 \
    --tags cloudimage \
    --watchdog model=i6300esb,action=reset

# attaching disk to instance and save it to storage pool
qm importdisk $CURRENT_TEMPLATE_ID "$IMAGE" $TEMPLATE_STORAGE_POOL

# set disk to instance
qm set $CURRENT_TEMPLATE_ID --scsihw virtio-scsi-pci --scsi0 $TEMPLATE_STOAGE_POOL:vm-$CURRENT_TEMPLATE_ID-disk-0

# inject cloudinit as cdrom
qm set $CURRENT_TEMPLATE_ID --ide2 $TEMPLATE_STOAGE_POOL:cloudinit

# mark bootable
qm set $CURRENT_TEMPLATE_ID --boot c --bootdisk scsi0

# setup cloudinit
qm set $CURRENT_TEMPLATE_ID \
    --ciuser $TEMPLATE_CI_USER \
    --cipassword $TEMPLATE_CI_PASS \
    --cores $TEMPLATE_CPU_SIZE \
    --sshkeys ./sshkeys \
    --description "$NAME image template generated on `date`" \
    --ipconfig0 ip=dhcp \
    --onboot 1 \
    --ostype l26 --agent 1

# set template disk to 10G
qm resize $CURRENT_TEMPLATE_ID scsi0 $TEMPLATE_DISK_SIZE

# mark as template
qm template $CURRENT_TEMPLATE_ID

# saving current template id
echo -n "$CURRENT_TEMPLATE_ID" > index.txt

echo "Done creating template $CURRENT_TEMPLATE_ID"
