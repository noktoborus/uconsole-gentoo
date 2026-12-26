# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	accesskit@0.25.0
	accesskit_atspi_common@0.20.0
	accesskit_consumer@0.39.0
	accesskit_unix@0.23.0
	adler2@2.0.1
	ahash@0.8.12
	aho-corasick@1.1.5
	aliasable@0.1.3
	allocator-api2@0.2.21
	android-activity@0.6.1
	android-properties@0.2.2
	annotate-snippets@0.11.5
	anstream@1.0.0
	anstyle@1.0.14
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anyhow@1.0.104
	appendlist@1.4.0
	approx@0.5.1
	arrayvec@0.7.8
	as-raw-xcb-connection@1.0.1
	async-broadcast@0.7.2
	async-channel@2.5.0
	async-executor@1.14.0
	async-io@2.6.0
	async-lock@3.4.2
	async-process@2.5.0
	async-recursion@1.1.1
	async-signal@0.2.14
	async-task@4.7.1
	async-trait@0.1.92
	atomic@0.6.1
	atomic-waker@1.1.2
	atspi@0.29.0
	atspi-common@0.13.0
	atspi-proxies@0.13.0
	autocfg@1.5.1
	base64@0.21.7
	bindgen@0.72.1
	bit-set@0.8.0
	bit-vec@0.8.0
	bitflags@2.13.2
	block2@0.6.2
	blocking@1.7.0
	borsh@1.8.1
	bumpalo@3.20.3
	bytemuck@1.25.2
	bytemuck_derive@1.12.0
	bytes@1.12.1
	cairo-rs@0.21.5
	cairo-sys-rs@0.21.5
	calloop@0.14.5
	calloop-wayland-source@0.4.1
	cc@1.4.5
	cexpr@0.6.0
	cfg-expr@0.20.9
	cfg-if@1.0.4
	cfg_aliases@0.2.2
	chacha20@0.10.2
	chumsky@0.9.3
	clang-sys@1.9.1
	clap@4.6.6
	clap_builder@4.6.6
	clap_complete@4.6.9
	clap_complete_nushell@4.6.2
	clap_derive@4.6.4
	clap_lex@1.1.0
	colorchoice@1.0.5
	combine@4.6.8
	concurrent-queue@2.5.0
	console@0.16.6
	cookie-factory@0.3.3
	cpufeatures@0.3.1
	crc32fast@1.5.1
	crossbeam-deque@0.8.8
	crossbeam-epoch@0.9.21
	crossbeam-utils@0.8.23
	csscolorparser@0.8.4
	cursor-icon@1.2.0
	diff@0.1.13
	directories@6.0.0
	dirs-sys@0.5.0
	dispatch2@0.3.1
	dlib@0.5.3
	downcast-rs@1.2.1
	downcast-rs@2.0.2
	dpi@0.1.2
	drm@0.14.1
	drm-ffi@0.9.1
	drm-fourcc@2.2.0
	drm-sys@0.8.1
	dyn-clone@1.0.20
	either@1.18.0
	encode_unicode@1.0.0
	endi@1.1.1
	enumflags2@0.7.12
	enumflags2_derive@0.7.12
	equivalent@1.0.2
	errno@0.3.14
	event-listener@5.4.2
	event-listener-strategy@0.5.4
	fastrand@2.5.0
	fdeflate@0.3.7
	field-offset@0.3.6
	find-msvc-tools@0.1.12
	flate2@1.1.10
	fnv@1.0.7
	foldhash@0.2.0
	futures-channel@0.3.34
	futures-core@0.3.34
	futures-executor@0.3.34
	futures-io@0.3.34
	futures-lite@2.6.1
	futures-macro@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	gbm@0.18.0
	gbm-sys@0.4.0
	gdk-pixbuf@0.21.5
	gdk-pixbuf-sys@0.21.5
	gdk4@0.10.3
	gdk4-sys@0.10.3
	generator@0.8.9
	gethostname@1.1.0
	getrandom@0.2.17
	getrandom@0.3.4
	getrandom@0.4.3
	gio@0.21.5
	gio-sys@0.21.5
	git-version@0.3.9
	git-version-macro@0.3.9
	gl_generator@0.14.0
	glam@0.34.3
	glib@0.21.5
	glib-macros@0.21.5
	glib-sys@0.21.5
	glob@0.3.4
	gobject-sys@0.21.5
	graphene-rs@0.21.5
	graphene-sys@0.21.5
	gsk4@0.10.3
	gsk4-sys@0.10.3
	gtk4@0.10.3
	gtk4-macros@0.10.3
	gtk4-sys@0.10.3
	hashbrown@0.14.5
	hashbrown@0.17.1
	heck@0.4.1
	heck@0.5.0
	hermit-abi@0.3.9
	hermit-abi@0.5.3
	hex@0.4.3
	indexmap@2.14.2
	input@0.10.0
	input-sys@1.19.0
	insta@1.48.0
	io-lifetimes@1.0.11
	is-terminal@0.4.17
	is_ci@1.2.0
	is_terminal_polyfill@1.70.2
	itertools@0.13.0
	itoa@1.0.18
	jni@0.22.4
	jni-macros@0.22.4
	jni-sys@0.3.1
	jni-sys@0.4.1
	jni-sys-macros@0.4.1
	jobserver@0.1.35
	js-sys@0.3.105
	keyboard-types@0.8.3
	keyframe@1.1.1
	khronos_api@3.1.0
	knuffel@3.2.0
	knuffel-derive@3.2.0
	lazy_static@1.5.0
	libadwaita@0.8.1
	libadwaita-sys@0.8.1
	libc@0.2.189
	libloading@0.8.9
	libm@0.2.16
	libredox@0.1.23
	libseat@0.2.4
	libseat-sys@0.2.0
	libspa@0.10.1
	libspa-sys@0.10.1
	libudev-sys@0.1.4
	linux-raw-sys@0.4.15
	linux-raw-sys@0.9.4
	linux-raw-sys@0.12.1
	log@0.4.34
	loom@0.7.2
	matchers@0.2.0
	memchr@2.8.3
	memmap2@0.9.11
	memoffset@0.9.1
	miette@5.10.0
	miette-derive@5.10.0
	minimal-lexical@0.2.1
	miniz_oxide@0.8.9
	miniz_oxide@0.9.1
	ndk@0.9.0
	ndk-context@0.1.1
	ndk-sys@0.6.0+11769913
	nix@0.31.3
	nom@7.1.3
	nom@8.0.0
	nu-ansi-term@0.50.3
	num-traits@0.2.19
	num_enum@0.7.6
	num_enum_derive@0.7.6
	objc2@0.6.4
	objc2-app-kit@0.3.2
	objc2-core-foundation@0.3.2
	objc2-core-graphics@0.3.2
	objc2-core-video@0.3.2
	objc2-encode@4.1.0
	objc2-foundation@0.3.2
	objc2-ui-kit@0.3.2
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	option-ext@0.2.0
	orbclient@0.4.6
	ordered-float@5.4.0
	ordered-stream@0.2.0
	owo-colors@3.5.0
	pango@0.21.5
	pango-sys@0.21.5
	pangocairo@0.21.5
	pangocairo-sys@0.21.5
	parking@2.2.1
	paste@1.0.15
	percent-encoding@2.3.2
	phf@0.13.1
	phf@0.14.0
	phf_generator@0.13.1
	phf_generator@0.14.0
	phf_macros@0.13.1
	phf_macros@0.14.0
	phf_shared@0.13.1
	phf_shared@0.14.0
	pin-project@1.1.13
	pin-project-internal@1.1.13
	pin-project-lite@0.2.17
	piper@0.2.5
	pipewire@0.10.1
	pipewire-sys@0.10.1
	pixman@0.2.1
	pixman-sys@0.1.0
	pkg-config@0.3.34
	plain@0.2.3
	png@0.18.1
	polling@3.11.0
	portable-atomic@1.15.0
	ppv-lite86@0.2.21
	pretty_assertions@1.4.1
	proc-macro-crate@3.5.0
	proc-macro-error@1.0.4
	proc-macro-error-attr@1.0.4
	proc-macro2@1.0.107
	profiling@1.0.18
	profiling-procmacros@1.0.18
	proptest@1.11.0
	proptest-derive@0.8.0
	quick-error@1.2.3
	quick-xml@0.41.0
	quote@1.0.47
	r-efi@5.3.0
	r-efi@6.0.0
	rand@0.9.5
	rand@0.10.2
	rand_chacha@0.9.0
	rand_core@0.9.5
	rand_core@0.10.1
	rand_xorshift@0.4.0
	raw-window-handle@0.6.2
	rayon@1.12.0
	rayon-core@1.13.0
	redox_event@0.4.8
	redox_syscall@0.9.4
	redox_users@0.5.2
	ref-cast@1.0.27
	ref-cast-impl@1.0.27
	regex@1.13.1
	regex-automata@0.4.18
	regex-syntax@0.8.11
	reis@0.7.1
	rustc-hash@2.1.3
	rustc_version@0.4.1
	rustix@0.38.44
	rustix@1.1.4
	rustversion@1.0.23
	rusty-fork@0.3.1
	same-file@1.0.6
	schemars@1.2.2
	schemars_derive@1.2.2
	scoped-tls@1.0.1
	sd-notify@0.5.0
	semver@1.0.28
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_derive_internals@0.30.0
	serde_json@1.0.151
	serde_repr@0.1.21
	serde_spanned@1.1.1
	sharded-slab@0.1.7
	shlex@1.3.0
	shlex@2.0.1
	signal-hook-registry@1.4.8
	simd-adler32@0.3.10
	simd_cesu8@1.2.0
	simdutf8@0.1.5
	similar@2.7.0
	siphasher@1.0.3
	slab@0.4.12
	smallvec@1.16.0
	smawk@0.3.3
	smithay-client-toolkit@0.21.1
	smol_str@0.3.2
	static_assertions@1.1.0
	strsim@0.11.1
	supports-color@2.1.0
	supports-hyperlinks@2.1.0
	supports-unicode@2.1.0
	syn@1.0.109
	syn@2.0.119
	syn@3.0.5
	system-deps@7.0.8
	target-lexicon@0.13.5
	tempfile@3.27.0
	terminal_size@0.1.17
	textwrap@0.15.2
	thiserror@1.0.69
	thiserror@2.0.20
	thiserror-impl@1.0.69
	thiserror-impl@2.0.20
	thread_local@1.1.10
	toml@1.1.6+spec-1.1.0
	toml_datetime@1.1.1+spec-1.1.0
	toml_edit@0.25.15+spec-1.1.0
	toml_parser@1.1.3+spec-1.1.0
	toml_writer@1.1.2+spec-1.1.0
	tracing@0.1.44
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing-log@0.2.0
	tracing-subscriber@0.3.23
	tracy-client@0.18.5
	tracy-client-sys@0.29.0
	udev@0.9.3
	uds_windows@1.2.1
	unarray@0.1.4
	uncased@0.9.10
	unicode-ident@1.0.24
	unicode-linebreak@0.1.5
	unicode-segmentation@1.13.3
	unicode-width@0.1.14
	unicode-width@0.2.2
	utf8parse@0.2.2
	uuid@1.26.1
	valuable@0.1.1
	version-compare@0.2.1
	version_check@0.9.5
	wait-timeout@0.2.1
	walkdir@2.5.0
	wasi@0.11.1+wasi-snapshot-preview1
	wasip2@1.0.4+wasi-0.2.12
	wasm-bindgen@0.2.128
	wasm-bindgen-futures@0.4.78
	wasm-bindgen-macro@0.2.128
	wasm-bindgen-macro-support@0.2.128
	wasm-bindgen-shared@0.2.128
	wayland-backend@0.3.17
	wayland-client@0.31.15
	wayland-csd-frame@0.3.0
	wayland-cursor@0.31.14
	wayland-egl@0.32.11
	wayland-protocols@0.32.13
	wayland-protocols-experimental@20251230.0.3
	wayland-protocols-misc@0.3.12
	wayland-protocols-plasma@0.3.12
	wayland-protocols-wlr@0.3.12
	wayland-scanner@0.31.11
	wayland-server@0.31.14
	wayland-sys@0.31.11
	web-sys@0.3.105
	web-time@1.1.0
	winapi@0.3.9
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.11
	winapi-x86_64-pc-windows-gnu@0.4.0
	windows-link@0.2.1
	windows-result@0.4.1
	windows-sys@0.48.0
	windows-sys@0.59.0
	windows-sys@0.61.2
	windows-targets@0.48.5
	windows-targets@0.52.6
	windows_aarch64_gnullvm@0.48.5
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.48.5
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.48.5
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.48.5
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.48.5
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.48.5
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.48.5
	windows_x86_64_msvc@0.52.6
	winit@0.31.0-beta.5
	winit-android@0.31.0-beta.5
	winit-appkit@0.31.0-beta.5
	winit-common@0.31.0-beta.5
	winit-core@0.31.0-beta.5
	winit-orbital@0.31.0-beta.5
	winit-uikit@0.31.0-beta.5
	winit-wayland@0.31.0-beta.5
	winit-web@0.31.0-beta.5
	winit-win32@0.31.0-beta.5
	winit-x11@0.31.0-beta.5
	winnow@1.0.4
	wit-bindgen@0.57.1
	x11-dl@2.21.0
	x11rb@0.14.0
	x11rb-protocol@0.14.0
	xcursor@0.3.11
	xkbcommon@0.9.0
	xkbcommon-dl@0.4.2
	xkeysym@0.2.1
	xml-rs@0.8.29
	xshell@0.2.7
	xshell-macros@0.2.7
	yansi@1.0.1
	zbus@5.19.0
	zbus-lockstep@0.5.2
	zbus-lockstep-macros@0.5.2
	zbus_macros@5.19.0
	zbus_names@4.3.4
	zbus_xml@5.2.1
	zcheapstr@1.1.0
	zerocopy@0.8.57
	zerocopy-derive@0.8.57
	zlib-rs@0.6.7
	zmij@1.0.23
	zvariant@5.15.0
	zvariant_derive@5.15.0
	zvariant_utils@4.2.0
