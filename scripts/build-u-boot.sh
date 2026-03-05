#!/bin/bash

set -eE 
trap 'echo Error: in $0 on line $LINENO' ERR

if [ "$(id -u)" -ne 0 ]; then
    echo "Please run as root"
    exit 1
fi

REPO_ROOT="$(cd "$(dirname -- "$(readlink -f -- "$0")")/.." && pwd)"
[ -f "$REPO_ROOT/scripts/config" ] && source "$REPO_ROOT/scripts/config"

cd "$REPO_ROOT"
mkdir -p build && cd build

# Download and build u-boot (use UBOOT_TAG from scripts/config for a compatible release)
if [ ! -d u-boot ]; then
    if [ -n "$UBOOT_TAG" ]; then
        git clone --progress --depth=1 -b "$UBOOT_TAG" https://github.com/u-boot/u-boot.git
    else
        git clone --progress --depth=1 https://github.com/u-boot/u-boot.git
    fi
else
    if [ -n "$UBOOT_TAG" ]; then
        git -C u-boot fetch origin tag "$UBOOT_TAG" --no-tags 2>/dev/null || true
        git -C u-boot checkout "$UBOOT_TAG" 2>/dev/null || true
    else
        git -C u-boot pull --ff-only
    fi
fi
cd u-boot

# Clean all and set defconfig
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- distclean
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- rpi_4_defconfig

# Compile u-boot binary
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- -j "$(nproc)"
cp u-boot.bin ../u-boot-rpi-4.bin

# Clean all and set defconfig
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- clean
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- rpi_3_defconfig

# Compile u-boot binary
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- -j "$(nproc)"
cp u-boot.bin ../u-boot-rpi-3.bin

# Clean all and set defconfig
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- clean
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- rpi_arm64_defconfig

# Compile u-boot binary
make ARCH=arm CROSS_COMPILE=aarch64-linux-gnu- -j "$(nproc)"
cp u-boot.bin ../u-boot-rpi-arm64.bin
# Pi 5 uses the same binary (rpi_arm64_defconfig)
