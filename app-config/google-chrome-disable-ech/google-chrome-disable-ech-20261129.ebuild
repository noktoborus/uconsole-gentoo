# Google Chrome: ECH off by a policy

EAPI=8

DESCRIPTION="Google Chrome: ECH switch to off"
HOMEPAGE="https://github.com/noktoborus/uconsole-gentoo"
S=${WORKDIR}

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="amd64 arm64"

PDEPEND="www-client/google-chrome"

src_install() {
	insinto /etc/opt/chrome/policies/managed/
	doins "${FILESDIR}"/disable_ech.json
}
