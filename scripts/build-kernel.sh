#!/bin/bash

set -eE 
trap 'echo Error: in $0 on line $LINENO' ERR

if [ "$(id -u)" -ne 0 ]; then 
    echo "Please run as root"
    exit 1
fi

REPO_ROOT="$(cd "$(dirname -- "$(readlink -f -- "$0")")/.." && pwd)"
[ -f "$REPO_ROOT/scripts/config" ] && source "$REPO_ROOT/scripts/config"

# Kernel ref: use RPI_RELEASE (same as firmware) for compatibility across all platforms
KERNEL_REF="${RPI_RELEASE:-rpi-6.1.y}"

cd "$REPO_ROOT"
mkdir -p build && cd build

# Download the raspberry pi linux kernel source
if [ ! -d linux ]; then
    git clone --depth=1 --progress -b "$KERNEL_REF" https://github.com/raspberrypi/linux
else
    git -C linux fetch origin
    git -C linux checkout "$KERNEL_REF" 2>/dev/null || git -C linux checkout "origin/$KERNEL_REF" 2>/dev/null || true
    git -C linux pull --ff-only origin "$KERNEL_REF" 2>/dev/null || true
fi
cd linux

# Set kernel config 
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- bcm2711_defconfig
./scripts/config --disable CONFIG_DEBUG_INFO

# Set custom kernel version
./scripts/config --enable CONFIG_LOCALVERSION_AUTO
echo "-raspberry-pi" > .scmversion
echo "0" > .version

# Compile kernel into deb package
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j "$(nproc)"
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j "$(nproc)" bindeb-pkg
