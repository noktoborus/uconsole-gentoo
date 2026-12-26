EAPI=8

S=${WORKDIR}

DESCRIPTION="Niri desktop for the uConsole"
HOMEPAGE="https://www.clockworkpi.com/uconsole"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="arm64"

RDEPEND="
	uconsole/system-base
	gui-apps/swayidle[systemd,uconsole]
	gui-apps/swaylock[uconsole]
	>=gui-apps/waybar-0.16.0-r4[niri,uconsole]
	>=x11-misc/rofi-2.1.2-r1[uconsole,wayland]
	gui-apps/swaync
	gui-apps/grim
	gui-apps/slurp
	gui-apps/wl-clipboard
	app-misc/keyd[uconsole]
	x11-terms/zyterm
	gui-libs/greetd[uconsole(-)]
	sys-apps/systemd[homed]
	sys-auth/pambase[homed,gnome-keyring]
	sys-fs/btrfs-progs
	gnome-base/gnome-keyring[pam]
	media-video/pipewire
	media-video/wireplumber
	media-video/raspberry-pi-wireplumber-hdmi
	media-sound/pwvucontrol
	sys-power/drowse
	gnome-extra/polkit-gnome
	sys-apps/xdg-desktop-portal
	sys-apps/xdg-desktop-portal-gtk
	x11-misc/xdg-user-dirs
	xfce-base/thunar
	xfce-base/thunar-volman
	gnome-base/gvfs
	sys-fs/udisks
	net-wireless/blueman
	gnome-extra/gnome-power-manager
	>=gui-wm/niri-26.04_p20261218-r6[systemd,uconsole]
	gui-apps/nirimod
	gui-apps/xwayland-satellite
"
