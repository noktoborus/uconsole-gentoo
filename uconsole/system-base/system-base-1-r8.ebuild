# What the uConsole needs to boot, reach the network and build: the
# kernel and the firmware of the board (USE of the profile), the battery,
# NetworkManager, DNS, the SSH agent, zram, the UCM, the caches of emerge.

EAPI=8

inherit systemd

DESCRIPTION="Base system packages for the ClockworkPi uConsole"
HOMEPAGE="https://www.clockworkpi.com/uconsole"
S=${WORKDIR}

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="arm64"
IUSE="cm5"

RDEPEND="
	virtual/dist-kernel
	sys-boot/uconsole-pi-firmware
	sys-kernel/linux-firmware
	sys-firmware/bluez-firmware
	sys-power/axp22x-soft-battery
	sys-power/axp22x-soft-battery-daemon
	cm5? ( sys-power/drowse[uconsole] )
	sys-apps/dtc
	net-misc/networkmanager
	net-misc/openssh
	app-crypt/gcr:4[systemd]
	sys-apps/zram-generator
	media-libs/uconsole-pi-ucm
	app-portage/portage-ccache
	app-portage/portage-sccache
"

src_install() {
	local systemd_dir
	systemd_dir=$(systemd_get_utildir)
	insinto "${systemd_dir#"${EPREFIX}"}"/zram-generator.conf.d
	newins "${FILESDIR}"/zram-generator.conf 50-uconsole.conf

	if use cm5; then
		systemd_dir=$(systemd_get_systemunitdir)
		insinto "${systemd_dir#"${EPREFIX}"}"/systemd-logind.service.d
		doins "${FILESDIR}"/90-uconsole-cm5-logind-watchdog.conf
	fi

	insinto /etc/profile.d
	newins "${FILESDIR}"/ssh-agent.sh uconsole-ssh-agent.sh
}
