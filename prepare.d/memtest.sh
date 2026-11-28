#!/bin/bash
#root: tool/memtest

source functions.sh
cd "${LOCAL_PATH}" || exit 1

base=https://memtest.org/download
page=$(curl -fsSL https://memtest.org/)
release_regex='href="/download/v([0-9]+(\.[0-9]+)+)/mt86plus_[0-9.]+\.binaries\.zip"'
[[ "${page}" =~ ${release_regex} ]] || panick 'Memtest86+ binary release not found'
version=${BASH_REMATCH[1]}
release="v${version}"
if [[ -s "${release}/memtest.bin" && -s "${release}/memtest.efi" ]]; then
	echo "Already prepared Memtest86+ ${version}"
	exit 0
fi

temp[work]=$(mktemp -d .prepare.XXXXXXXX)
work=${temp[work]}
archive="${release}/mt86plus_${version}.binaries.zip"
echo "Preparing Memtest86+ ${version}"
curl -fsSL "${base}/${release}/sha256sum.txt" -o "${work}/sha256sum.txt"
digest=$(awk -v archive="${archive}" '$2 == archive { print $1 }' "${work}/sha256sum.txt")
[[ "${digest}" =~ ^[[:xdigit:]]{64}$ ]] || panick "Missing checksum for ${archive}"
curl -fsSL "${base}/${archive}" -o "${work}/binaries.zip"
printf '%s  %s\n' "${digest}" "${work}/binaries.zip" | sha256sum --check

prefix="mt86p_${version//./}"
bsdtar -xOf "${work}/binaries.zip" "${prefix}_i586" > "${work}/memtest.bin"
bsdtar -xOf "${work}/binaries.zip" "${prefix}_x86_64" > "${work}/memtest.efi"
[[ -s "${work}/memtest.bin" && -s "${work}/memtest.efi" ]] || panick 'Empty Memtest86+ binary'
mkdir -p "${release}"
mv "${work}/memtest.bin" "${work}/memtest.efi" "${release}/"

# vim: set ts=4 sw=4 sts=4 noexpandtab nosta:
