"""Run with Python and dbus-python. No system bus is needed."""

from contextlib import redirect_stderr, redirect_stdout
from io import StringIO
from pathlib import Path
import sys
import tempfile
from unittest.mock import Mock, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[2] /
                       "sys-apps/tuned/files/cm5-powersave-no-radio"))
import radio

bus = Mock()
nm, root, first, second = Mock(), Mock(), Mock(), Mock()
objects = {"/org/freedesktop/NetworkManager": nm, "/": root,
           "/hci0": first, "/hci1": second}
bus.get_object.side_effect = lambda service, path: objects[path]
adapters = {"/hci0": {radio.BT: {"Address": "AA"}},
            "/hci1": {radio.BT: {"Address": "BB"}}}
root.GetManagedObjects.return_value = adapters
nm.Get.side_effect = [True, False]
first.Get.return_value = True
second.Get.return_value = False

with tempfile.TemporaryDirectory() as tmp, patch.object(
        radio.dbus, "Interface", lambda device, interface: device):
    radio.STATE = Path(tmp) / "state.json"
    assert radio.apply(bus, True)
    assert radio.apply(bus, True)
    for device in (nm, first, second):
        assert all(not call.args[-1] for call in device.Set.call_args_list)
    adapters["/hci3"] = adapters.pop("/hci0")
    objects["/hci3"] = replacement = Mock()
    assert radio.apply(bus, False)
    assert not radio.STATE.exists()
    replacement.Set.assert_called_once_with(radio.BT, "Powered", True)
    second.Set.assert_called_with(radio.BT, "Powered", False)
    assert [call.args[-1] for call in nm.Set.call_args_list] == [False] * 4 + [True, False]
    assert radio.apply(bus, False)

    radio.save({"AA": True, "BB": False})
    del adapters["/hci3"]
    second.Set.side_effect = radio.dbus.DBusException("set failed")
    with redirect_stdout(StringIO()) as out, redirect_stderr(StringIO()) as err:
        assert not radio.apply(bus, False)
    assert "AA" in out.getvalue() and "set failed" in err.getvalue()
    assert not radio.STATE.exists()

    radio.save({"WirelessEnabled": True, "BB": False})
    root.GetManagedObjects.side_effect = radio.dbus.DBusException("BlueZ restarting")
    with redirect_stderr(StringIO()) as err:
        assert not radio.apply(bus, False)
    assert "BlueZ restarting" in err.getvalue()
    nm.Set.assert_called_with(radio.NM, "WirelessEnabled", True)
    assert not radio.STATE.exists()
