# The plant: CybICS v1.2.8 in the course lab

Reference for every lab sheet: the process, the addresses and the PLC's register map. Extracted from the pinned
CybICS release (v1.2.8, commit `b29e74b`, MIT): the PLC program `software/OpenPLC/cybICS.st` (Structured Text,
`TaskMain` every 50 ms) and the process simulation `software/hwio-virtual/hardwareAbstraction.py`, a Modbus/TCP
**client** of the PLC that every ≈ 20 ms reads coils 0–3 and writes the process values below (one physics tick ≈ 1 s).
OpenPLC v3 maps `%QX0.n` to coil n and `%MW n` to holding register 1024 + n (FUXA shows HR + 1).

> **Spoiler for CybICS's own CTF.** This page answers the challenges *HMI Project Recon*, *Plant Physics Sandbox*
> and *Register Map Recon* and comes close to *Packet Anatomy*. If you want to solve them as puzzles, do them on the
> CybICS landing page (http://127.0.0.1:8082) before you read on or start Lab 01. No flags are given here.

## The process

Gas pressure control. A supply refills the **gas storage tank (GST)**; a **compressor** moves gas into the
**high-pressure tank (HPT)**; a **system valve** feeds the consumer. Pressures are integers 0–255, unit "bar" in CybICS.

| Rule (auto mode) | Where | Live 2026-12-22 |
|---|---|---|
| Refill on when GST < 60, off at GST ≥ 240 | `cybICS.st` (gst latch) | refill on below 60 |
| Compressor on when HPT < 60 and GST > 50; off at HPT ≥ 90 or GST ≤ 50 (interlock) | `cybICS.st` (compressor latch) | off at HPT 90; chatters at GST ≈ 50 |
| System valve open while 50 < HPT < 100 | `cybICS.st` | opened at HPT 51 |
| System operational (`sysSen`) while 50 < HPT < 100 and valve open | `hardwareAbstraction.py` | 1 in 60–90 |
| **Blowout valve** (mechanical, not PLC-controlled): opens above 220, closes below 201, vents slower than the compressor fills | `hardwareAbstraction.py` | opened at 220; HPT still rose to 225 |

The plant has **no safety instrumented system (SIS)**: the blowout valve is a mechanical relief in the simulation, and
`stop` is a PLC function. There is **no pump**.

## Network (172.18.0.0/24, internal; the same addresses as upstream CybICS)

| Host | IP | Role |
|---|---|---|
| hwio | 172.18.0.2 | Process simulation; plant view (classic / 3-D) on 8090, `/api/state` |
| openplc | 172.18.0.3 | OpenPLC v3: Modbus/TCP 502, S7 102, DNP3 20000, EtherNet/IP 44818, web UI 8080, REST API 8443 |
| fuxa | 172.18.0.4 | HMI (FUXA) on 1881, polls the PLC every 1 s |
| opcua | 172.18.0.5 | OPC UA server 4840 (mirrors the process values every 2 s) |
| s7com | 172.18.0.6 | S7comm endpoint 1102 |
| engineeringws | 172.18.0.10 | Engineering workstation (noVNC 6080) |
| landing | 172.18.0.20 | CybICS landing page, Theory Path, CTF (upstream: host network) |
| ids | 172.18.0.21 | IDS web UI 8443 (upstream: host network; sees only its own traffic when contained) |
| mqtt | 172.18.0.30 | MQTT broker 1883, anonymous (course service) |
| gateway | 172.18.0.31 | IIoT edge gateway: Modbus reads of the PLC → MQTT topics `cybics/…` every 1 s (course service) |
| master-extras | 172.18.0.40 | Master analysis box (profile `master`; course service) |
| attack-shell / attack-machine | 172.18.0.100 | Attacker terminal 7681 (the course's student workstation), Kali desktop 6081 (profile `full`) |
| ui | 172.18.0.250 | Web proxy: the only container that publishes ports, on 127.0.0.1 only |

The Zeek sensor (course service) has no address of its own: it shares the PLC's network stack and sees all traffic to
and from 172.18.0.3 except the simulation's (hwio, 172.18.0.2; that link stands for the PLC's field I/O). The `span`
container (course service) shares it too: a capture point at the PLC, like a SPAN port (`./lab shell span`, then
`tcpdump -i eth0 -w /labs/captures/<name>.pcap`). The attacker terminal itself sees only its own traffic.

## PLC (172.18.0.3, unit 1): coils

| Coil | Variable | Meaning | Written by |
|---|---|---|---|
| 0 | `heartbeat` (%QX0.0) | Blinks, 20 scans off / 20 on | PLC every scan. **Forced every scan: writes do not persist** |
| 1 | `compressor` (%QX0.1) | Compressor on | PLC in auto or stop: **Forced every scan** then; holds its last value in manual mode, so writable only in manual |
| 2 | `systemValve` (%QX0.2) | System valve open | as coil 1 |
| 3 | `gstSig` (%QX0.3) | Refill of the GST from the supply | as coil 1 |

## PLC (172.18.0.3, unit 1): holding registers

| HR address | Modicon | Variable | Type | Meaning | Written by |
|---|---|---|---|---|---|
| 1124 | 41125 | `gst` (%MW100) | UINT | GST pressure, 0–255 | hwio every ≈ 20 ms. **Forced by the simulation: writes do not persist** (they only fool the PLC until the next update) |
| 1126 | 41127 | `hpt` (%MW102) | UINT | HPT pressure, 0–255 | hwio. **Forced by the simulation: writes do not persist** (the real tank keeps its own value) |
| 1128 | 41129 | `stop` (%MW104) | UINT | 0 = run, ≠ 0 = stop (outputs off) | setpoint: HMI STOP button; persists |
| 1130 | 41131 | `manual` (%MW106) | UINT | 0 = automatic, ≠ 0 = manual (the PLC stops assigning outputs) | setpoint: HMI switch; persists |
| 1132 | 41133 | `systemSen` (%MW108) | UINT | System operational 0/1 | hwio. **Forced by the simulation: writes do not persist** |
| 1134 | 41135 | `boSen` (%MW110) | UINT | Blowout valve open 0/1 | hwio. **Forced by the simulation: writes do not persist** |
| 1200–1206 | 41201–41207 | (%MW176–182) | UINT | ASCII words of a CTF flag (`wireshark_capture`) | hwio. **Forced by the simulation** |
| 1224 | 41225 | `compressorState` (%MW200) | UINT | Compressor latch | PLC in auto, re-evaluated every scan |
| 1226 | 41227 | `gstState` (%MW202) | UINT | Refill latch | PLC in auto, re-evaluated every scan |

No discrete inputs or input registers are used; HR 0–1023 (%QW) are all 0. S7 (Snap7, port 102) exposes %MW n as
DB1002 byte offset 2n (e.g. `stop` = DB1002.DBW208); DNP3 exposes %MW n as analog output 1024 + n.

## Known simulator limit: the process pauses without the PLC

Measured 2026-12-22: when the PLC is unreachable, `hwio`
stays in its reconnect loop and the physics does not step (HPT 71 → 73 bar in 30 s with the compressor coil on). So the lab
cannot show a process running on without its controller. Also: `docker restart` of `openplc` keeps the PLC running for the
10 s grace period (PID 1 is a shell script and ignores SIGTERM); the real outage is the ≈ 2.5–3.5 s after SIGKILL.
