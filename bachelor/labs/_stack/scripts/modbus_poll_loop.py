#!/usr/bin/env python3
"""Generate steady, legitimate Modbus traffic (an extra HMI-like poller) for baselines and detection labs.

    python3 /labs/scripts/modbus_poll_loop.py &        # every 2 s: FC 03 read of HR 1124-1134 and FC 01 of coils 0-3
    pkill -f modbus_poll_loop                          # stop it
"""
import argparse
import time

from pymodbus.client import ModbusTcpClient

ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
ap.add_argument("--host", default="172.18.0.3")
ap.add_argument("--interval", type=float, default=2.0)
a = ap.parse_args()

c = ModbusTcpClient(a.host, port=502, timeout=3)
try:
    while True:
        if not c.connected:
            c.connect()
        try:
            c.read_holding_registers(1124, count=11, device_id=1)
            c.read_coils(0, count=4, device_id=1)
        except Exception as e:   # the PLC restarts in some labs; keep polling
            print("poll error:", e)
            c.close()
        time.sleep(a.interval)
except KeyboardInterrupt:
    pass
finally:
    c.close()
