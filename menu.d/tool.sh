#!/bin/bash
#menu: Tools
#root: tool

source functions.sh

do_memtest() {
	[[ -d "${LOCAL_PATH}/memtest" ]] || return 0
	cd "${LOCAL_PATH}/memtest" || return 1
	local dir prefix=""
	while read -r dir; do
		if [[ -s "${dir}/memtest.bin" && -s "${dir}/memtest.efi" ]]; then
			prefix="${dir}/"
			break
		fi
	done < <(printf '%s\n' v[0-9]* | sort -Vr)

	if [[ -f "${prefix}memtest.efi" ]]; then
		cat <<- EOF
			if [ \$grub_platform = efi -a \$grub_cpu = x86_64 ]; then
			  menuentry 'Memtest86+ (EFI)' {
			    echo 'Loading...'
			    chainloader ${GRUB_PATH}/memtest/${prefix}memtest.efi
			  }
			fi
		EOF
	fi

	if [[ -f "${prefix}memtest.bin" ]]; then
		cat <<- EOF
			if [ \$grub_platform = pc ]; then
			  menuentry 'Memtest86+ (BIOS)' {
			    echo 'Loading...'
			    linux16 ${GRUB_PATH}/memtest/${prefix}memtest.bin
			}
			fi
		EOF
	fi
}

do_uefishell() {
	[[ -d "${PXE_LOCAL_ROOT}/archlinux" ]] || return 0
	cd "${PXE_LOCAL_ROOT}/archlinux" || return 1
	local latest=$(ls | sort -ru | head -n1)

	efipath="${latest}/EFI/BOOT/BOOTx64.EFI"
	if [[ -f "${efipath}" ]]; then
		relpath=$(realpath --relative-to="${PXE_LOCAL_ROOT}" "${efipath}")
		cat <<- EOF
				if [ \$grub_platform = efi ]; then
				  menuentry 'UEFI Shell' {
				    echo 'Loading...'
				    chainloader $(url2grub "${PXE_HTTP_ROOT}/${relpath}")
			    }
				fi
			EOF
	fi
}

do_memtest
do_uefishell

# vim: set ts=4 sw=4 sts=4 noexpandtab nosta:
