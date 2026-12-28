# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit ecm

DESCRIPTION="Fork of KWin's blur effect with force blur and bug fixes"
HOMEPAGE="https://github.com/xarblu/kwin-effects-better-blur-dx"
SRC_URI="https://github.com/xarblu/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3"
SLOT="0"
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

src_configure() {
	local mycmakeargs=( -DBBDX_X11=OFF )
	ecm_src_configure
}
