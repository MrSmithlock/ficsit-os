#!/usr/bin/env bash
# ============================================================
# FICSIT OS - archiso Profile Definition
# archiso/profiledef.sh
# ============================================================

iso_name="ficsit-os"
iso_label="FICSIT_OS_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="FICSIT Incorporated <https://github.com/ficsit-os/ficsit-os>"
iso_application="FICSIT OS — Pioneer-Grade Arch Linux"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="arch"
buildmodes=('iso')
bootmodes=(
    'bios.syslinux.mbr'
    'bios.syslinux.eltorito'
    'uefi-ia32.systemd-boot.esp'
    'uefi-x64.systemd-boot.esp'
    'uefi-x64.systemd-boot.eltorito'
)
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=(
    '-comp' 'zstd'
    '-Xcompression-level' '15'
    '-b' '1M'
    '-no-progress'
)
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
file_permissions=(
    ["/etc/shadow"]="0:0:400"
    ["/etc/gshadow"]="0:0:400"
    ["/usr/local/bin/ficsit-startup"]="0:0:755"
    ["/usr/local/bin/ficsit-notify"]="0:0:755"
    ["/usr/local/bin/ficsit-powermenu"]="0:0:755"
    ["/usr/local/bin/ficsit-install"]="0:0:755"
    ["/usr/local/bin/ficsit-install-aur"]="0:0:755"
    ["/usr/local/bin/ficsit-uconsole-init"]="0:0:755"
    ["/usr/local/bin/ficsit-wallpaper"]="0:0:755"
    ["/usr/local/bin/ficsit-update"]="0:0:755"
)
