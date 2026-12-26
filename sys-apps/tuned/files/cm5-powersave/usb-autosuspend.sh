#!/bin/sh
# Leave the keyboard and its bootloader alone. Keep their hubs awake.
saved=/run/cm5-powersave-usb-control

start() {
	touch "$saved" || return 1
	hubs=" "
	keyboards=" "
	for dev in /sys/bus/usb/devices/*; do
		[ -f "$dev/idVendor" ] || continue
		case "$(cat "$dev/idVendor"):$(cat "$dev/idProduct")" in
			434b:5543|1eaf:*)
				keyboards="$keyboards${dev##*/} "
				path=$(readlink -f "$dev") || return 1
				while [ -f "${path%/*}/idVendor" ]; do
					path=${path%/*}
					hubs="$hubs${path##*/} "
				done ;;
		esac
	done
	for dev in /sys/bus/usb/devices/*; do
		[ -f "$dev/idVendor" ] && [ -f "$dev/power/control" ] || continue
		case $keyboards in *" ${dev##*/} "*) continue ;; esac
		case $hubs in
			*" ${dev##*/} "*) mode=on ;;
			*) mode=auto ;;
		esac
		current=$(cat "$dev/power/control") || continue
		[ "$current" != "$mode" ] || continue
		grep -Fq "$dev " "$saved" || echo "$dev $current" >> "$saved" || return 1
		echo "$mode" > "$dev/power/control" || return 1
	done
}

stop() {
	[ -f "$saved" ] || return 0
	while read -r dev mode; do
		[ -f "$dev/power/control" ] || continue
		echo "$mode" > "$dev/power/control" || return 1
	done < "$saved"
	rm -f "$saved"
}

case $1 in
	start) start ;;
	stop) stop ;;
esac
