# The desktop of the uConsole on uconsole/system-base: sway and its pieces,
# the login by greetd and ReGreet, Plymouth, homes of homed, the keyring,
# PipeWire, drowse, the portals, Thunar, Bluetooth. Fonts, codecs and other
# programs are the choice of the user. The services are turned on by the
# user (repo-uconsole/README.md).

EAPI=8

inherit systemd

S=${WORKDIR}

DESCRIPTION="The desktop of the uConsole: sway, the login screen, the sound, the files"
HOMEPAGE="https://www.clockworkpi.com/uconsole"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="arm64"

RDEPEND="
	uconsole/system-base
	gui-wm/sway
	gui-apps/swayidle
	gui-apps/swaylock
	gui-apps/waybar
	>=x11-misc/rofi-2.0.0[wayland]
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
	gnome-base/gnome-keyring[pam,-ssh-agent]
	media-video/pipewire
	media-video/wireplumber
	media-video/raspberry-pi-wireplumber-hdmi
	media-sound/pwvucontrol
	sys-power/drowse
	gnome-extra/polkit-gnome
	sys-apps/xdg-desktop-portal
	sys-apps/xdg-desktop-portal-gtk
	gui-libs/xdg-desktop-portal-wlr
	x11-misc/xdg-user-dirs
	xfce-base/thunar
	xfce-base/thunar-volman
	gnome-base/gvfs
	sys-fs/udisks
	net-wireless/blueman
	gnome-extra/gnome-power-manager
"

src_install() {
	systemd_douserunit "${FILESDIR}"/sway-session.target

	insinto /etc/xdg/xfce4/xfconf/xfce-perchannel-xml
	doins "${FILESDIR}"/thunar-volman.xml
	insinto /etc/xdg/autostart
	doins "${FILESDIR}"/thunar-daemon.desktop
}
