# Gentoo on the ClockworkPi uConsole

This overlay supports Gentoo on the ClockworkPi uConsole with Raspberry Pi
Compute Module 4 (CM4) and Compute Module 5 (CM5). It also ships default
settings for desktop apps.

Suspend and resume on CM5 are a priority.

## Current status and kernel

The current kernel is Linux 7.3.9. The `sys-kernel/uconsole-pi-kernel`
package has build options for both CM4 and CM5.
The `sys-kernel/uconsole-pi-kernel-bin` package installs the published
archives. See [kernel archives](.github/README.md#kernel-archives).

- Suspend to RAM (`s2mem`) and resume have been tested on CM5 only.
  The CM5 EEPROM image dated 2026-12-15 includes the CPU hotplug fix in BL31.
  See the [firmware instructions](.github/kernel-release.md) before removing an external BL31.
- While suspended, the kernel wakes every five seconds to check the
  power button. Kernel patches delay bringing PCIe1 back online until
  a full resume. This keeps the NVMe drive asleep during these checks.
- The AXP228 battery controller uses a separate kernel module,
  `axp22x_soft_battery`. The module estimates the battery charge from a
  manually defined curve. The package is `sys-power/axp22x-soft-battery`.

## Logind watchdog after deep sleep on CM5

If the desktop loses access to the login session after resume, check
`journalctl -b -u systemd-logind.service` for a watchdog timeout.
The [forum report](https://forum.clockworkpi.com/t/suspend-to-memory-on-cm5/24114/15)
suggests that brief RTC wakeups may advance the watchdog clock while
logind is still frozen. The cause is still open.

The CM5 profile enables the `cm5` USE flag for `uconsole/system-base`.
The package installs the drop-in with this flag enabled. Reboot after
upgrading to apply it.

`systemctl show -p WatchdogUSec systemd-logind.service` should report
`WatchdogUSec=0`. Keep in mind that this disables watchdog recovery if
logind hangs. To restore it, set `uconsole/system-base -cm5` in
`/etc/portage/package.use`, rebuild the package and reboot. If you also
installed a copy of the drop-in in `/etc/systemd/system`, remove that
copy before rebooting.

## Desktop defaults

The `uconsole/desktop-meta` package installs the uConsole desktop.
Sway is enabled by default. To choose another setup, add one of these
lines to `/etc/portage/package.use`:

```text
uconsole/desktop-meta -sway niri
uconsole/desktop-meta sway niri
```

The first line installs Niri alone. The second installs both sessions.
Select the session in ReGreet.

Packages in `app-config` ship default settings for apps such as Sway,
Waybar, and the ReGreet login screen.

To start a session from a TTY, run `sway-session` or `niri-session`.
`sway-session` starts the systemd session and XDG Autostart after Sway
sets up its display, then cleans up when Sway exits.

The login screen uses the dark uConsole panel colors by default.
Run `eselect regreet-theme list` to see the themes and which one is active.
Run `eselect regreet-theme set light` as root to choose the silver panel
colors, or use `set dark` to switch back. The choice is saved in
`/etc/greetd/uconsole/regreet.css` and takes effect the next time ReGreet starts.
