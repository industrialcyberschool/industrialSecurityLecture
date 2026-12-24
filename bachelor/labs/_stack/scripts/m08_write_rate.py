#!/usr/bin/env python3
"""Master lab 08: send Modbus writes at a fixed rate, as the independent variable of the experiment.

    python3 /labs/scripts/m08_write_rate.py --rate 10 --duration 20                       # harmless writes
    python3 /labs/scripts/m08_write_rate.py --rate 10 --duration 20 --register 1126 --value 95   # forge HPT

Each write is FC 06 (Write Single Register), all over one TCP connection. By default it writes HR 1130 (`manual`)
with the value it already has, so the plant does not change state; Zeek's ModbusWatch rule still sees an
unsolicited write. With --register 1126 --value V it forges the HPT pressure the PLC sees: the simulation writes the
real value back about every 20 ms, so how often the forged value wins depends on the rate. Keep V between 90 and 99:
the PLC then switches the compressor off (the safe direction) and the system valve stays open.
Prints one line: rate asked, writes sent and acknowledged, seconds taken, achieved rate.
Only against the course lab. Register map: bachelor/labs/_stack/PLANT.md.
"""
import argparse
import time

from pymodbus.client import ModbusTcpClient

ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
ap.add_argument("--rate", type=float, required=True, help="writes per second (> 0)")
ap.add_argument("--duration", type=float, default=20.0, help="seconds")
ap.add_argument("--register", type=int, default=1130, choices=[1126, 1130], help="HR 1130 (default) or 1126 (HPT)")
ap.add_argument("--value", type=int, help="value to write (default: the register's current value)")
ap.add_argument("--host", default="172.18.0.3")
a = ap.parse_args()
if a.rate <= 0:
    raise SystemExit("--rate must be > 0 (the baseline is: send nothing)")

if a.register == 1126 and not (a.value is not None and 90 <= a.value <= 99):
    raise SystemExit("forging HPT (--register 1126) needs --value 90..99 (compressor off, valve open)")
REG = a.register
c = ModbusTcpClient(a.host, port=502, timeout=3)
if not c.connect():
    raise SystemExit(f"no Modbus/TCP connection to {a.host}:502 -- is the lab up (./lab check)?")
value = a.value if a.value is not None else c.read_holding_registers(REG, count=1, device_id=1).registers[0]

n = int(round(a.rate * a.duration))
sent = ok = 0
t0 = time.monotonic()
for i in range(n):
    due = t0 + i / a.rate
    pause = due - time.monotonic()
    if pause > 0:
        time.sleep(pause)
    r = c.write_register(REG, value, device_id=1)
    sent += 1
    ok += 0 if r.isError() else 1
pause = t0 + n / a.rate - time.monotonic()   # the window is the full duration
if pause > 0:
    time.sleep(pause)
took = time.monotonic() - t0
c.close()
print(f"HR {REG} := {value}, rate {a.rate:g}/s: sent {sent}, acknowledged {ok}, in {took:.1f} s ({sent / took:.1f}/s achieved)")
