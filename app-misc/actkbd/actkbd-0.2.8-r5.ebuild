# Copyright 1999-2021 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit linux-info systemd toolchain-funcs udev

DESCRIPTION="A keyboard shortcut daemon"
HOMEPAGE="http://users.softlab.ece.ntua.gr/~thkala/projects/actkbd/"
SRC_URI="http://users.softlab.ece.ntua.gr/~thkala/projects/actkbd/files/${P}.tar.bz2"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="amd64 arm64 x86"
IUSE="uconsole"
REQUIRED_USE="uconsole"

RDEPEND="
	uconsole? (
		media-video/wireplumber
		sys-apps/systemd
		sys-apps/util-linux[pam]
		!app-config/wireplumber-sway
	)
"

CONFIG_CHECK="~INPUT_EVDEV"

PATCHES=(
	"${FILESDIR}"/${PN}-0.2.7-amd64.patch
)

src_compile() {
	emake CFLAGS="${CFLAGS}" CC="$(tc-getCC)"
}

src_install() {
	dobin actkbd
	dodoc AUTHORS ChangeLog FAQ README TODO

	docinto samples
	dodoc samples/actkbd.conf

	newconfd "${FILESDIR}"/${PN}.confd ${PN}
	newinitd "${FILESDIR}"/${PN}.initd ${PN}
	if use uconsole; then
		insinto /etc
		doins "${FILESDIR}/actkbd-brightness.conf"
		exeinto /usr/libexec
		doexe "${FILESDIR}/actkbd-uconsole-backlight" "${FILESDIR}/actkbd-uconsole-volume"
		systemd_dounit "${FILESDIR}/uconsole-keys@.service"
		udev_dorules "${FILESDIR}/90-uconsole-keys.rules"
	fi
}

pkg_postinst() {
	udev_reload
	if use uconsole; then
		elog "The brightness and volume keys start when udev detects the uConsole keyboard.
		elog "After upgrading from the brightness-only service, reboot to start the new service.""
	fi
	elog
	elog "System-wide configuration file is /etc/actkbd.conf."
	elog "Use actkbd.conf from usr/share/doc/${PF}/samples as a template."
	elog "You need to create the config and set right input device from"
	elog "/dev/input/event* in /etc/conf.d/actkbd"
	elog
	elog "To obtain keycodes for pressed combinations/keys just run:"
	elog "  # actkbd -s -d /dev/input/event<MYDEVICENUMBER>"
}

pkg_postrm() {
	udev_reload
}
