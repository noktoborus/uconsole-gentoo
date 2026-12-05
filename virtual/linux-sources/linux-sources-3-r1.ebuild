# Both uConsole kernel packages install the module build tree at
# /usr/src/linux. The profile masks Gentoo's virtual/linux-sources.

EAPI=8

DESCRIPTION="Virtual to depend on the sources of the kernel of the uConsole"
SLOT="0"
KEYWORDS="arm64"
IUSE="firmware"

RDEPEND="
	firmware? ( sys-kernel/linux-firmware )
	|| (
		sys-kernel/uconsole-pi-kernel
		sys-kernel/uconsole-pi-kernel-bin
	)
"
