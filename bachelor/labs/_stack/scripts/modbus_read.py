#!/usr/bin/env python3
"""Read the plant's state from the PLC over Modbus/TCP, the way the HMI does (read only).

    python3 /labs/scripts/modbus_read.py            # one reading
    python3 /labs/scripts/modbus_read.py -n 5       # five readings, one a second

Register map: bachelor/labs/_stack/PLANT.md (CybICS v1.2.8). No login: Modbus has none.
"""
import argparse
import time

from pymodbus.client import ModbusTcpClient

ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
ap.add_argument("--host", default="172.18.0.3")
ap.add_argument("-n", type=int, default=1, help="number of readings (default 1)")
a = ap.parse_args()

c = ModbusTcpClient(a.host, port=502, timeout=3)
if not c.connect():
    raise SystemExit(f"no Modbus/TCP connection to {a.host}:502 -- is the lab up (./lab check)?")
for i in range(a.n):
    hr = c.read_holding_registers(1124, count=11, device_id=1)
    co = c.read_coils(0, count=4, device_id=1)
    if hr.isError() or co.isError():
        raise SystemExit(f"error answer: {hr if hr.isError() else co}")
    r, b = hr.registers, co.bits
    print(f"GST {r[0]:3d} bar | HPT {r[2]:3d} bar | stop {r[4]} | manual {r[6]} | operational {r[8]} | blowout {r[10]}"
          f" || compressor {int(b[1])} | valve {int(b[2])} | refill {int(b[3])} | heartbeat {int(b[0])}")
    if i + 1 < a.n:
        time.sleep(1)
c.close()
