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

Use the Linux version for the first build, for example `7.3.9`. For
changes to the same kernel, use `7.3.9-r1`, then `7.3.9-r2`. Start the
next release at `7.3.10`. Keep the source kernel and `virtual/dist-kernel`
at the same revision.

Each release has two archives for CM4 and two for CM5. The CM5 pair
contains both the 4 KiB and 16 KiB kernels.

- `kernel-<board>-<version>.tar.xz` has the boot images, DTBs, overlays,
  and matching modules. Both CM5 kernels share the DTBs and overlays.
- `kernel-devel-<board>-<version>.tar.xz` has a prepared build tree
  under `usr/src/linux-<kernelrelease>/` for each kernel. In the CM5
  archive, `usr/src/linux` points to the 4 KiB tree.

The kernel release ends in `-uconsole-cm4`, `-uconsole-cm5`, or
`-uconsole-cm5-16k`. Each release has its own `lib/modules/<kernelrelease>/`
directory and its own build tree. With several kernels installed, use
`/lib/modules/<kernelrelease>/build` to build a module for a specific kernel.

The boot files use the configuration from `sys-boot/uconsole-pi-firmware`.

### Install with Portage

With a uConsole CM4 or CM5 profile selected, run
`emerge --ask sys-kernel/uconsole-pi-kernel-bin`. The profile selects the
board. The CM5 profile enables `cm5` and `cm5-16k` for the binary
package, so it installs both page sizes from the same archives.
`/usr/src/linux` points at the 4 KiB build tree.

When switching from the source package, remove
`sys-kernel/uconsole-pi-kernel` first and install the binary package
before rebooting. Replace the source atom with the binary atom in any
custom package set. Update `uconsole/system-base`, `virtual/dist-kernel`
and `virtual/linux-sources` if installed so they can use the new provider.
