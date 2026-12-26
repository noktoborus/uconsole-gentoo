## Hardware testing

Only the **CM5 kernel with 4 KiB pages** was tested on hardware. The CM4
and CM5 16 KiB kernels are untested on hardware.

The kernel includes patches for suspend to RAM and resume on CM5.
On CM5, the 2026-12-15 EEPROM image includes the BL31 fix for CPU hotplug.
This image is in the `latest` channel of `dev-embedded/rpi-eeprom`.
Installing the package alone does not flash the EEPROM.
After booting with the updated EEPROM, check the date with `rpi-bootloader-version`.
Remove `armstub=bl31-rpi5.bin` from `/boot/config.txt` and reboot.
Check suspend and resume before removing the external BL31 file.

By default, the RTC wakes the CM5 every eight seconds to check the AXP228
power button. The kernel looks up the AXP228 on the I²C bus before suspend
and checks that it has a register map and an IRQ. During polling it
reads the button status over I²C. A read error stops polling and lets
the system resume.

## Archives and boot

The CM4 and CM5 each have a kernel archive and a separate
`kernel-devel` archive. The CM5 kernel archive includes both
`kernel_2712.img` (4 KiB) and `kernel_2712_16k.img` (16 KiB),
their own modules, and shared DTBs and overlays.

The CM5 `kernel-devel` archive includes both build trees. Its
`/usr/src/linux` link points to the 4 KiB tree. Use
`/lib/modules/<kernelrelease>/build` to build an external module
for a specific kernel.

`sys-boot/uconsole-pi-firmware` supplies the boot configuration.
With its stock configuration, CM5 boots 4 KiB by default.
`sudo reboot '0 tryboot'` selects 16 KiB for one boot.

## Battery monitoring and shutdown

On a uConsole with a Raspberry Pi CM5 and a HackerGadgets 21700 battery
board, the AXP228 was observed to stop responding on I²C while the CM5
kept running. The cause of the I²C failure is still unknown.

The separate kernel module reads battery voltage, charge current, and
discharge current from the AXP22x. It counts a sample as a bus failure
when all three reads return `-ENXIO`. With the default
overlay, the module marks battery readings unavailable after 60 seconds
of consecutive failed samples. After 180 seconds from the first failure,
it asks the kernel to shut down. A good sample resets the timer.

This gives Linux a chance to shut down while power is still available
and limits further discharge when the PMIC can no longer report cell
voltage. The module is available as `sys-power/axp22x-soft-battery`.
[axp22x-soft-battery kernel module](https://github.com/noktoborus/axp22x-soft-battery/tree/7289c2c1c28609d9bb3433fb3d8a670523727ee4/module)

## AXP22x power button

The CM5 overlay sets these defaults. The Linux input device sends an
event. The desktop or logind decides what action to take.

| Press | Default |
| --- | --- |
| Short | `EV_KEY` / `KEY_DISPLAYTOGGLE` |
| Long, at 2.5 seconds | `EV_KEY` / `KEY_SLEEP` |
| Held for 10 seconds | The PMIC cuts power in hardware |

The `pek-short-press` and `pek-long-press` nodes set the event type
(`linux,input-type`) and code (`linux,code`). Use `EV_KEY` (1) with a
`KEY_*` code to send a key down and up, or `EV_SW` (5) with an
`SW_*` code to toggle a switch state. Find the codes in
`linux/input-event-codes.h`. With either press node set, the driver
sends the configured press events in place of the usual `KEY_POWER`
events on the physical button edges. On systemd, `HandleSuspendKey=`
in `logind.conf` controls the default action for `KEY_SLEEP`.

| Device tree setting | Values in milliseconds |
| --- | --- |
| `x-powers,time-ms` in `pek-long-press` | 1000, 1500, 2000, 2500 |
| `x-powers,pek-power-off-ms` on the PMIC node | 4000, 6000, 8000, 10000. Use 0 to disable the hardware cut-off. |

The PEK device also exposes `startup` and `shutdown` sysfs attributes.
On the AXP228, `startup` sets the hold time to power on (128, 1000,
2000 or 3000 ms). When hardware cut-off is enabled, `shutdown` changes
its timeout while the system is running. The device tree sets the
cut-off again on boot.

### Change the CM5 overlay

Use `fdtget` and `fdtput` from the Device Tree Compiler tools. This
example keeps the default key codes, changes the long press to
2 seconds and keeps the hardware cut-off at 10 seconds.

```sh
cd /boot/overlays
sudo cp clockworkpi-uconsole-cm5.dtbo clockworkpi-uconsole-cm5-custom.dtbo
overlay=clockworkpi-uconsole-cm5-custom.dtbo
pmic=$(fdtget -t s "$overlay" /__symbols__ axp22x)

sudo fdtput -t i "$overlay" "$pmic/pek-short-press" linux,input-type 1
sudo fdtput -t i "$overlay" "$pmic/pek-short-press" linux,code 431
sudo fdtput -t i "$overlay" "$pmic/pek-long-press" linux,input-type 1
sudo fdtput -t i "$overlay" "$pmic/pek-long-press" linux,code 142
sudo fdtput -t i "$overlay" "$pmic/pek-long-press" x-powers,time-ms 2000
sudo fdtput -t i "$overlay" "$pmic" x-powers,pek-power-off-ms 10000
```

In `/boot/config.txt`, replace `dtoverlay=clockworkpi-uconsole-cm5`
with `dtoverlay=clockworkpi-uconsole-cm5-custom` under `[pi5]`. Reboot
and check the input events with `evtest`. Make a fresh copy from the
new overlay and reapply the settings when updating the kernel.
