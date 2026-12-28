# Applies the patches shipped with this profile after each package's src_prepare.
# Child profiles add their own directory to GMF_PATCH_DIRS.
GMF_PATCH_DIRS=( "${BASH_SOURCE[0]%/*}/patches" )

post_src_prepare() {
	local dir patch mine
	for dir in "${GMF_PATCH_DIRS[@]}"; do
		for patch in "${dir}/${CATEGORY}/${PN}"/*.patch; do
			[[ -f ${patch} ]] || continue
			# a patch of the same name in /etc/portage/patches takes priority
			mine=( "${PORTAGE_CONFIGROOT%/}/etc/portage/patches/${CATEGORY}/${PN}"*/"${patch##*/}" )
			[[ -e ${mine[0]} ]] && continue
			# never block an update: skip a patch that no longer applies
			if patch -p1 -d "${S}" -f -s --dry-run < "${patch}" >/dev/null 2>&1; then
				pushd "${S}" >/dev/null || die
				eapply "${patch}"
				popd >/dev/null || die
			else
				ewarn "gentoo-musl-fixes: ${patch##*/} no longer applies to ${PF}, skipped"
			fi
		done
	done
}
