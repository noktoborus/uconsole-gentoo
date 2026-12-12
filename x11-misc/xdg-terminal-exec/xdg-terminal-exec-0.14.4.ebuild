# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Run commands in the preferred terminal emulator"
HOMEPAGE="https://github.com/Vladimir-csp/xdg-terminal-exec"
SRC_URI="https://codeload.github.com/Vladimir-csp/${PN}/tar.gz/refs/tags/v${PV} -> ${P}.tar.gz"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="amd64 arm64"

BDEPEND="app-text/scdoc"

src_install() {
	emake DESTDIR="${D}" prefix="${EPREFIX}/usr" install
	einstalldocs
}
