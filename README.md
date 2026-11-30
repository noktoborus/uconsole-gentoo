# Gentoo on the ClockworkPi uConsole

This overlay supports Gentoo on the ClockworkPi uConsole with Raspberry Pi
Compute Module 4 (CM4) and Compute Module 5 (CM5). It also ships default
settings for desktop apps.

Suspend and resume on CM5 are a priority.

## Current status and kernel

The current kernel is Linux 7.3.6. The `sys-kernel/uconsole-pi-kernel`
package has build options for both CM4 and CM5.

- Suspend to RAM (`s2mem`) and resume have been tested on CM5 only.
  The overlay includes Trusted Firmware-A (TF-A) with a patch that
  lets CPU cores come back online after suspend.
- While suspended, the kernel wakes every five seconds to check the
  power button. Kernel patches delay bringing PCIe1 back online until
  a full resume. This keeps the NVMe drive asleep during these checks.
- The AXP228 battery controller uses a separate kernel module,
  `axp22x_soft_battery`. The module estimates the battery charge from a
  manually defined curve. The package is `sys-power/axp22x-soft-battery`.

## Desktop defaults

The `uconsole/sway-desktop` package installs the Sway desktop.
Packages in `app-config` ship default settings for apps such as Sway,
Waybar, and the ReGreet login screen.
