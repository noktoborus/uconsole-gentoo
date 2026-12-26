# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson verify-sig

DESCRIPTION="Idle management daemon for Wayland"
HOMEPAGE="https://github.com/swaywm/swayidle"
SRC_URI="https://github.com/swaywm/${PN}/releases/download/v${PV}/${P}.tar.gz
	verify-sig? ( https://github.com/swaywm/${PN}/releases/download/v${PV}/${P}.tar.gz.sig )
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 arm64"
IUSE="elogind systemd uconsole"
REQUIRED_USE="
	?? ( elogind systemd )
	uconsole? ( || ( elogind systemd ) )
"

DEPEND="
	dev-libs/wayland
	elogind? ( >=sys-auth/elogind-237[policykit] )
	systemd? ( >=sys-apps/systemd-237[policykit] )
"
RDEPEND="
	${DEPEND}
	uconsole? ( gui-apps/swaylock )
"
BDEPEND="
	app-text/scdoc
	>=dev-util/wayland-scanner-1.14.91
	>=dev-libs/wayland-protocols-1.40
	virtual/pkgconfig
	verify-sig? ( sec-keys/openpgp-keys-emersion )
"
VERIFY_SIG_OPENPGP_KEY_PATH="/usr/share/openpgp-keys/emersion.asc"

src_configure() {
	local emesonargs=(
		-Dman-pages=enabled
		-Dfish-completions=true
		-Dzsh-completions=true
		-Dbash-completions=true
	)
	if use systemd; then
		emesonargs+=( -Dlogind=enabled -Dlogind-provider=systemd )
	elif use elogind; then
		emesonargs+=( -Dlogind=enabled -Dlogind-provider=elogind )
	else
		emesonargs+=( -Dlogind=disabled )
	fi

	meson_src_configure
}

src_install() {
	meson_src_install
	if use uconsole; then
		insinto /etc/swayidle
		doins "${FILESDIR}/config"
		insinto /etc/xdg/autostart
		doins "${FILESDIR}/swayidle-uconsole.desktop"
		exeinto /usr/libexec
		doexe "${FILESDIR}/uconsole-display-power"
	fi
}
