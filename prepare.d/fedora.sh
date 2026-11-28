#!/bin/bash
#root: fedora

set -eo pipefail
source functions.sh
cd "${LOCAL_PATH}" || exit 1

temp[work]=$(mktemp -d .prepare.XXXXXXXX)
work=${temp[work]}
curl -fsSL https://fedoraproject.org/releases.json -o "${work}/releases.json"
jq -er '
	.[] | select(.variant == "Workstation" and .subvariant == "Workstation" and .arch == "x86_64")
	| select((.version | test("^[0-9]+$")) and (.link | endswith(".iso")))
	| [.version, .link, .sha256] | @tsv
' "${work}/releases.json" > "${work}/images" || panick 'Cannot read stable Fedora Workstation ISOs from releases.json'

while IFS=$'\t' read -r version link sha256; do
	path=${link#*/releases/}
	[[ "${path}" == "${version}/"* && "${sha256}" =~ ^[[:xdigit:]]{64}$ ]] || panick "Invalid Fedora ISO metadata: ${link}"

	# Keep the cache names used for both Live-x86_64-V-R.iso and Live-V-R.x86_64.iso.
	build=${path##*/}
	build=${build%.iso}
	build=${build%.x86_64}
	build=${build##*-}
	[[ "${build}" =~ ^[0-9]+(\.[0-9]+)*$ ]] || build=${sha256}
	target="Workstation_Live_${version}_${build}"
	if [[ -d "${target}" ]]; then
		echo "Already exists: ${target}"
	else
		url="${FEDORA_MIRROR%/}/releases/${path}"
		echo "Preparing ${url}"
		curl -fsSL "${url}" -o "${work}/live.iso"
		printf '%s  %s\n' "${sha256}" "${work}/live.iso" | sha256sum --check
		mkdir "${work}/${target}"
		bsdtar -xf "${work}/live.iso" -C "${work}/${target}"
		mv -T "${work}/${target}" "${target}" || [[ -d "${target}" ]]
	fi
	printf '%s\t%s\n' "${version}" "${build}" >> "${work}/release-list"
done < "${work}/images"

mv "${work}/release-list" release-list

# vim: set ts=4 sw=4 sts=4 noexpandtab nosta:
