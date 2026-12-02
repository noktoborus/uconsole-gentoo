# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit mount-boot toolchain-funcs

DESCRIPTION="Arm Trusted Firmware for Raspberry Pi Compute Module 4 and 5"
HOMEPAGE="https://github.com/raspberrypi/arm-trusted-firmware"
# The parent of the CPU hotplug patch in Raspberry Pi TF-A PR 2.
MY_COMMIT="96922f8b04da6d00f84cc6e92cab1aecdfa5d781"
SRC_URI="https://github.com/raspberrypi/arm-trusted-firmware/archive/${MY_COMMIT}.tar.gz -> ${PN}-${PV}.tar.gz"
S="${WORKDIR}/arm-trusted-firmware-${MY_COMMIT}"

LICENSE="BSD"
SLOT="0"
KEYWORDS="arm64"
IUSE="cm4 +cm5"
REQUIRED_USE="|| ( cm4 cm5 )"

PATCHES=( "${FILESDIR}/0002-rpi5-support-cpu-hotplug.patch" )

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

	if use cm4; then
		emake PLAT=rpi4 "${makeargs[@]}" bl31
	fi
	if use cm5; then
		emake PLAT=rpi5 "${makeargs[@]}" bl31
	fi
}

src_install() {
	insinto /boot
	if use cm4; then
		newins build/rpi4/release/bl31.bin bl31-cm4.bin
	fi
	if use cm5; then
		newins build/rpi5/release/bl31.bin bl31-cm5.bin
	fi
}

pkg_postinst() {
	mount-boot_pkg_postinst

	elog "To use Arm Trusted Firmware, add these lines to /boot/config.txt:"
	elog ""
	if use cm4; then
		elog "[pi4]"
		elog "armstub=bl31-cm4.bin"
		elog "arm_64bit=1"
		elog "enable_gic=1"
		elog "enable_uart=1"
	fi
	if use cm5; then
		elog "[pi5]"
		elog "armstub=bl31-cm5.bin"
	fi
	elog "[all]"
	elog ""
	elog "Replace any existing armstub setting for this board and reboot."
	elog "To restore the default armstub, remove the armstub line and reboot."
}
