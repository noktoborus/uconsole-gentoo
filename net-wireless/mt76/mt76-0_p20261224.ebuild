EAPI=8

inherit linux-mod-r1 multiprocessing udev

MY_COMMIT=6bcbbb27c027cc8e4c1f5f567631ced242ab22ed
DESCRIPTION="External MediaTek MT7921 USB Wi-Fi driver"
HOMEPAGE="https://github.com/morrownr/mt76"
SRC_URI="https://github.com/morrownr/mt76/archive/${MY_COMMIT}.tar.gz -> mt76-${MY_COMMIT}.tar.gz"
S="${WORKDIR}/mt76-${MY_COMMIT}"

LICENSE="BSD"
SLOT="0"
KEYWORDS="amd64 arm64"

DEPEND+=" virtual/udev"
RDEPEND+="
	sys-apps/sg3_utils
	>=sys-kernel/linux-firmware-20260309[redistributable]
	virtual/udev
"

CONFIG_CHECK="USB MAC80211 DEBUG_FS FW_LOADER LEDS_CLASS PAGE_POOL ~USB_STORAGE"
WARNING_USB_STORAGE="The AX3000 mode switch rule needs USB storage support"
MODULES_KERNEL_MIN=7.0

pkg_setup() {
	linux-mod-r1_pkg_setup
	if linux_chkconfig_builtin MT7921U; then
		die "CONFIG_MT7921U must be a module or disabled for the blacklist to work"
	fi
}

src_prepare() {
	default

	# Build the USB driver and its shared modules.
	sed -i -E \
		-e '/^obj-m \+= (mt76_sdio_git\.o|mt76x02_(lib|usb)_git\.o|mt7615\/|mt7925\/|mt76x[02]\/)$/d' \
		-e "/^GIT_COMMIT :=/c GIT_COMMIT := ${MY_COMMIT:0:12}" \
		Makefile || die
	sed -i -E '/^obj-m \+= mt7921[es]_git\.o$/d' mt7921/Makefile || die

	# Other adapters may still load the in-tree mt76 libraries.
	sed -nE 's/^EXPORT_SYMBOL(_GPL)?\(([a-zA-Z0-9_]+)\);$/#define \2 uconsole_\2/p' \
		./*.c mt7921/*.c > mt76-exports.h || die
	[[ -s mt76-exports.h ]] || die "No mt76 exports found"
	sed -i '/^ccflags-y +=/i subdir-ccflags-y += -include $(srcroot)/mt76-exports.h' Makefile || die
	sed -i -E 's/(mac_txdone|dev_irq|lp_event)/uconsole_\1/g' \
		trace.c trace.h mt792x_dma.c mt792x_trace.c mt792x_trace.h mt7921/mcu.c || die
}

src_compile() {
	local modlist=(
		mt76_git
		mt76_usb_git
		mt76_connac_lib_git
		mt792x_lib_git
		mt792x_usb_git
		mt7921_common_git=extra::mt7921
		mt7921u_git=extra::mt7921
	)
	local modargs=( KDIR="${KV_OUT_DIR}" NPROC="$(makeopts_jobs)" )
	linux-mod-r1_src_compile
}

src_install() {
	linux-mod-r1_src_install
	udev_dorules "${FILESDIR}/40-ax3000-modeswitch.rules"
	insinto /etc/modprobe.d
	doins "${FILESDIR}/mt7921u.conf"
}

pkg_postinst() {
	linux-mod-r1_pkg_postinst
	udev_reload
}

pkg_postrm() {
	linux-mod-r1_pkg_postrm
	udev_reload
}
