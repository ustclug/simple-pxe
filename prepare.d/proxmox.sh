#!/bin/bash

source functions.sh
cd "${LOCAL_PATH}" || exit 1

temp[work]=$(mktemp -d .prepare.XXXXXXXX)
work=${temp[work]}
curl -fsSL https://enterprise.proxmox.com/iso/SHA256SUMS -o "${work}/SHA256SUMS"
# Stable x86-64 VE images have no architecture suffix.
read -r iso sha256 < <(
	awk '$2 ~ /^proxmox-ve_[0-9]+(\.[0-9]+)+-[0-9]+\.iso$/ { print $2, $1 }' "${work}/SHA256SUMS" |
		sort -Vr | head -n 1
) || panick 'Cannot find a stable x86-64 Proxmox VE ISO in SHA256SUMS'
[[ ${sha256} =~ ^[[:xdigit:]]{64}$ ]] || panick 'Invalid Proxmox VE ISO checksum'

target=${iso%.iso}
[[ -d ${target} ]] && exit 0
echo "Preparing ${iso}"
mkdir "${work}/${target}"
curl -fsSL "${PROXMOX_ISO_MIRROR%/}/${iso}" -o "${work}/${target}/install.iso"
printf '%s  %s\n' "${sha256}" "${work}/${target}/install.iso" | sha256sum --check
bsdtar -xf "${work}/${target}/install.iso" -C "${work}/${target}" boot/linux26 boot/initrd.img
mv -T "${work}/${target}" "${target}" || [[ -d ${target} ]]
