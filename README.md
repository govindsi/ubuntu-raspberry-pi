## Overview

This is a collection of scripts that build Ubuntu preinstalled desktop/server images for the Raspberry Pi Zero 2W, 3, 4, 5, and 400. The Ubuntu release is set per profile (e.g. 20.04 for legacy, 24.04 or 22.04 for rpi).

![Raspberry Pi 4](https://www.electromaker.io/uploads/images/board-guide/single-board-computer/medium/Raspberry%20Pi%204B-540x386.png)

## Recommended Hardware

To setup the build environment for the Ubuntu 20.04 image creation, a Linux host with the following configuration is recommended. A host machine with adequate processing power and disk space is ideal as the build process can be severial gigabytes in size and can take alot of time.

* Intel Core i7 CPU (>= 8 cores)
* Strong internet connection
* 30 GB free disk space
* 16 GB RAM

## Requirements

Please install the below packages on your host machine:

```
sudo apt-get install -y build-essential gcc-aarch64-linux-gnu bison \
qemu-user-static qemu-system-arm qemu-efi u-boot-tools binfmt-support \
debootstrap flex libssl-dev bc rsync kmod cpio xz-utils fakeroot parted \
udev dosfstools uuid-runtime grub-pc libgnutls28-dev
```

## Supported platforms

One image works across all of these boards; the correct U-Boot and device tree are chosen at boot via `config.txt`:

| Board        | SoC      | config.txt section |
|-------------|----------|----------------------|
| Pi Zero 2W  | BCM2710A1| `[all]` or `[pi3]`   |
| Pi 3        | BCM2837  | `[pi3]`              |
| Pi 4 / 400  | BCM2711  | `[pi4]`              |
| Pi 5        | BCM2712  | `[pi5]`              |

Two build profiles (switch in `scripts/config`):

| Profile     | File                  | Boards                    |
|------------|------------------------|---------------------------|
| **legacy**   | `scripts/config.legacy`   | Pi Zero 2W, 3, 4, 400     |
| **rpi**      | `scripts/config.rpi`      | Pi Zero 2W, 3, 4, 5, 400  |

- **Use legacy:** In `scripts/config`, set `BUILD_PROFILE=legacy` (default). Uses kernel/firmware tag `1.20220830` and U-Boot `v2022.01`.
- **Use RPi (incl. Pi 5):** In `scripts/config`, set `BUILD_PROFILE=rpi`. Uses kernel branch and firmware/U-Boot tags from `scripts/config.rpi`; **UBUNTU_RELEASE** defaults to **noble** (24.04); set to **jammy** in `config.rpi` for 22.04. Pi 5 uses `rpi_arm64_defconfig` (same binary as other 64-bit boards).

Or pass the profile as an argument (recommended; survives sudo): `sudo ./build.sh rpi`

After changing the profile or editing `scripts/config.legacy` / `scripts/config.rpi`, run `sudo ./build.sh` (or remove `build/` and rebuild).

## Building

To checkout the source and build:

```
git clone https://github.com/Joshua-Riek/ubuntu-raspberry-pi.git
cd ubuntu-raspberry-pi
sudo ./build.sh
```

## Virtual Machine

To run the Ubuntu 20.04 preinstalled image in a virtual machine:

```
sudo ./qemu.sh images/ubuntu-20.04-preinstalled-server-arm64-rpi.img.xz
```

## Login

There are two predefined users on the system: `ubuntu` and `root`. The password for each is `root`. 

```
Ubuntu 20.04.5 TLS raspberry-pi tty1

raspberry-pi login: root
Password: root
```

## Flash Removable Media

To flash the Ubuntu 20.04 preinstalled image to removable media:

```
xz -dc images/ubuntu-24.04-preinstalled-desktop-arm64-rpi.img.xz | sudo dd of=/dev/sdX bs=4M status=progress conv=fsync
```

> This assumes that the removable media is added as /dev/sdX and all it’s partitions are unmounted.
