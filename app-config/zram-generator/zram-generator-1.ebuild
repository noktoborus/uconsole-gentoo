# A swap in compressed memory of 1.5 GiB, zstd (zram-generator).

EAPI=8

inherit systemd

DESCRIPTION="A swap of 1.5 GiB in compressed memory"
HOMEPAGE="https://github.com/noktoborus/uconsole-gentoo"
S=${WORKDIR}

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="amd64 arm64"

RDEPEND="
	sys-apps/zram-generator
"

src_install() {
	local systemd_dir
	systemd_dir=$(systemd_get_utildir)
	insinto "${systemd_dir#"${EPREFIX}"}"/zram-generator.conf.d
	newins "${FILESDIR}"/zram-generator.conf 50-uconsole.conf
}
