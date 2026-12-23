# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit fcaps meson optfeature systemd verify-sig

DESCRIPTION="i3-compatible Wayland window manager"
HOMEPAGE="https://swaywm.org"

MY_PV=${PV%_p*}
MY_P=${PN}-${MY_PV}
SRC_URI="
	https://github.com/swaywm/sway/releases/download/${MY_PV}/${MY_P}.tar.gz -> ${MY_P}.gh.tar.gz
	verify-sig? ( https://github.com/swaywm/sway/releases/download/${MY_PV}/${MY_P}.tar.gz.sig -> ${MY_P}.gh.tar.gz.sig )
"
KEYWORDS="arm64"
S="${WORKDIR}/${MY_P}"

LICENSE="MIT"
SLOT="0"
IUSE="+libinput +drm elogind +session +swaybar +swaynag systemd tray uconsole wallpapers x11-backend X"
REQUIRED_USE="tray? ( swaybar )"

DEPEND="
	>=dev-libs/json-c-0.13:0=
	>=dev-libs/libinput-1.26.0:0=
	virtual/libudev
	sys-auth/seatd:=
	dev-libs/libevdev
	dev-libs/libpcre2
	>=dev-libs/wayland-1.21.0
	x11-libs/cairo
	x11-libs/libdrm
	>=x11-libs/libxkbcommon-1.5.0:0=
	x11-libs/pango
	x11-libs/pixman
	media-libs/libglvnd
	swaybar? ( x11-libs/gdk-pixbuf:2 )
	tray? (
		systemd? ( sys-apps/systemd )
		elogind? ( sys-auth/elogind )
		!systemd? ( !elogind? ( sys-libs/basu ) )
	)
	wallpapers? ( gui-apps/swaybg[gdk-pixbuf(+)] )
	X? (
		x11-libs/libxcb:0=
		x11-libs/xcb-util-wm
	)
"
DEPEND+=" gui-libs/wlroots:0.20[drm=,libinput=,session=,X=,x11-backend=]"
RDEPEND="
	${DEPEND}
	systemd? (
		sys-apps/dbus
		sys-apps/systemd
		sys-apps/util-linux
		!<uconsole/desktop-meta-1-r7
	)
	uconsole? (
		gui-apps/swayidle[uconsole]
		>=x11-misc/rofi-2.1.2-r1[drun,uconsole,wayland]
	)
	x11-misc/xkeyboard-config
"
BDEPEND="
	>=dev-libs/wayland-protocols-1.41
	>=dev-build/meson-1.3
	virtual/pkgconfig
	>=app-text/scdoc-1.11.3
	verify-sig? ( >=sec-keys/openpgp-keys-emersion-20260503 )
"
VERIFY_SIG_OPENPGP_KEY_PATH="/usr/share/openpgp-keys/emersion.asc"

FILECAPS=(
	cap_sys_nice usr/bin/${PN} # bug 919298
)

src_configure() {
	local emesonargs=(
		-Dman-pages=enabled
		$(meson_feature tray)
		$(meson_feature swaybar gdk-pixbuf)
		$(meson_use swaynag)
		$(meson_use swaybar)
		$(meson_use wallpapers default-wallpaper)
		-Dfish-completions=true
		-Dzsh-completions=true
		-Dbash-completions=true
	)

	if use systemd ; then
		emesonargs+=( -Dsd-bus-provider=libsystemd )
	elif use elogind ; then
		emesonargs+=( -Dsd-bus-provider=libelogind )
	else
		emesonargs+=( -Dsd-bus-provider=basu )
	fi

	meson_src_configure
}

src_prepare() {
	if use systemd; then
		eapply "${FILESDIR}/sway-${MY_PV}-systemd-session.patch"
		sed -i 's/^Exec=sway$/Exec=sway-session/' sway.desktop || die
	fi
	default
}

src_install() {
	meson_src_install
	insinto /usr/share/xdg-desktop-portal
	doins "${FILESDIR}/sway-portals.conf"
	if use uconsole; then
		insinto /etc/sway/config.d
		doins "${FILESDIR}/60-uconsole-display-toggle.conf"
		doins "${FILESDIR}/60-uconsole-touchscreen.conf"
	fi
	if use systemd; then
		dosym ../libexec/sway-session-systemd /usr/bin/sway-session
		exeinto /usr/libexec
		doexe "${FILESDIR}/sway-session-systemd"
		systemd_douserunit "${FILESDIR}"/sway-session{,-shutdown}.target
	fi
}

pkg_postinst() {
	fcaps_pkg_postinst

	optfeature_header "There are several packages that may be useful with sway:"
	optfeature "wallpaper utility" gui-apps/swaybg
	optfeature "idle management utility" gui-apps/swayidle
	optfeature "simple screen locker" gui-apps/swaylock
	optfeature "lightweight notification daemon" gui-apps/mako
	echo
	einfo "For a list of additional addons and tools usable with sway please"
	einfo "visit the official wiki at:"
	einfo "https://github.com/swaywm/sway/wiki/Useful-add-ons-for-sway"
	einfo "Please note that some of them might not (yet) available on gentoo"
}
