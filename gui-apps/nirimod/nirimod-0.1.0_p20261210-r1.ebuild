EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{12..14} )

inherit desktop distutils-r1 xdg

NIRIMOD_COMMIT="1638dca9e4193ae62dfae579c5855cb1d29bd6f1"
DESCRIPTION="Graphical configuration editor for Niri"
HOMEPAGE="https://github.com/srinivasr/nirimod"
SRC_URI="https://github.com/srinivasr/nirimod/archive/${NIRIMOD_COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/nirimod-${NIRIMOD_COMMIT}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 arm64"

RDEPEND="
	dev-python/pygobject:3[cairo,${PYTHON_USEDEP}]
	gui-libs/gtk:4[introspection,wayland]
	gui-libs/libadwaita:1[introspection]
	gui-wm/niri
	x11-libs/libxkbcommon
	x11-misc/xkeyboard-config
	x11-themes/hicolor-icon-theme
"

PATCHES=( "${FILESDIR}/nirimod-format-kdl.patch" )

src_install() {
	distutils-r1_src_install
	newicon -s scalable data/nirimod.svg io.github.nirimod.svg
	domenu "${FILESDIR}/io.github.nirimod.desktop"
}
