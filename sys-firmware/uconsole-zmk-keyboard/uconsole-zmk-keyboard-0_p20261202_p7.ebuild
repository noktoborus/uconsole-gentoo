# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="ZMK firmware for the stock ClockworkPi uConsole keyboard"
HOMEPAGE="https://github.com/noktoborus/uconsole-zmk-keyboard"

MY_COMMIT="32ee089b7acd9a1c213b528fb7c4260284cc10f1"
FIRMWARE_TAG="firmware-2026.12.02.7"
SRC_URI="
	${HOMEPAGE}/releases/download/${FIRMWARE_TAG}/zmk.bin -> ${P}.bin
	${HOMEPAGE}/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz
"
S="${WORKDIR}/${PN}-${MY_COMMIT}"

LICENSE="Apache-2.0 BSD MIT"
SLOT="0"
KEYWORDS="amd64 arm64"
IUSE="sway-galax"

RDEPEND="
	app-mobilephone/dfu-util
	sway-galax? ( gui-wm/sway )
"

src_unpack() {
	unpack "${P}.tar.gz"
}

src_install() {
	insinto /usr/share/uconsole-zmk-keyboard
	newins "${DISTDIR}/${P}.bin" zmk.bin
	dobin "${FILESDIR}/uconsole-keyboard-flash"
	dodoc README.md
	docinto guides
	docompress -x "/usr/share/doc/${PF}/guides"
	dodoc docs/*.md docs/keymap.svg
	if use sway-galax; then
		insinto /etc/sway/config.d
		doins "${FILESDIR}/60-uconsole-zmk-keyboard.conf"
	fi
}
