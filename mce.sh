#!/bin/bash

./setuptrace.sh
/home/storage/data/yunge/kernel_build/qemu-v10.1.0-rc0/build/qemu-system-x86_64 \
        -accel kvm \
        -cpu host \
        -m 2G -smp 1 \
        -object memory-backend-ram,id=mem0,size=2G \
	-object '{"qom-type":"tdx-guest","id":"tdx","quote-generation-socket":{"type": "vsock", "cid":"2","port":"4050"}}' \
        -machine q35,hpet=off,kernel_irqchip=split,confidential-guest-support=tdx \
        -bios /home/storage/data/yunge/kernel_build/tdvf-edk2-stable20240801/Build/IntelTdx/DEBUG_GCC5/FV/OVMF.fd \
        -drive file=/home/rhel-9.6-x86_64-kvm.qcow2,if=virtio,format=qcow2 \
        -net nic,model=virtio -net user,hostfwd=tcp::1234-:22 \
        -serial stdio \
        -vnc :1
