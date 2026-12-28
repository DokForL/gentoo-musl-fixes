# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# @ECLASS: gmf.eclass
# @MAINTAINER:
# gentoo-musl-fixes
# @SUPPORTED_EAPIS: 8
# @BLURB: compiler cache detection and the specified-edits USE flag
# @DESCRIPTION:
# Call gmf_pkg_setup in pkg_setup and gmf_setup_compiler before building.

case ${EAPI} in
	8) ;;
	*) die "${ECLASS}: EAPI ${EAPI:-0} not supported" ;;
esac

if [[ ! ${_GMF_ECLASS} ]]; then
_GMF_ECLASS=1

LLVM_COMPAT=( {20..24} )
LLVM_OPTIONAL=1

inherit flag-o-matic llvm-r2 toolchain-funcs

IUSE="specified-edits"
REQUIRED_USE="specified-edits? ( ${LLVM_REQUIRED_USE} )"
BDEPEND="specified-edits? ( $(llvm_gen_dep 'llvm-core/clang:${LLVM_SLOT}') )"

gmf_pkg_setup() {
	if use specified-edits; then
		llvm-r2_pkg_setup
	fi
}

# Use ccache or sccache if the user has set one up for Portage.
_gmf_setup_cache() {
	if has ccache ${FEATURES} && [[ -d ${BROOT}/usr/lib/ccache/bin ]]; then
		# llvm eclasses can put the real compiler ahead of the wrappers
		export PATH="${BROOT}/usr/lib/ccache/bin:${PATH}"
	elif [[ -n ${SCCACHE_DIR} ]] && type -P sccache >/dev/null; then
		local tool=$(tc-getCXX)
		# already wrapped, by name or through a symlink in PATH
		[[ ${tool} == *sccache* || $(readlink -f "$(type -P "${tool%% *}")") == */sccache ]] && return
		if has cmake ${INHERITED}; then
			# CMake does not accept "sccache clang++" as a compiler
			export CMAKE_C_COMPILER_LAUNCHER=sccache CMAKE_CXX_COMPILER_LAUNCHER=sccache
		else
			export CC="sccache $(tc-getCC)" CXX="sccache ${tool}"
		fi
		# one server per build: a server outlives the temporary directory it started in
		export SCCACHE_SERVER_UDS=${SCCACHE_SERVER_UDS:-"\\x00sccache-${PF}-$(stat -c %i "${T}")"}
		addwrite "${SCCACHE_DIR}"
	fi
}

gmf_setup_compiler() {
	if use specified-edits; then
		export CC="${CHOST}-clang-${LLVM_SLOT}" CXX="${CHOST}-clang++-${LLVM_SLOT}"
		strip-unsupported-flags
	fi
	_gmf_setup_cache
}

fi
