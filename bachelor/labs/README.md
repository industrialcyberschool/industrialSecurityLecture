# Labs -- Industrial Security (Bachelor)

One lab per section, numbered like the slides and exercises. Every hands-on lab, Bachelor and Master, runs on **one
local lab**: the [CybICS](https://github.com/CybICS-lab/CybICS) training plant (v1.2.8, MIT) plus a few course
services, in `_stack/`.

## Layout

```
labs/
├── _stack/                  # the course lab
│   ├── lab                  # launcher: ./lab up | status | check | shell | reset | down | docs
│   ├── compose.yml          # CybICS (pinned by digest) + course services
│   ├── PLANT.md             # the process, the addresses, the PLC's register map
│   ├── checks/              # containment and health check (run by ./lab up and ./lab check)
│   ├── scripts/             # course helper scripts (read only at /labs/scripts in the lab)
│   ├── student/             # the attacker terminal: CybICS attack shell + tshark, MQTT clients
│   ├── master-extras/       # the Master analysis box (./lab up master)
│   ├── mqtt/, zeek/         # broker and Zeek configuration
│   ├── landing/             # the course page (http://127.0.0.1:8000)
│   └── captures/            # your captures (pcap) land here
├── preflight.sh             # tests the whole lab before Day 1
├── NN-topic/                # lab.tex -> NN-topic-lab.pdf, lab-solutions.tex -> NN-topic-lab-solutions.pdf
└── Makefile                 # builds every lab PDF
```

## Build the lab sheets (PDFs)

```bash
make -C bachelor/labs              # every lab sheet
make -C bachelor/labs/04-protocols # one lab
bachelor/labs/_stack/lab docs      # without LaTeX: in a TeX Live container
```

## Run the lab

Needs Docker 28 or newer (Docker Desktop with WSL 2 on Windows, or Docker Engine with the Compose plugin) and about
8 GB of disk. The first start downloads the pinned CybICS images (about 4 GB) and builds two small images.

```bash
cd bachelor/labs/_stack
./lab up          # start; waits for every service and checks that the lab is contained
./lab shell       # the attacker terminal (also in the browser: http://127.0.0.1:7681)
./lab status      # containers, memory, web addresses
./lab reset       # back to the start state (Zeek logs and the plant's saved state are deleted)
./lab down        # stop
```

`./lab up master` adds the Master analysis box, `./lab up full` the Kali desktop and the engineering workstation of
CybICS. A port that is taken on your computer can be moved, for example `LAB_PORT_OPENPLC=18080 ./lab up`
(the names are in `compose.yml`).

| Web page (127.0.0.1 only)         | Port | What it is |
|-----------------------------------|------|------------|
| Course page                       | 8000 | every lab sheet as PDF |
| Attacker terminal                 | 7681 | 172.18.0.100: nmap, tcpdump, tshark, scapy, pymodbus, snap7, MQTT clients |
| HMI (FUXA)                        | 1881 | the operator's screen |
| Plant view                        | 8090 | the simulated process |
| OpenPLC                           | 8080 | the PLC's web interface |
| CybICS landing page               | 8082 | CybICS's own Theory Path and CTF |
| CybICS IDS                        | 8443 | CybICS's rule-based IDS |

Inside the lab (172.18.0.0/24): the CybICS plant (process simulation .2, PLC .3, HMI .4, OPC UA .5, S7 .6), the course's
MQTT broker (.30) and edge gateway (.31, publishes the plant over MQTT), a Zeek sensor and a capture point (`span`)
in the PLC's network stack, and the attacker terminal (.100). The full map is in [`_stack/PLANT.md`](_stack/PLANT.md).

## The labs

| #  | Lab                                                          | Time         | Lab stack? |
|----|--------------------------------------------------------------|--------------|------------|
| 01 | Where Is the Industrial Security?                            | 60–90 min    | yes |
| 02 | Inside a Control Loop -- Reading a Live PLC                  | 60–90 min    | yes |
| 03 | Network Architecture -- Purdue, Zones, and Conduits          | 75–90 min    | yes |
| 04 | Three Protocols on the Wire -- Modbus, OPC UA, MQTT          | 90–120 min   | yes |
| 05 | Reproducing a Stuxnet-Shape on the Lab Plant                 | 90–120 min   | yes |
| 06 | Find, Score, and Triage a Real OT Vulnerability              | 75–105 min   | yes (Part D) |
| 07 | Cyber-PHA on the CybICS Gas Plant                            | 60–90 min    | read-only step |
| 08 | Passive OT IDS with Zeek -- Tuning Rules Against Modbus Attacks | 105–135 min | yes |
| 09 | IEC 62443-3-2 -- Zone & Conduit Risk Assessment              | 75–105 min   | evidence steps |
| 10 | Incident Response -- Tabletop and First-Response Forensics   | 90–120 min   | forensics part |

## CybICS's own challenges

CybICS ships CTF challenges and a Theory Path on its landing page (http://127.0.0.1:8082). Several labs point to a
matching challenge ("Go further"). The course sheets never give a flag or a challenge's solution, but
`_stack/PLANT.md` and the lab sheets do name the PLC's registers and thresholds, which answers *HMI Project Recon*,
*Plant Physics Sandbox* and *Register Map Recon* and comes close to *Packet Anatomy*. Students who want those as a
puzzle should do them before Lab 01.

## Safety and containment

- Only attack systems you own or are allowed to test. Everything in this course runs against the lab.
- The lab network is internal: no route to the internet, and your computer has no IPv4 address on it. Only one proxy
  publishes the web pages, on 127.0.0.1. `./lab check` verifies that, and that the plant works; if it fails, run
  `./lab down` and do not use the lab until it passes.
- Known limit: your computer's side of the lab network still has an IPv6 link-local address, and the kernel may send
  multicast name announcements (mDNS/LLMNR, with your computer's host name) into the lab, where Zeek and captures see
  them. The lab containers have no IPv6, so they cannot reach your computer this way.
- The helper scripts default to the lab addresses (172.18.0.x). Never point them at real industrial devices without
  explicit written authorisation.
- Treat captures and screenshots as sensitive, even from the lab.
