# Gentoo on the ClockworkPi uConsole

[Overlay overview](../README.md)

## Kernel archives

The GitHub Actions workflow checks every push. A branch push builds the
newest kernel ebuild if the push changes `sys-kernel/uconsole-pi-kernel/`.
Push a tag named `uconsole-pi-kernel-<version>` to build that exact ebuild
and publish its archives in a GitHub Release. Include the ebuild revision
in the tag when the ebuild has one.

Each release has two archives per variant (`cm4`, `cm5`, `cm5-16k`).

- `kernel-<variant>-<version>.tar.xz` has the boot image, DTBs, overlays,
  and matching modules.
- `kernel-devel-<variant>-<version>.tar.xz` has the prepared build tree
  under `usr/src/linux-<kernelrelease>/` and the `usr/src/linux` link.
  The matching modules directory links to that build tree.

The boot files use the configuration from `sys-boot/uconsole-pi-firmware`.
