EAPI=8
RUST_MIN_VER="1.83.0"

CRATES="
	base64@0.22.1
	${PN}@${PV}
"

inherit cargo

DESCRIPTION="Copy text to the terminal clipboard over OSC 52"
HOMEPAGE="https://github.com/fewwan/osc52copy"
SRC_URI="${CARGO_CRATE_URIS}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 arm64"

src_configure() {
	cargo_src_configure --locked
}
