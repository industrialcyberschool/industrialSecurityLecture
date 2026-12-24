#!/usr/bin/env python3
"""Master lab 08: sample what the PLC sees and how fast it answers, as the dependent variables of the experiment.

    python3 /labs/scripts/m08_probe.py --duration 20                 # about every 0.1 s: FC 03 of HR 1124-1134, FC 01 of coils 0-3
    python3 /labs/scripts/m08_probe.py --duration 20 --hpt-value 95  # also: share of samples in which HPT reads 95
    python3 /labs/scripts/m08_probe.py --duration 20 --csv           # one CSV line instead of the sentence

The probe plays the part of an HMI. Per sample it times the FC 03 round trip and records the HPT value and the
compressor coil. The gap between samples is random (0.5 to 1.5 times --interval): a fixed gap could lock onto the
period of a writer and see always or never what it wrote (aliasing). Prints: samples, median and 95th-percentile round-trip time (ms), share of samples with the
compressor on, share with HPT equal to --hpt-value (if given), errors. CSV columns:
samples,rtt_p50_ms,rtt_p95_ms,compressor_on,hpt_match,errors. Only reads; safe to run at any time.
"""
import argparse
import random
import statistics
import time

from pymodbus.client import ModbusTcpClient

ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
ap.add_argument("--duration", type=float, default=20.0, help="seconds")
ap.add_argument("--interval", type=float, default=0.1, help="mean seconds between samples")
ap.add_argument("--hpt-value", type=int, help="count the samples in which HR 1126 (HPT) equals this value")
ap.add_argument("--host", default="172.18.0.3")
ap.add_argument("--csv", action="store_true", help="print one CSV line")
a = ap.parse_args()

c = ModbusTcpClient(a.host, port=502, timeout=3)
if not c.connect():
    raise SystemExit(f"no Modbus/TCP connection to {a.host}:502 -- is the lab up (./lab check)?")
rtt, comp, match, errors = [], 0, 0, 0
t0 = time.monotonic()
while time.monotonic() - t0 < a.duration:
    time.sleep(random.uniform(0.5, 1.5) * a.interval)
    try:
        s = time.perf_counter()
        hr = c.read_holding_registers(1124, count=11, device_id=1)
        ms = (time.perf_counter() - s) * 1000
        co = c.read_coils(0, count=4, device_id=1)
        if hr.isError() or co.isError():
            errors += 1
            continue
    except Exception:
        errors += 1
        c.close()
        c.connect()
        continue
    rtt.append(ms)
    comp += 1 if co.bits[1] else 0
    match += 1 if a.hpt_value is not None and hr.registers[2] == a.hpt_value else 0
c.close()
n = len(rtt)
if not n:
    raise SystemExit(f"no successful sample in {a.duration:g} s ({errors} errors)")
rtt.sort()
p50, p95 = statistics.median(rtt), rtt[min(n - 1, int(0.95 * n))]
hm = f"{match / n:.3f}" if a.hpt_value is not None else ""
if a.csv:
    print(f"{n},{p50:.2f},{p95:.2f},{comp / n:.3f},{hm},{errors}")
else:
    hpt = f", HPT = {a.hpt_value} in {match / n:.1%}" if a.hpt_value is not None else ""
    print(f"{n} samples: RTT median {p50:.2f} ms, p95 {p95:.2f} ms; compressor on in {comp / n:.1%}{hpt}; {errors} errors")
