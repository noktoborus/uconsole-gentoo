EAPI=8

inherit mount-boot

DESCRIPTION="Prebuilt kernel for the ClockworkPi uConsole"
HOMEPAGE="https://github.com/noktoborus/uconsole-gentoo"
release_url="${HOMEPAGE}/releases/download/uconsole-pi-kernel-${PVR}"
SRC_URI="
	cm4? (
		${release_url}/kernel-cm4-${PVR}.tar.xz
		${release_url}/kernel-devel-cm4-${PVR}.tar.xz
	)
	cm5? (
		${release_url}/kernel-cm5-${PVR}.tar.xz
		${release_url}/kernel-devel-cm5-${PVR}.tar.xz
	)
"
S=${WORKDIR}

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="arm64"
IUSE="cm5 cm4 cm5-16k"
REQUIRED_USE="|| ( cm4 cm5 ) cm5-16k? ( cm5 )"
# Host tools in the module build trees must remain as shipped.
RESTRICT="binchecks mirror strip test"

RDEPEND="
	>=sys-libs/glibc-2.38
	!sys-kernel/uconsole-pi-kernel
	sys-boot/uconsole-pi-firmware[cm4?,cm5?]
"

src_unpack() {
	# With both boards selected, keep the CM5 copy of the shared files
	# and its 4 KiB /usr/src/linux link.
	local board
	for board in cm4 cm5; do
		use "${board}" || continue
		unpack "kernel-${board}-${PVR}.tar.xz" "kernel-devel-${board}-${PVR}.tar.xz"
	done
}

src_install() {
	if ! use cm5-16k; then
		rm -rf -- boot/kernel_2712_16k.img lib/modules/*-uconsole-cm5-16k \
			usr/src/linux-*-uconsole-cm5-16k || die
	fi
	cp -a boot lib usr "${ED}/" || die
}

pkg_preinst() {
	mount-boot_pkg_preinst

	# On merged-usr systems, /lib/modules resolves under /usr.
	if [[ -L ${EROOT}/lib && ${EROOT}/lib -ef ${EROOT}/usr/lib ]]; then
		local modules
		for modules in "${ED}"/lib/modules/*; do
			ln -sfn "../../../src/linux-${modules##*/}" "${modules}/build" || die
		done
	fi
}
