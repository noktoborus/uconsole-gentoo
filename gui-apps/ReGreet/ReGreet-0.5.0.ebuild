# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# Based on the GURU ebuild for ReGreet 0.3.0.

EAPI=8

RUST_MIN_VER="1.87.0"

MY_PN="ReGreet"
MY_P="${MY_PN}-${PV}"

CRATES="
	adler2@2.0.1
	aho-corasick@1.1.4
	allocator-api2@0.2.21
	android_system_properties@0.1.5
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	anyhow@1.0.102
	async-broadcast@0.7.2
	async-channel@2.5.0
	async-executor@1.14.0
	async-fs@2.2.0
	async-global-executor@3.1.0
	async-io@2.6.0
	async-lock@3.4.2
	async-process@2.5.0
	async-recursion@1.1.1
	async-signal@0.2.14
	async-task@4.7.1
	async-trait@0.1.89
	atomic-waker@1.1.2
	autocfg@1.5.0
	bitflags@2.11.1
	blocking@1.6.2
	bumpalo@3.20.2
	bytemuck@1.25.0
	bytes@1.11.1
	cairo-rs@0.21.5
	cairo-sys-rs@0.21.5
	cc@1.2.61
	cfg-expr@0.20.7
	cfg-if@1.0.4
	cfg_aliases@0.2.1
	chrono-tz-build@0.3.0
	chrono-tz@0.10.4
	chrono-tz@0.9.0
	chrono@0.4.44
	clap@4.6.1
	clap_builder@4.6.0
	clap_derive@4.6.1
	clap_lex@1.1.0
	colorchoice@1.0.5
	concurrent-queue@2.5.0
	const_format@0.2.36
	const_format_proc_macros@0.2.34
	core-foundation-sys@0.8.7
	crc32fast@1.5.0
	crossbeam-channel@0.5.15
	crossbeam-deque@0.8.6
	crossbeam-epoch@0.9.18
	crossbeam-utils@0.8.21
	crunchy@0.2.4
	deranged@0.5.8
	dlib@0.5.3
	dunce@1.0.5
	educe@0.6.0
	either@1.16.0
	endi@1.1.1
	enum-ordinalize-derive@4.3.2
	enum-ordinalize@4.3.2
	enumflags2@0.7.12
	enumflags2_derive@0.7.12
	env_filter@1.0.1
	env_logger@0.11.10
	equivalent@1.0.2
	errno@0.3.14
	event-listener-strategy@0.5.4
	event-listener@5.4.1
	fastrand@2.4.1
	field-offset@0.3.6
	file-rotate@0.8.0
	find-msvc-tools@0.1.9
	flate2@1.1.9
	flume@0.11.1
	foldhash@0.1.5
	foldhash@0.2.0
	foreign-types-macros@0.2.3
	foreign-types-shared@0.3.1
	foreign-types@0.5.0
	fragile@2.1.0
	freedesktop_entry_parser@2.0.1
	futures-channel@0.3.32
	futures-core@0.3.32
	futures-executor@0.3.32
	futures-io@0.3.32
	futures-lite@2.6.1
	futures-macro@0.3.32
	futures-sink@0.3.32
	futures-task@0.3.32
	futures-timer@3.0.4
	futures-util@0.3.32
	futures@0.3.32
	gdk-pixbuf-sys@0.21.5
	gdk-pixbuf@0.21.5
	gdk4-sys@0.10.3
	gdk4@0.10.3
	getrandom@0.2.17
	getrandom@0.3.4
	getrandom@0.4.2
	gio-sys@0.21.5
	gio@0.21.5
	glib-macros@0.21.5
	glib-sys@0.21.5
	glib@0.21.5
	glob@0.3.3
	glycin-common@1.0.3
	glycin-utils@4.0.4
	glycin@3.0.8
	gobject-sys@0.21.5
	graphene-rs@0.21.5
	graphene-sys@0.21.5
	greetd_ipc@0.10.3
	gsk4-sys@0.10.3
	gsk4@0.10.3
	gtk4-macros@0.10.3
	gtk4-sys@0.10.3
	gtk4@0.10.3
	gufo-common@1.1.0
	gufo-exif@0.3.1
	half@2.7.1
	hashbrown@0.15.5
	hashbrown@0.17.0
	heck@0.5.0
	hermit-abi@0.5.2
	hex@0.4.3
	humantime-serde@1.1.1
	humantime@2.3.0
	iana-time-zone-haiku@0.1.2
	iana-time-zone@0.1.65
	id-arena@2.3.0
	indexmap@2.11.4
	is_terminal_polyfill@1.70.2
	itoa@1.0.18
	jiff-static@0.2.24
	jiff@0.2.24
	jobserver@0.1.34
	js-sys@0.3.97
	konst@0.2.20
	konst_macro_rules@0.2.19
	lazy_static@1.5.0
	lcms2-sys@4.0.6
	lcms2@6.1.1
	leb128fmt@0.1.0
	libc@0.2.186
	libloading@0.8.9
	libseccomp-sys@0.3.0
	libseccomp@0.4.0
	linux-raw-sys@0.12.1
	localzone@0.3.1
	lock_api@0.4.14
	log@0.4.29
	lru@0.18.0
	memchr@2.8.0
	memfd@0.6.5
	memmap2@0.9.10
	memoffset@0.9.1
	miniz_oxide@0.8.9
	mio@1.2.0
	nanorand@0.7.0
	nix@0.30.1
	nom@8.0.0
	nu-ansi-term@0.50.3
	num-conv@0.1.0
	num-traits@0.2.19
	num_threads@0.1.7
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	ordered-stream@0.2.0
	pango-sys@0.21.5
	pango@0.21.5
	parking@2.2.1
	parse-zoneinfo@0.3.1
	paste@1.0.15
	phf@0.11.3
	phf@0.12.1
	phf_codegen@0.11.3
	phf_generator@0.11.3
	phf_shared@0.11.3
	phf_shared@0.12.1
	pin-project-lite@0.2.17
	piper@0.2.5
	pkg-config@0.3.33
	polling@3.11.0
	portable-atomic-util@0.2.7
	portable-atomic@1.13.1
	powerfmt@0.2.0
	prettyplease@0.2.37
	proc-macro-crate@3.5.0
	proc-macro2@1.0.106
	pure-rust-locales@0.8.2
	quote@1.0.45
	r-efi@5.3.0
	r-efi@6.0.0
	rand@0.8.6
	rand_core@0.6.4
	rayon-core@1.13.0
	rayon@1.12.0
	regex-automata@0.4.14
	regex-syntax@0.8.10
	regex@1.12.3
	relm4-css@0.10.0
	relm4-macros@0.10.0
	relm4@0.10.0
	rmp-serde@1.3.1
	rmp@0.8.15
	rustc_version@0.4.1
	rustix@1.1.4
	rustversion@1.0.22
	scopeguard@1.2.0
	semver@1.0.28
	serde@1.0.228
	serde_core@1.0.228
	serde_derive@1.0.228
	serde_json@1.0.149
	serde_repr@0.1.20
	serde_spanned@0.6.9
	serde_spanned@1.1.1
	sharded-slab@0.1.7
	shlex@1.3.0
	signal-hook-registry@1.4.8
	simd-adler32@0.3.9
	siphasher@1.0.3
	slab@0.4.12
	smallvec@1.15.1
	socket2@0.6.3
	spin@0.9.8
	static_assertions@1.1.0
	strsim@0.11.1
	symlink@0.1.0
	syn@2.0.117
	sys-locale@0.3.2
	system-deps@7.0.8
	target-lexicon@0.13.3
	tempfile@3.27.0
	thiserror-impl@1.0.69
	thiserror-impl@2.0.18
	thiserror@1.0.69
	thiserror@2.0.18
	thread_local@1.1.9
	time-core@0.1.7
	time-macros@0.2.25
	time@0.3.45
	tokio-stream@0.1.18
	tokio@1.52.1
	toml@0.8.23
	toml@1.1.0+spec-1.1.0
	toml_datetime@0.6.11
	toml_datetime@1.1.1+spec-1.1.0
	toml_edit@0.22.27
	toml_edit@0.25.6+spec-1.1.0
	toml_parser@1.1.2+spec-1.1.0
	toml_write@0.1.2
	toml_writer@1.1.1+spec-1.1.0
	tracing-appender@0.2.5
	tracing-attributes@0.1.31
	tracing-core@0.1.36
	tracing-log@0.2.0
	tracing-subscriber@0.3.23
	tracing@0.1.44
	tracker-macros@0.2.2
	tracker@0.2.2
	uds_windows@1.2.1
	unicode-ident@1.0.24
	unicode-xid@0.2.6
	utf8parse@0.2.2
	uuid@1.23.1
	valuable@0.1.1
	version-compare@0.2.1
	wasi@0.11.1+wasi-snapshot-preview1
	wasip2@1.0.1+wasi-0.2.4
	wasip3@0.4.0+wasi-0.3.0-rc-2026-01-06
	wasm-bindgen-macro-support@0.2.120
	wasm-bindgen-macro@0.2.120
	wasm-bindgen-shared@0.2.120
	wasm-bindgen@0.2.120
	wasm-encoder@0.244.0
	wasm-metadata@0.244.0
	wasmparser@0.244.0
	windows-core@0.54.0
	windows-core@0.62.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.2.1
	windows-result@0.1.2
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.61.2
	windows-targets@0.52.6
	windows@0.54.0
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.52.6
	winnow@0.7.15
	winnow@1.0.2
	wit-bindgen-core@0.51.0
	wit-bindgen-rust-macro@0.51.0
	wit-bindgen-rust@0.51.0
	wit-bindgen@0.46.0
	wit-bindgen@0.51.0
	wit-component@0.244.0
	wit-parser@0.244.0
	yeslogic-fontconfig-sys@6.0.1
	zbus@5.13.2
	zbus_macros@5.13.2
	zbus_names@4.3.1
	zerocopy-derive@0.8.50
	zerocopy@0.8.50
	zmij@1.0.21
	zvariant@5.9.2
	zvariant_derive@5.9.2
	zvariant_utils@3.3.0
"

inherit cargo tmpfiles

DESCRIPTION="Clean and customizable GTK-based greetd greeter written in Rust"
HOMEPAGE="https://github.com/rharish101/ReGreet"

SRC_URI="
	https://github.com/rharish101/${MY_PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

LICENSE="GPL-3+"
SLOT="0"

KEYWORDS="amd64 arm64"

QA_FLAGS_IGNORED="usr/bin/regreet"

DEPEND="
	dev-libs/glib
	>=gui-libs/gtk-4.16:4[gstreamer,wayland]
	media-libs/graphene
	x11-libs/cairo
	x11-libs/gdk-pixbuf
	x11-libs/pango
"

RDEPEND="
	${DEPEND}
	gui-libs/greetd
	media-libs/glycin-loaders:2
	sys-apps/accountsservice
	sys-apps/dbus
"

DOCS=(
	README.md
	regreet.sample.toml
)

IUSE="systemd"

src_prepare() {
	default

	sed -i 's/greeter/greetd/g' "${S}/systemd-tmpfiles.conf" || die
}

src_install() {
	cargo_src_install

	if use systemd; then
		newtmpfiles "${S}/systemd-tmpfiles.conf" regreet.conf
	else
		keepdir /var/log/regreet
		fowners greetd:greetd /var/log/regreet
		fperms 0755 /var/log/regreet

		keepdir /var/lib/regreet
		fowners greetd:greetd /var/lib/regreet
		fperms 0755 /var/lib/regreet
	fi

	einstalldocs
}

pkg_postinst() {
	if use systemd; then
		# Run systemd-tmpfiles to create the log and cache folder
		tmpfiles_process regreet.conf
	fi
}
