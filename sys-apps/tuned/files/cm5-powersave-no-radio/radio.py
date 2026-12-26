#!/usr/bin/env python3
"""Save and restore the radio switches exposed by NetworkManager and BlueZ."""

import json
import os
from pathlib import Path
import sys

import dbus

STATE = Path("/run/cm5-powersave-no-radio.json")
NM = "org.freedesktop.NetworkManager"
BT = "org.bluez.Adapter1"


def network(bus):
    if bus.name_has_owner(NM):
        nm = bus.get_object(NM, "/org/freedesktop/NetworkManager")
        for prop in ("WirelessEnabled", "WwanEnabled"):
            yield prop, nm, NM, prop


def bluetooth(bus):
    if bus.name_has_owner("org.bluez"):
        root = bus.get_object("org.bluez", "/")
        objects = root.GetManagedObjects(dbus_interface="org.freedesktop.DBus.ObjectManager")
        for path, obj in objects.items():
            if BT in obj:
                # The hci number can change on resume.
                yield obj[BT]["Address"], bus.get_object("org.bluez", path), BT, "Powered"


def save(saved):
    tmp = STATE.with_suffix(".tmp")
    tmp.write_text(json.dumps(saved))
    tmp.replace(STATE)


def apply(bus, start):
    try:
        saved = json.loads(STATE.read_text()) if STATE.exists() else {}
        if not start and not saved:
            return True
        return update(bus if bus is not None else dbus.SystemBus(), start, saved)
    finally:
        if not start:
            STATE.unlink(missing_ok=True)


def update(bus, start, saved):
    failed = False
    missing = set(saved)
    for discover in (network, bluetooth):
        try:
            devices = list(discover(bus))
        except dbus.DBusException as error:
            print(f"{discover.__name__}: {error}", file=sys.stderr)
            failed = True
            continue
        for key, device, interface, prop in devices:
            missing.discard(key)
            if not start and key not in saved:
                continue
            props = dbus.Interface(device, dbus.PROPERTIES_IFACE)
            try:
                if key not in saved:
                    saved[key] = bool(props.Get(interface, prop))
                    save(saved)
                props.Set(interface, prop, dbus.Boolean(False if start else saved[key]))
            except dbus.DBusException as error:
                print(f"{key}: {error}", file=sys.stderr)
                failed = True
    if not start:
        for key in missing:
            print(f"{key} unavailable, skipping")
    return not failed


if __name__ == "__main__":
    match sys.argv[1:]:
        case ["start", *_]:
            start = True
        case ["stop", *_]:
            start = False
        case _:
            sys.exit(0)
    os.umask(0o077)
    try:
        sys.exit(not apply(None, start))
    except dbus.DBusException as error:
        sys.exit(str(error))
