# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit linux-info systemd toolchain-funcs

DESCRIPTION="System-wide keyboard remapping daemon"
HOMEPAGE="https://github.com/rvaiya/keyd"
SRC_URI="https://github.com/rvaiya/keyd/archive/v${PV}.tar.gz -> ${P}.tar.gz"
LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 arm64"
IUSE="uconsole"

RDEPEND="
	sys-apps/systemd
	uconsole? (
		app-misc/ddcutil
		media-video/wireplumber
		net-misc/networkmanager[tools,wifi]
		net-wireless/bluez[readline]
		sys-apps/util-linux[pam]
		!app-misc/actkbd[uconsole(-)]
	)
"

CONFIG_CHECK="~INPUT_UINPUT"

src_prepare() {
	if use uconsole; then
		eapply "${FILESDIR}/keyd-command-device.patch"
	fi
	default
}

src_compile() {
	emake CC="$(tc-getCC)" PREFIX=/usr COMMIT="${PV}"
}

src_install() {
	dobin bin/keyd bin/keyd-application-mapper
	doman data/*.1.gz
	dodoc README.md docs/*.md
	docinto examples
	dodoc examples/*

	insinto /usr/share/keyd
	doins -r layouts data/gnome-* data/keyd.compose
	keepdir /etc/keyd

	sed 's|@PREFIX@|/usr|g' keyd.service.in > keyd.service || die
	systemd_dounit keyd.service
	insinto /usr/lib/sysusers.d
	newins data/sysusers.d keyd.conf

	printf '%s\n' uinput > keyd.modules || die
	if use uconsole; then
		systemd_enable_service multi-user.target keyd.service
		printf '%s\n' i2c-dev >> keyd.modules || die
		insinto /etc/keyd
		doins "${FILESDIR}/uconsole.conf"
		exeinto /usr/libexec
		doexe "${FILESDIR}/uconsole-backlight" "${FILESDIR}/uconsole-volume"
		doexe "${FILESDIR}/uconsole-user" "${FILESDIR}/uconsole-radio"
		insinto /usr/libexec
		doins "${FILESDIR}/uconsole-seat.sh"
	fi
	insinto /usr/lib/modules-load.d
	newins keyd.modules keyd.conf
}

pkg_postinst() {
	if use uconsole; then
		ewarn "With /etc/keyd/uconsole.conf, anyone can turn on Wi-Fi or Bluetooth before login."
		ewarn "Turning either off requires an active local login with LockedHint=no."
		ewarn "If the locker does not set LockedHint, these keys still work while locked."
		ewarn "Volume and brightness keys do not check LockedHint."
		ewarn "The uConsole ZMK keymap uses these shortcuts."
		ewarn "  Fn+W (F18) toggles Wi-Fi. Fn+B (F19) toggles Bluetooth."
		ewarn "  Volume lowers the volume. Shift+Volume raises it."
		ewarn "  Fn+Volume mutes or unmutes the default audio output."
		ewarn "  Fn+Comma lowers screen brightness. Fn+Period raises it."
	fi
}
