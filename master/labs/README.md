# Master labs

The Master labs are deeper, multi-hour exercises (3–4 h each typical, 5–6 h
for the bigger ones) that assume the student has already done the Bachelor
course or its equivalent. Each lab is:

- `NN-topic/lab.tex` → `NN-topic-lab.pdf` — the student handout.
- `NN-topic/lab-solutions.tex` → `NN-topic-lab-solutions.pdf` — model
  answers + grading rubric.
- `Makefile` — calls the shared `template/lab.mk` rules.

The Master labs share the course lab with the Bachelor labs: the
[CybICS](https://github.com/CybICS-lab/CybICS) training plant (v1.2.8, MIT)
plus the course services, in `bachelor/labs/_stack/` (see its
[`PLANT.md`](../../bachelor/labs/_stack/PLANT.md) for the process, the
addresses and the register map). The Master labs add the **analysis box**
`master-extras` and some host-side tooling. At Master level the student is
expected to install, version-pin, and reason about their analysis tools
themselves; the analysis box is the fallback that has them all.

## Before you start a Master lab

1. **Start the course lab with the analysis box.** From the repo root:
   ```bash
   cd bachelor/labs/_stack
   ./lab up master      # the plant, the course services, the attacker terminal, master-extras
   ./lab check          # healthy and contained?
   ```
   The attacker terminal is at <http://127.0.0.1:7681> (or `./lab shell`);
   the analysis box opens with `./lab shell master-extras`. The lab has no
   internet: install nothing inside it, bring files in through
   `bachelor/labs/_stack/captures/` (`/labs/captures` in the lab).

2. **Run the Master preflight** (this directory):
   ```bash
   ./preflight.sh
   ```
   It checks the host-side prerequisites listed below and whether the lab
   and the analysis box are running, prints a one-line verdict per lab
   (OK / MISSING `<tool>`), and exits non-zero if anything load-bearing is
   absent. `bachelor/labs/preflight.sh --master` tests the lab itself.

3. **Read the lab PDF**. Each Master lab opens with a `goalbox` stating
   what you will produce and a `notebox` listing the assumed prior
   knowledge.

## Per-lab prerequisites

| Lab | What you need beyond the course lab |
|-----|-----------------------------------------|
| 01 Firmware RE | `binwalk`, `squashfs-tools` (`unsquashfs` / `sasquatch`), `qemu-user-static` (for `qemu-arm-static`), `binutils` (`strings`, `nm`, `objdump`, `file`, `readelf`), `strace`. **Ghidra ≥ 10.x** for the decompilation step. A firmware sample of your own (the lab gives lawful-acquisition guidance: vendor portal, your own device read-out, or the OpenWrt build for a known router family). |
| 02 PLC Ladder RE | The PLC of the course lab (CybICS's OpenPLC runtime) is the target; you read its artefacts (`POUS.c`, `LOCATED_VARIABLES.h`, the `openplc` ELF) in `./lab shell openplc` and copy them out through `/labs/captures`. Host needs: `gdb`, `nm`, `objdump`, `radare2` *or* Ghidra, optionally Python 3 for the `plcrev` helper script you write. |
| 03 Advanced Protocols | Wireshark ≥ 4.x with the `goose`/`sv`/`dlms`/`s7comm-plus` dissectors enabled (default in modern builds). Python 3 with `scapy` (and `scapy.contrib.scada.goose`). Optional: `boofuzz` for the fuzzing stretch. Sample PCAPs from `automayt/ICS-pcap` on GitHub. |
| 04 Offensive ICS | `nmap`, Python 3 with `pymodbus`, `python-snap7` and `asyncua`. Everything attacker-side runs in the lab's attacker terminal, which already has the lot — so on the host you only need `docker` and a shell. |
| 05 Secure-by-Design | A browser. The lab is a written design exercise (zones, conduits, SL-T derivation) that produces an architecture diagram and a vendor SDL contract pack. Optional: `draw.io` desktop or `excalidraw.com` for the diagram. |
| 06 Threat Intelligence | Python 3 with the `stix2` package. The lab also walks the MITRE ATT&CK Navigator (browser) and a Dragos / CISA advisory PDF — no install needed there. |
| 07 Safety/Security | Paper-only: the lab is a guided Cyber-HAZOP / SECOP table on a worked heat-exchanger node. Markdown editor or LaTeX, that's it. |
| 08 Research Methods | Python 3, `pip`, `git`. The lab builds a reproducible artefact (Docker or Nix container, pinned deps, README, archived DOI). Optional: `cosign` for the integrity-signing stretch. |

## Tooling notes

- **Ghidra** is required for §01 and recommended for §02. Install from
  `https://github.com/NationalSecurityAgency/ghidra/releases`. The repo
  does not bundle Ghidra (Apache 2.0, but ~400 MB).
- **Wireshark dissectors** — GOOSE, Sampled Values, MMS and S7comm are
  upstream in Wireshark ≥ 4.0. S7comm-plus is not: it needs the
  third-party plugin by T. Wiens. Stock Wireshark 4.0 has no DLMS/COSEM
  dissector either; §03 has you list your plugin's field names with
  `tshark -G fields` instead of assuming them.
- **PCAPs** — §03 uses a small set of public PCAPs from the
  `automayt/ICS-pcap` GitHub repository; clone it once and point the lab
  at the local path.
- **GOOSE frames in scapy** — stock scapy 2.5 has no `scada.goose`
  contrib (only `scada.iec104` and `scada.pcom`). The §03 spoofing step
  therefore edits the GOOSE PDU as raw BER bytes; no extra package is
  needed. The `master-extras` box carries scapy 2.5.0.

## Want everything in a container instead of on the host?

The analysis box **`master-extras`** (172.18.0.40, `./lab up master`)
carries every host-side tool listed above except Ghidra (a ~400 MB
graphical app): binwalk, squashfs-tools, jefferson, ubi_reader,
qemu-user-static, gdb, tshark, tcpreplay, nmap, scapy 2.5, stix2, boofuzz,
pymodbus 3.11 and asyncua. Open it with:

```bash
bachelor/labs/_stack/lab shell master-extras
```

It has the `master/labs/` tree read only at `/labs/master`, the course
scripts at `/labs/scripts`, the shared captures directory at
`/labs/captures`, and a named volume at `/labs/firmware` so firmware
samples you drop in for §01 survive restarts. On the lab network it
reaches the whole plant at the addresses in `PLANT.md`.

## What this directory does not include

- A bundled firmware image for §01 — license-clean firmware that is also
  pedagogically interesting is hard to ship. The lab walks you through
  lawful acquisition instead (vendor portal, your own device read-out,
  or an OpenWrt build for a known router family).

If that would meaningfully help your delivery it is tracked on the
repository roadmap and patches are welcome.
