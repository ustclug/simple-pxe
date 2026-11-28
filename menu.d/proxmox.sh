#!/bin/bash
#menu: Proxmox VE

source functions.sh
cd "${LOCAL_PATH}" || exit 1

echo 'if [ "${grub_cpu}-${grub_platform}" = x86_64-efi ]; then'
echo '  true' # Keep the GRUB block valid before any ISO has been prepared.
while read -r folder; do
	[[ -f ${folder}/boot/linux26 && -f ${folder}/boot/initrd.img && -f ${folder}/install.iso ]] || continue
	base="${GRUB_PATH}/${folder}"
	grub_linux_entry \
		"Install Proxmox VE ${folder#proxmox-ve_} (Terminal UI)" \
		"${base}/boot/linux26" \
		"${base}/boot/initrd.img newc:/proxmox.iso:${base}/install.iso" \
		"ramdisk_size=16777216 rw quiet splash=silent proxtui"
done < <(printf '%s\n' proxmox-ve_* | sort -Vr)
echo 'else'
grub_menu_sep 'Proxmox VE network installation requires x86-64 UEFI'
echo 'fi'
