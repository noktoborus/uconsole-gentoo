# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="ZMK firmware for the stock ClockworkPi uConsole keyboard"
HOMEPAGE="https://github.com/noktoborus/uconsole-zmk-keyboard"

MY_COMMIT="8d71b1016e009a8c6f6d18870a733a7b72349332"
FIRMWARE_TAG="firmware-2026.12.26.15"
SRC_URI="
	${HOMEPAGE}/releases/download/${FIRMWARE_TAG}/zmk.bin -> ${P}.bin
	${HOMEPAGE}/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz
"
S="${WORKDIR}/${PN}-${MY_COMMIT}"

LICENSE="Apache-2.0 BSD MIT"
SLOT="0"
KEYWORDS="amd64 arm64"

RDEPEND="app-mobilephone/dfu-util"

src_unpack() {
	unpack "${P}.tar.gz"
}

# The release provides zmk.bin. The source archive supplies the docs.
src_compile() { :; }

src_install() {
	insinto /usr/share/uconsole-zmk-keyboard
	newins "${DISTDIR}/${P}.bin" zmk.bin
	dobin "${FILESDIR}/uconsole-keyboard-flash"
	dodoc README.md
	docinto guides
	docompress -x "/usr/share/doc/${PF}/guides"
	dodoc docs/*.md docs/keymap.svg
}
