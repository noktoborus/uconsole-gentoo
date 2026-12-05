EAPI=8

inherit meson

DESCRIPTION="Type text and send keystrokes in Wayland"
HOMEPAGE="https://github.com/atx/wtype"
SRC_URI="https://github.com/atx/wtype/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 arm64"

RDEPEND="
	dev-libs/wayland
	x11-libs/libxkbcommon
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
"

src_prepare() {
	default

	# Use the release version in source archives.
	sed -i \
		-e "s/version: '0.4'/version: '${PV}'/" \
		-e "/^git = find_program(/,/^endif$/c\\add_project_arguments('-DVERSION=\"@0@\"'.format(meson.project_version()), language: 'c')" \
		meson.build || die
}