"

NIRI_COMMIT="a39237aae728bc79331603437fd43dc392cfdc97"
SMITHAY_COMMIT="82b88fd40dfe0c15bf2823d20964082911909d1c"
LIBDISPLAY_INFO_COMMIT="a2890463af474e4ec3f0037d54d53caba2b9f38b"
declare -A GIT_CRATES=(
	[smithay]="https://github.com/Smithay/smithay;${SMITHAY_COMMIT}"
	[smithay-drm-extras]="https://github.com/Smithay/smithay;${SMITHAY_COMMIT};smithay-%commit%/smithay-drm-extras"
)

LLVM_COMPAT=( {19..22} )
LLVM_OPTIONAL=1
RUST_MIN_VER="1.88.0"

inherit cargo desktop llvm-r2 optfeature shell-completion systemd

DESCRIPTION="Scrollable-tiling Wayland compositor"
HOMEPAGE="https://github.com/niri-wm/niri"

SRC_URI="
	https://github.com/niri-wm/niri/archive/${NIRI_COMMIT}.tar.gz -> ${P}-${NIRI_COMMIT}.tar.gz
	https://github.com/PolyMeilex/libdisplay-info-rs/archive/${LIBDISPLAY_INFO_COMMIT}.tar.gz
		-> libdisplay-info-rs-${LIBDISPLAY_INFO_COMMIT}.gh.tar.gz
	${CARGO_CRATE_URIS}
"
KEYWORDS="amd64 arm64"
S="${WORKDIR}/niri-${NIRI_COMMIT}"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 BSD ISC MIT MPL-2.0
	Unicode-3.0 ZLIB
"
SLOT="0"
IUSE="+dbus screencast-gnome +screencast-wlr systemd uconsole"
REQUIRED_USE="
	?? ( screencast-gnome screencast-wlr )
	screencast-gnome? ( dbus ${LLVM_REQUIRED_USE} )
	screencast-wlr? ( dbus )
	systemd? ( dbus )
"

DEPEND="
	dev-libs/glib:2
	dev-libs/libinput:=
	dev-libs/wayland
	>=media-libs/libdisplay-info-0.3.0:=
	<media-libs/libdisplay-info-0.5.0:=
	media-libs/mesa
	sys-auth/seatd:=
	virtual/libudev:=
	x11-libs/cairo
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-libs/pixman
	screencast-gnome? ( media-video/pipewire:= )
"
RDEPEND="
	${DEPEND}
	dbus? ( sys-apps/dbus )
	systemd? ( sys-apps/systemd )
	screencast-gnome? ( sys-apps/xdg-desktop-portal-gnome )
	screencast-wlr? ( >=gui-libs/xdg-desktop-portal-wlr-0.9.0[systemd?] )
	uconsole? (
		gui-apps/niri-window-menu
		>=gui-apps/swayidle-1.9.1-r4[uconsole]
		>=x11-misc/rofi-2.1.2-r1[drun,uconsole,wayland]
	)
