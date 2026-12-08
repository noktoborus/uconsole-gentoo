# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson

DESCRIPTION="Wayland kiosk compositor"
HOMEPAGE="https://github.com/cage-kiosk/cage"
SRC_URI="https://github.com/cage-kiosk/cage/archive/v${PV}.tar.gz -> ${P}.tar.gz"
LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 arm64"

RDEPEND="
	dev-libs/wayland
	gui-libs/wlroots:0.20=[drm,libinput,session]
	x11-libs/libxkbcommon
"
DEPEND="${RDEPEND}"
BDEPEND="
	app-text/scdoc
	virtual/pkgconfig
"

PATCHES=( "${FILESDIR}/${P}-drm-panel-orientation.patch" )

src_configure() {
	local emesonargs=( -Dman-pages=enabled )
	meson_src_configure
}
