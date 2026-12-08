# Gentoo on the ClockworkPi uConsole

This overlay supports Gentoo on the ClockworkPi uConsole with Raspberry Pi
Compute Module 4 (CM4) and Compute Module 5 (CM5). It also ships default
settings for desktop apps.

Suspend and resume on CM5 are a priority.

## Current status and kernel

The current kernel is Linux 7.3.7. The `sys-kernel/uconsole-pi-kernel`
package has build options for both CM4 and CM5.
The `sys-kernel/uconsole-pi-kernel-bin` package installs the published
archives. See [kernel archives](.github/README.md#kernel-archives).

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

With `keyd[uconsole]`, the service starts automatically at boot.
After upgrading from `actkbd`, reboot to clear its running services.
Volume keys act on the active session of the keyboard's seat. Brightness
keys try the DDC/CI outputs of that seat first, then its uConsole DSI panel.

The login screen uses the dark uConsole panel colors by default.
Run `eselect regreet-theme list` to see the themes and which one is active.
Run `eselect regreet-theme set light` as root to choose the silver panel
colors, or use `set dark` to switch back. The choice is saved in
`/etc/greetd/uconsole/regreet.css` and takes effect the next time ReGreet starts.
