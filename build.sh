#!/bin/bash

set -eE 
trap 'echo Error: in $0 on line $LINENO' ERR

if [ "$(id -u)" -ne 0 ]; then 
    echo "Please run as root"
    exit 1
fi

# Profile (legacy or rpi): use argument so it works with sudo. E.g. sudo ./build.sh rpi
if [ -n "$1" ]; then
    export BUILD_PROFILE="$1"
fi

# Build the U-Boot bootloader
./scripts/build-u-boot.sh

# Build the Linux kernel and Device Tree Blobs
./scripts/build-kernel.sh

# Build the root file system
./scripts/build-rootfs.sh

# Build the Ubuntu preinstalled images
./scripts/build-image.sh
