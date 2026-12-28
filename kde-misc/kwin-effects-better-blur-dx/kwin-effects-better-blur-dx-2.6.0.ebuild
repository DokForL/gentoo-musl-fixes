# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {20..24} )

inherit ecm flag-o-matic llvm-r2

DESCRIPTION="Fork of KWin's blur effect with force blur and bug fixes"
HOMEPAGE="https://github.com/xarblu/kwin-effects-better-blur-dx"
SRC_URI="https://github.com/xarblu/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3"
SLOT="0"
IUSE="werror"
KEYWORDS="~amd64"

# compiled against KWin's private ABI: rebuild after every kde-plasma/kwin update
DEPEND="
	dev-qt/qtbase:6[dbus,gui,network,opengl,widgets]
	dev-qt/qtdeclarative:6
	kde-frameworks/kcmutils:6
	kde-frameworks/kcolorscheme:6
	kde-frameworks/kconfig:6
	kde-frameworks/kconfigwidgets:6
	kde-frameworks/kcoreaddons:6
	kde-frameworks/ki18n:6
	kde-frameworks/kwidgetsaddons:6
	kde-frameworks/kwindowsystem:6
	kde-plasma/kdecoration:6
	kde-plasma/kwin:6
	media-libs/libepoxy
	x11-libs/libX11
	x11-libs/libxcb
"
RDEPEND="${DEPEND}"
BDEPEND="$(llvm_gen_dep 'llvm-core/clang:${LLVM_SLOT}')"

# build with the clang of the selected LLVM slot
_use_slot_clang() {
	export CC="${CHOST}-clang-${LLVM_SLOT}" CXX="${CHOST}-clang++-${LLVM_SLOT}"
	strip-unsupported-flags
}

pkg_setup() {
	llvm-r2_pkg_setup
	ecm_pkg_setup
}

src_prepare() {
	# warning fixes, only for warnings-as-errors builds
	if use werror && [[ -d ${FILESDIR}/werror ]]; then
		eapply "${FILESDIR}"/werror
	fi
	ecm_src_prepare
}

src_configure() {
	_use_slot_clang
	local mycmakeargs=( -DBBDX_X11=OFF
		-DCMAKE_COMPILE_WARNING_AS_ERROR=$(usex werror) )
	ecm_src_configure
}
