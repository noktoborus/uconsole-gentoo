# What the uConsole needs to boot, reach the network and build: the
# kernel and the firmware of the board (USE of the profile), the battery,
# NetworkManager, DNS, the power key, zram, the UCM, the caches of emerge.

EAPI=8

DESCRIPTION="Base system packages for the ClockworkPi uConsole"
HOMEPAGE="https://www.clockworkpi.com/uconsole"

LICENSE="metapackage"
SLOT="0"
KEYWORDS="arm64"

RDEPEND="
	sys-kernel/uconsole-pi-kernel
	sys-boot/uconsole-pi-firmware
	sys-kernel/linux-firmware
	sys-firmware/bluez-firmware
	sys-power/axp22x-soft-battery
	sys-power/axp22x-soft-battery-daemon
	sys-apps/dtc
	net-misc/networkmanager
	app-config/networkmanager
	net-dns/avahi
	app-config/resolved
	app-config/logind
	app-config/zram-generator
	media-libs/uconsole-pi-ucm
	app-portage/portage-ccache
	app-portage/portage-sccache
"
