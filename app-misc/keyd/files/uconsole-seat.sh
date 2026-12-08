udev_seat() {
    properties=$(udevadm info --query=property "$@") || return 1
    device_seat=$(printf '%s\n' "$properties" | sed -n 's/^ID_SEAT=//p')
    printf '%s\n' "${device_seat:-seat0}"
}

keyboard_seat() {
    case "${KEYD_INPUT_DEVICE:-}" in
        /dev/input/event*) udev_seat --name="$KEYD_INPUT_DEVICE" ;;
        *) return 1 ;;
    esac
}