"
# libclang is required for bindgen
BDEPEND="
	screencast-gnome? ( $(llvm_gen_dep 'llvm-core/clang:${LLVM_SLOT}') )
"

PATCHES=(
	"${FILESDIR}/niri-tablet-rotated-aspect.patch"
	"${FILESDIR}/niri-tablet-output-transform.patch"
	"${FILESDIR}/niri-touchscreen.patch"
	"${FILESDIR}/niri-touchscreen-ipc.patch"
)

QA_FLAGS_IGNORED="usr/bin/niri"

pkg_setup() {
	use screencast-gnome && llvm-r2_pkg_setup
	rust_pkg_setup
}

src_prepare() {
	if use uconsole; then
		PATCHES+=( "${FILESDIR}/uconsole-touch-power.patch" )
	fi
	# Cargo resolves the upstream crates.io patch before applying git overrides.
	sed -i "/^libdisplay-info = { git = /c\libdisplay-info = { path = \"${WORKDIR}/libdisplay-info-rs-${LIBDISPLAY_INFO_COMMIT}/libdisplay-info\" }" \
		Cargo.toml || die

	# niri-session doesn't work on OpenRC
	if ! use systemd; then
		local cmd="niri --session"
		use dbus && cmd="dbus-run-session $cmd"
		sed -i "s/niri-session/$cmd/" resources/niri.desktop || die
	fi

	default
}

