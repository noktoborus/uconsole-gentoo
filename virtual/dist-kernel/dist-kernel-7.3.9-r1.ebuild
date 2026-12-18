# Keep the kernel version (PVR) in sync with sys-kernel/uconsole-pi-kernel.
# The subslot changes when external module packages need to rebuild.

EAPI=8

DESCRIPTION="Virtual to depend on the kernel of the uConsole"
SLOT="0/${PVR}"
KEYWORDS="arm64"

RDEPEND="
	|| (
		=sys-kernel/uconsole-pi-kernel-bin-${PVR}
		=sys-kernel/uconsole-pi-kernel-${PVR}
	)
"
