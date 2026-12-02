# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{13..14} )
inherit multiprocessing python-any-r1

DESCRIPTION="ZMK firmware for the stock ClockworkPi uConsole keyboard"
HOMEPAGE="https://github.com/noktoborus/uconsole-zmk-keyboard"

MY_COMMIT="60744fbda02d46140ad273c8060882b0823b5141"
ZMK="08a86e6690e06399334f8f52eca558ff12a09fbd"
ZEPHYR="10ba6d0cb38bc3d258775d27982f707599320085"
CMSIS="d1b8b20b6278615b00e136374540eb1c00dcabe7"
STM32="4fcc3a3f32abe1c4cb76d9d1cef967728dd03908"
LVGL="f1db87ee98f1810328a8419572fa42a3b5f352ae"
SRC_URI="
	${HOMEPAGE}/archive/${MY_COMMIT}.tar.gz -> ${PN}-${PV}.tar.gz
	https://github.com/zmkfirmware/zmk/archive/${ZMK}.tar.gz -> zmk-${ZMK}.tar.gz
	https://github.com/zmkfirmware/zephyr/archive/${ZEPHYR}.tar.gz -> zephyr-${ZEPHYR}.tar.gz
	https://github.com/zephyrproject-rtos/cmsis/archive/${CMSIS}.tar.gz -> cmsis-${CMSIS}.tar.gz
	https://github.com/zmkfirmware/hal_stm32/archive/${STM32}.tar.gz -> hal_stm32-${STM32}.tar.gz
	https://github.com/zmkfirmware/lvgl/archive/${LVGL}.tar.gz -> lvgl-${LVGL}.tar.gz
"
S="${WORKDIR}/${PN}-${MY_COMMIT}"

LICENSE="Apache-2.0 BSD MIT"
SLOT="0"
KEYWORDS="amd64 arm64"
IUSE="sway-galax"

BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-util/gperf
	sys-apps/dtc
	${PYTHON_DEPS}
	$(python_gen_any_dep '
		dev-python/intelhex[${PYTHON_USEDEP}]
		dev-python/packaging[${PYTHON_USEDEP}]
		dev-python/pyelftools[${PYTHON_USEDEP}]
		dev-python/pykwalify[${PYTHON_USEDEP}]
		dev-python/pyyaml[${PYTHON_USEDEP}]
	')
"
RDEPEND="
	app-mobilephone/dfu-util
	sway-galax? ( gui-wm/sway )
"

python_check_deps() {
	python_has_version "dev-python/intelhex[${PYTHON_USEDEP}]" &&
		python_has_version "dev-python/packaging[${PYTHON_USEDEP}]" &&
		python_has_version "dev-python/pyelftools[${PYTHON_USEDEP}]" &&
		python_has_version "dev-python/pykwalify[${PYTHON_USEDEP}]" &&
		python_has_version "dev-python/pyyaml[${PYTHON_USEDEP}]"
}

pkg_setup() {
	python-any-r1_pkg_setup
	command -v arm-none-eabi-gcc >/dev/null ||
		die "Install the arm-none-eabi toolchain with crossdev -t arm-none-eabi."
}

src_unpack() {
	default
	mv "cmsis-${CMSIS}" cmsis || die
	mv "hal_stm32-${STM32}" hal_stm32 || die
	mv "lvgl-${LVGL}" lvgl || die
}

src_configure() {
	local zephyr="${WORKDIR}/zephyr-${ZEPHYR}"
	local modules="${WORKDIR}/cmsis;${WORKDIR}/hal_stm32;${WORKDIR}/lvgl"
	export ZEPHYR_BASE="${zephyr}"
	export ZEPHYR_TOOLCHAIN_VARIANT=cross-compile
	local compiler
	compiler=$(command -v arm-none-eabi-gcc) || die
	export CROSS_COMPILE="${compiler%gcc}"

	cmake -S "${WORKDIR}/zmk-${ZMK}/app" -B "${WORKDIR}/build" -G Ninja \
		-DBOARD=uconsole_keyboard \
		-DPython3_EXECUTABLE="${PYTHON}" \
		-DZephyr_DIR="${zephyr}/share/zephyr-package/cmake" \
		-DZEPHYR_MODULES="${modules}" \
		-DZMK_CONFIG="${S}/config" \
		-DZMK_EXTRA_MODULES="${S}" || die
}

src_compile() {
	ninja -C "${WORKDIR}/build" -j "$(makeopts_jobs)" || die
}

src_install() {
	insinto /usr/share/uconsole-zmk-keyboard
	doins "${WORKDIR}/build/zephyr/zmk.bin"
	dodoc README.md
	docinto guides
	dodoc docs/*.md
	if use sway-galax; then
		insinto /etc/sway/config.d
		doins "${FILESDIR}/60-uconsole-zmk-keyboard.conf"
	fi
}
