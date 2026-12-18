# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit mount-boot toolchain-funcs

DESCRIPTION="Arm Trusted Firmware for Raspberry Pi 5 and Compute Module 5"
HOMEPAGE="https://github.com/raspberrypi/arm-trusted-firmware"
MY_COMMIT="3b8ca2728e9869e2a299104766c42cad3310ea01"
SRC_URI="https://github.com/raspberrypi/arm-trusted-firmware/archive/${MY_COMMIT}.tar.gz -> ${PN}-${PV}.tar.gz"
S="${WORKDIR}/arm-trusted-firmware-${MY_COMMIT}"

LICENSE="BSD"
SLOT="0"
KEYWORDS="arm64"

# Use the TF-A compiler and linker defaults for each platform.
src_compile() {
	local -a makeargs=(
		DEBUG=0
		CFLAGS=
		LDFLAGS=
		CROSS_COMPILE="${CHOST}-"
		HOSTCC="$(tc-getBUILD_CC)"
		BUILD_STRING="${P}"
	)

	emake PLAT=rpi5 "${makeargs[@]}" bl31
}

src_install() {
	insinto /boot
	newins build/rpi5/release/bl31.bin bl31-rpi5.bin
}

pkg_postinst() {
	mount-boot_pkg_postinst

	elog "To use Arm Trusted Firmware, add these lines to /boot/config.txt:"
	elog ""
	elog "[pi5]"
	elog "armstub=bl31-rpi5.bin"
	elog "[all]"
	elog ""
	elog "Replace any existing armstub setting for this board before rebooting."
	elog "To restore the default armstub, remove the armstub line and reboot."
}
