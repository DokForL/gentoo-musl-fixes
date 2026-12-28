# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

KFMIN=6.0.0
QTMIN=6.6.0
inherit ecm gmf

DESCRIPTION="Plasma 6 applet to show window buttons in panels (provides org.kde.appletdecoration)"
HOMEPAGE="https://github.com/moodyhunter/applet-window-buttons6"
SRC_URI="https://github.com/moodyhunter/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-2+"
SLOT="6"
KEYWORDS="~amd64"

DEPEND="
	>=dev-qt/qtbase-${QTMIN}:6[dbus,gui,widgets]
	>=dev-qt/qtdeclarative-${QTMIN}:6
	>=kde-frameworks/kcolorscheme-${KFMIN}:6
	>=kde-frameworks/kconfigwidgets-${KFMIN}:6
	>=kde-frameworks/kcoreaddons-${KFMIN}:6
	>=kde-frameworks/kdeclarative-${KFMIN}:6
	>=kde-frameworks/ki18n-${KFMIN}:6
	>=kde-frameworks/kcmutils-${KFMIN}:6
	>=kde-frameworks/kpackage-${KFMIN}:6
	>=kde-frameworks/kservice-${KFMIN}:6
	>=kde-frameworks/ksvg-${KFMIN}:6
	>=kde-plasma/kdecoration-6.2.90:6
	>=kde-plasma/libplasma-6.0.0:6
"
# the QML imports these at run time
RDEPEND="${DEPEND}
	>=kde-frameworks/kirigami-${KFMIN}:6
	>=kde-frameworks/kitemmodels-${KFMIN}:6
	kde-plasma/plasma-workspace:6
"
IUSE="werror"

# current KWin headers need C++20
PATCHES=( "${FILESDIR}"/cxx20.patch )

pkg_setup() {
	gmf_pkg_setup
	ecm_pkg_setup
}

src_configure() {
	gmf_setup_compiler
	local mycmakeargs=( -DCMAKE_COMPILE_WARNING_AS_ERROR=$(usex werror) )
	ecm_src_configure
}

src_prepare() {
	# warning fixes, only for warnings-as-errors builds
	if use werror; then
		eapply "${FILESDIR}"/werror
	fi
	# replacements for deprecated code that does not warn
	if use specified-edits; then
		eapply "${FILESDIR}"/specified-edits
	fi
	# after the warning fixes, so its CMake version check sees them
	ecm_src_prepare
}
