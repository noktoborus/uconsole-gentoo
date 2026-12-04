# Gentoo on the ClockworkPi uConsole

[Overlay overview](../README.md)

## Kernel archives

The GitHub Actions workflow checks every push. A branch push builds the
newest kernel ebuild if the push changes `sys-kernel/uconsole-pi-kernel/`.
After a successful build on the default branch, the workflow creates the
tag `uconsole-pi-kernel-<version>` and publishes the archives in a GitHub
Release. A later build of the same version leaves the published release
intact. For a manual release, push a tag with that name to build the
exact ebuild. The tag uses the full version, including any revision.

Each release has two archives per variant (`cm4`, `cm5`, `cm5-16k`).

- `kernel-<variant>-<version>.tar.xz` has the boot image, DTBs, overlays,
  and matching modules.
- `kernel-devel-<variant>-<version>.tar.xz` has the prepared build tree
  under `usr/src/linux-<kernelrelease>/` and the `usr/src/linux` link.
  The matching modules directory links to that build tree.

The boot files use the configuration from `sys-boot/uconsole-pi-firmware`.