src_configure() {
	local myfeatures=(
		$(usev dbus)
		$(usev screencast-gnome xdp-gnome-screencast)
		$(usev systemd)
	)
	cargo_src_configure --no-default-features
}

src_compile() {
	local -x NIRI_BUILD_VERSION_STRING="${PV} (${NIRI_COMMIT:0:7})"
	cargo_src_compile

	"$(cargo_target_dir)"/niri completions bash > niri  || die
	"$(cargo_target_dir)"/niri completions fish > niri.fish || die
	"$(cargo_target_dir)"/niri completions zsh > _niri || die
}

src_install() {
	local -x NIRI_BUILD_VERSION_STRING="${PV} (${NIRI_COMMIT:0:7})"
	cargo_src_install

	dobin resources/niri-session
	systemd_douserunit resources/niri{.service,-shutdown.target}

	insinto /usr/share/niri
	sed -e '/^\/\/ This line starts waybar,/d' \
		-e '/^spawn-at-startup "waybar"$/d' resources/default-config.kdl \
		> "${T}/default-config.kdl" || die
	doins "${T}/default-config.kdl"

	if use uconsole; then
		insinto /etc/niri
		doins "${FILESDIR}/config.kdl"
	fi

	insinto /usr/share/wayland-sessions
	doins resources/niri.desktop
	domenu resources/rs.bxt.niri.desktop
	doicon -s 256 resources/niri.png
	doicon -s scalable resources/niri.svg

	local portal_defaults=gtk screencast_backend=none
	if use screencast-gnome; then
		portal_defaults='gnome;gtk'
		screencast_backend=gnome
	elif use screencast-wlr; then
		screencast_backend=wlr
	fi

	sed "s/^default=.*/default=${portal_defaults};/" resources/niri-portals.conf \
		> "${T}/niri-portals.conf" || die
	printf 'org.freedesktop.impl.portal.ScreenCast=%s;\n' "${screencast_backend}" \
		>> "${T}/niri-portals.conf" || die
	insinto /usr/share/xdg-desktop-portal
	doins "${T}/niri-portals.conf"

	dobashcomp niri
	dofishcomp niri.fish
	dozshcomp _niri
}

src_test() {
	"$(cargo_target_dir)"/niri msg action set-touch-enabled --help >/dev/null || die
	if use uconsole; then
		"$(cargo_target_dir)"/niri validate --config "${FILESDIR}/config.kdl" || die
	fi

	# tests create a wayland socket in the xdg runtime dir
	local -x XDG_RUNTIME_DIR="${T}/xdg"
	mkdir --mode=0700 "${XDG_RUNTIME_DIR}" || die

	# bug 950626
	# https://yalter.github.io/niri/Packaging-niri.html#running-tests
	local -x RAYON_NUM_THREADS=2
	local skip=(
		# requires surfacesless EGL to be available
		--skip=::egl
	)
	cargo_src_test -- --test-threads=2 "${skip[@]}"
}

pkg_postinst() {
	optfeature "Xwayland support" "gui-apps/xwayland-satellite"
	optfeature_header "Default applications"
	optfeature "Application launcher" "gui-apps/fuzzel"
	optfeature "Status bar" "gui-apps/waybar"
	optfeature "Terminal" "x11-terms/alacritty"
}
