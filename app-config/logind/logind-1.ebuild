# logind acts on the short press of the power key only: it powers off.
# Every other key, the lid and the idle state are ignored by logind.

EAPI=8

inherit systemd

DESCRIPTION="logind acts on the power key only: a press powers off"
HOMEPAGE="https://github.com/noktoborus/uconsole-gentoo"
S=${WORKDIR}

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="amd64 arm64"

RDEPEND="
	sys-apps/systemd
"

src_install() {
	local systemd_dir
	systemd_dir=$(systemd_get_utildir)
	insinto "${systemd_dir#"${EPREFIX}"}"/logind.conf.d
	newins "${FILESDIR}"/logind.conf 50-uconsole.conf
}
