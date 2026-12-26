# Copyright 2020-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson systemd verify-sig

DESCRIPTION="Apply display profiles when Wayland outputs change"
HOMEPAGE="https://gitlab.freedesktop.org/emersion/kanshi"
SRC_URI="https://gitlab.freedesktop.org/emersion/${PN}/-/releases/v${PV}/downloads/${P}.tar.gz
	https://gitlab.freedesktop.org/emersion/${PN}/-/releases/v${PV}/downloads/${P}.tar.gz.sig"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="systemd varlink"

DEPEND="
	dev-libs/json-c:=
	dev-libs/libscfg:=
	dev-libs/wayland
	varlink? ( dev-libs/vali )
"
RDEPEND="
	${DEPEND}
	systemd? ( >=sys-process/procps-4.0.3 )
"
BDEPEND="
	>=app-text/scdoc-1.9.3
	dev-libs/wayland-protocols
	dev-util/wayland-scanner
	virtual/pkgconfig
	varlink? ( dev-libs/vali )
	verify-sig? ( sec-keys/openpgp-keys-emersion )
"

VERIFY_SIG_OPENPGP_KEY_PATH="/usr/share/openpgp-keys/emersion.asc"

src_configure() {
	local emesonargs=(
		-Dman-pages=enabled
		$(meson_feature varlink ipc)
	)
	meson_src_configure
}

src_install() {
	meson_src_install
	if use systemd; then
		local userdir sleepdir
		userdir=$(systemd_get_userunitdir)
		systemd_douserunit "${FILESDIR}/kanshi.service"
		dosym -r "${userdir#"${EPREFIX}"}/kanshi.service" \
			/etc/systemd/user/graphical-session.target.wants/kanshi.service

		sleepdir=$(systemd_get_sleepdir)
		exeinto "${sleepdir#"${EPREFIX}"}"
		doexe "${FILESDIR}/kanshi-reload"
	fi
}
