# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {20..24} )

inherit flag-o-matic llvm-r2 toolchain-funcs

DESCRIPTION="Run NVIDIA's proprietary driver on musl: lock shim, musl loader patches, driver hook"
HOMEPAGE="https://github.com/chimera-linux/cports/pull/6531"
S="${WORKDIR}"

LICENSE="BSD-2 MIT"
SLOT="0"
IUSE="werror"
KEYWORDS="-* ~amd64"

RDEPEND="
	dev-util/patchelf
	sys-apps/file
	sys-libs/gcompat
"
BDEPEND="$(llvm_gen_dep 'llvm-core/clang:${LLVM_SLOT}')"

pkg_pretend() {
	use elibc_musl || die "${PN} is only for musl systems"
}

# build with the clang of the selected LLVM slot
_use_slot_clang() {
	export CC="${CHOST}-clang-${LLVM_SLOT}" CXX="${CHOST}-clang++-${LLVM_SLOT}"
	strip-unsupported-flags
}

src_prepare() {
	cp "${FILESDIR}"/libnvcompat.c . || die
	# warning fixes, only for warnings-as-errors builds
	if use werror && [[ -d ${FILESDIR}/werror ]]; then
		eapply "${FILESDIR}"/werror
	fi
	eapply_user
}

src_compile() {
	_use_slot_clang
	$(tc-getCC) ${CPPFLAGS} ${CFLAGS} ${LDFLAGS} -Wall $(usev werror -Werror) -fPIC -shared \
		-Wl,-soname,libnvcompat.so libnvcompat.c -o libnvcompat.so || die
}

src_install() {
	dolib.so libnvcompat.so

	# picked up by Portage every time musl is rebuilt or updated
	insinto /etc/portage/patches/sys-libs/musl
	doins "${FILESDIR}"/0100-ldso-dynlink-add-ifunc-support.patch
	doins "${FILESDIR}"/0101-ldso-nvidia-static-tls.patch

	insinto /etc/portage/env/x11-drivers
	newins "${FILESDIR}"/nvidia-drivers.hook nvidia-drivers
	insinto /etc/portage/env/sys-libs
	newins "${FILESDIR}"/gcompat.env gcompat
}

pkg_postinst() {
	elog "After a change to this package, rebuild in this order:"
	elog "  emerge --oneshot sys-libs/musl sys-libs/gcompat x11-drivers/nvidia-drivers"
}
