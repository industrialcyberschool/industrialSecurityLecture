#!/usr/bin/env python3
"""Write a setpoint of the PLC over Modbus/TCP, without any login: Modbus has none.

    python3 /labs/scripts/modbus_inject.py stop     # HR 1128 := 1, the PLC switches all outputs off
    python3 /labs/scripts/modbus_inject.py run      # HR 1128 := 0, back to normal
    python3 /labs/scripts/modbus_inject.py manual   # HR 1130 := 1, the PLC stops assigning outputs
    python3 /labs/scripts/modbus_inject.py auto     # HR 1130 := 0, back to automatic

Only against the course lab (a PLC you are allowed to change). Watch the HMI while you run it, and always put the
plant back with `run` / `auto`. Register map: bachelor/labs/_stack/PLANT.md.
"""
import argparse

from pymodbus.client import ModbusTcpClient

ACTIONS = {"stop": (1128, 1), "run": (1128, 0), "manual": (1130, 1), "auto": (1130, 0)}
ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
ap.add_argument("action", choices=ACTIONS)
ap.add_argument("--host", default="172.18.0.3")
a = ap.parse_args()

reg, val = ACTIONS[a.action]
c = ModbusTcpClient(a.host, port=502, timeout=3)
if not c.connect():
    raise SystemExit(f"no Modbus/TCP connection to {a.host}:502 -- is the lab up (./lab check)?")
w = c.write_register(reg, val, device_id=1)                 # function code 06, Write Single Register
back = c.read_holding_registers(reg, count=1, device_id=1)  # read it back
print(f"FC 06 write HR {reg} := {val}: {'error ' + str(w) if w.isError() else 'accepted'}; read back {back.registers[0]}")
c.close()
