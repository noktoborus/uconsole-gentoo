# Sway on the uConsole for each user: the panel turned (DSI-1 of the CM4,
# DSI-2 of the CM5) and sway-session.target, which runs /etc/xdg/autostart.

EAPI=8

inherit systemd

DESCRIPTION="Sway on the uConsole: the panel and the systemd session"
HOMEPAGE="https://github.com/noktoborus/uconsole-gentoo"
S=${WORKDIR}

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="amd64 arm64"

RDEPEND="
	gui-wm/sway
	sys-apps/systemd
"

src_install() {
	insinto /etc/sway/config.d
	doins "${FILESDIR}"/40-uconsole-output.conf "${FILESDIR}"/50-uconsole.conf
	systemd_douserunit "${FILESDIR}"/sway-session.target
}
