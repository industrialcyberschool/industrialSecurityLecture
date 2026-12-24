<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/readme-header-dark.png">
  <img alt="Industrial Cyber School" src=".github/assets/readme-header-light.png">
</picture>

# Industrial Security Lecture

### Industrial Cyber School · a classroom-ready university course on ICS / OT security

**Slides, speaker notes, exercises, labs and a one-command Docker lab stack, for a Bachelor and a Master course.**

[![Build](https://github.com/industrialcyberschool/industrialSecurityLecture/actions/workflows/build.yml/badge.svg)](https://github.com/industrialcyberschool/industrialSecurityLecture/actions/workflows/build.yml)
[![Lab stack](https://github.com/industrialcyberschool/industrialSecurityLecture/actions/workflows/lab-stack.yml/badge.svg)](https://github.com/industrialcyberschool/industrialSecurityLecture/actions/workflows/lab-stack.yml)
[![Release](https://github.com/industrialcyberschool/industrialSecurityLecture/actions/workflows/release.yml/badge.svg)](https://github.com/industrialcyberschool/industrialSecurityLecture/actions/workflows/release.yml)
[![License: CC BY-SA 4.0](https://img.shields.io/badge/License-CC%20BY--SA%204.0-5A6672.svg)](LICENSE-CONTENT)
[![Code: MIT](https://img.shields.io/badge/code-MIT-5A6672.svg)](LICENSE)
[![Industrial Cyber School](https://img.shields.io/badge/Industrial%20Cyber%20School-15191E.svg)](https://industrialcyberschool.com/)
[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-ffdd00?logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/mniedermaier)

**[Download the PDFs from the latest release](https://github.com/industrialcyberschool/industrialSecurityLecture/releases/latest)** · or build them yourself with `make`

</div>

---

> Built for **IT students** with no electrical-engineering background. Every OT concept is anchored to an IT analogue (PLC ≈ embedded controller with a hard real-time loop, Modbus ≈ tiny KV store at 16-bit offsets, scan cycle ≈ event loop, historian ≈ time-series DB). You can run the lab plant on a laptop.

## Table of contents

- [Why this exists](#why-this-exists)
- [What you get](#what-you-get)
- [Quick start](#quick-start)
- [Course outline](#course-outline)
- [Lab stack architecture](#lab-stack-architecture)
- [Repository layout](#repository-layout)
- [Build targets](#build-targets)
- [Customising / rebranding](#customising--rebranding)
- [Continuous integration](#continuous-integration)
- [Contributing](#contributing)
- [Roadmap](#roadmap)
- [License](#license)
- [How this course is made](#how-this-course-is-made)
- [Support the project](#support-the-project)
- [Acknowledgements](#acknowledgements)

---

## Why this exists

OT cybersecurity sits awkwardly between two worlds. IT-trained students don't know what a PLC is; control engineers don't know what a CVE is; the textbooks assume one and skip the other. This course is the bridge. It is:

- **Heavily IT-flavoured.** Every ICS concept is introduced with an IT analogue so an SRE, web-app engineer, or pen-tester can follow without a primer on relay logic.
- **Hands-on.** Eighteen labs on one local lab, started with `./lab up`: the [CybICS](https://github.com/CybICS-lab/CybICS) training plant (a real OpenPLC runtime controlling a simulated gas-pressure process, a FUXA HMI, OPC UA and S7), plus an MQTT edge gateway, a Zeek sensor and an attacker terminal with everything pre-installed. Contained: no route to the internet or your network.
- **Anchored to the standards practitioners actually cite.** IEC 62443 is the spine — every section ties back to specific parts (1-1 concepts, 2-1 program, 3-2 risk/zones, 3-3 FRs 1–7, 4-1 SDL, 4-2 components).
- **Part of [Industrial Cyber School](https://industrialcyberschool.com/).** Same brand, palette and errata channel as the [OT Security Notes](https://industrialcyberschool.com/notes/): hands-on OT security, from PLC to policy.
- **Rebrandable in two minutes.** Point `branding.tex` at your own logo, set two hex codes and a series line, re-run `make`. Done.
- **Free.** Course material is CC BY-SA 4.0; code (Dockerfiles, Python helpers, Make rules) is MIT.

## What you get

<table>
<tr>
<th>Course content</th><th>Per-section artefacts</th><th>Course-wide handouts</th>
</tr>
<tr>
<td valign="top">

**10 Bachelor sections** (IT students, no EE/PLC background assumed):

- Introduction & threat picture
- ICS & SCADA fundamentals
- Network architectures (Purdue)
- Industrial protocols
- Threats & case studies
- Vulnerabilities & assessment
- Risk management
- Defense in depth
- Standards & compliance
- Incident response

**8 Master sections** (deeper, assumes Bachelor + EE/CS familiarity):

- Firmware reverse engineering
- PLC ladder reverse engineering
- Advanced ICS protocols (S7commPlus, GOOSE, OPC UA, DLMS/COSEM)
- Offensive ICS in authorised labs
- Secure-by-design architectures (IEC 62443 in greenfield design)
- Threat intelligence for OT (Diamond Model, ATT&CK for ICS)
- Safety/security co-engineering (IEC 61508/61511 + 62443)
- Research methods & seminar work

Bachelor and Master sections cross-reference each other so students can navigate prerequisites.

</td>
<td valign="top">

For every section in both courses:

- `slides.pdf` — projector deck (~200 Bachelor + ~160 Master frames)
- `notes.pdf` — slide-on-left + speaker-notes-on-right
- `exercises.pdf` — 8–10 scenario-driven exercises
- `solutions.pdf` — model answers + grader rubric
- `lab.pdf` — 60–135 min hands-on exercise

Every non-trivial-fact slide carries a `\source{}` line; references frames aggregate citations per section.

</td>
<td valign="top">

- `delivery-schedule.pdf` — 5-day per-slot timetable
- `acronyms.pdf` — ~120 OT/IT/security acronyms
- `cheatsheets.pdf` — 4-page quick ref: Modbus, OPC UA, CVSS-for-OT, NIS2/CRA timelines

</td>
</tr>
</table>

## Quick start

### Build the PDFs

```bash
# Prerequisites: TeX Live (any modern distro, with LuaLaTeX) + latexmk + GNU Make + Python 3
# The brand fonts (Barlow, IBM Plex Mono) are vendored in template/fonts/.
git clone https://github.com/industrialcyberschool/industrialSecurityLecture.git
cd industrialSecurityLecture
make verify          # builds every PDF; fails if any LaTeX log has 'Overfull'
```

A green `make verify` means every slide, exercise, lab, and handout has compiled cleanly and nothing overflows a page.

### Bring up the lab

Needs Docker 28 or newer (Docker Desktop with WSL 2 on Windows) and about 8 GB of disk.

```bash
cd bachelor/labs/_stack
./lab up                 # the CybICS plant + course services; checks that the lab is contained
./lab shell              # the attacker terminal (also in the browser: http://127.0.0.1:7681)

# inside the attacker terminal:
python3 /labs/scripts/modbus_read.py
# → GST  80 bar | HPT  84 bar | stop 0 | manual 0 | operational 1 | blowout 0 || compressor 1 | valve 1 | ...
```

`./lab up` prints the web pages, all on 127.0.0.1 only: the course page with every lab sheet (<http://127.0.0.1:8000>), the HMI (1881), the plant view (8090), OpenPLC (8080), and CybICS's own landing page with its Theory Path and CTF (8082). `./lab up master` adds the Master analysis box, `./lab up full` the Kali desktop and the engineering workstation of CybICS.

> **PDFs are built from source, not committed to git.** On a fresh clone the course page has no PDFs yet. Build them once with the top-level `make` (above), or, with Docker only, with `./lab docs` (TeX Live in a container, about 5 GB, one-time).

### Stop it

```bash
./lab down     # stop the lab (captures in _stack/captures/ stay)
./lab reset    # back to the start state
```

## Course outline

### Bachelor (~40 h)

| #  | Section                                | IEC 62443 anchor                       | Lab                                          | Lab time     |
|----|----------------------------------------|----------------------------------------|----------------------------------------------|--------------|
| 01 | Introduction to Industrial Security    | 1-1 concepts                           | Orientation + first Modbus read              | 60–90 min    |
| 02 | ICS & SCADA Fundamentals               | 1-2 glossary, 4-2 components           | Control loop end-to-end on the CybICS plant  | 60–90 min    |
| 03 | Industrial Network Architectures       | 3-2 zones & conduits, 3-3 SR 5         | Purdue mapping + firewall ruleset            | 75–90 min    |
| 04 | Industrial Protocols                   | 3-3 FR 1–7, 4-2 CRs                    | Modbus + OPC UA + MQTT side-by-side          | 90–120 min   |
| 05 | Threat Landscape & Case Studies        | 1-1 threat actors, 3-3 SL 1–4          | Reproduce a Stuxnet-shape, detect in Zeek    | 90–120 min   |
| 06 | Vulnerabilities & Assessment           | 4-1 SDL, 2-3 patch mgmt                | CISA advisory walk + CVSS for OT             | 75–105 min   |
| 07 | Risk Management                        | 3-2 risk methodology, 2-1 program      | Cyber-PHA on the lab plant                   | 60–90 min    |
| 08 | Defense in Depth                       | 3-3 FR 1–7 (Foundational Requirements) | Zeek tuning against simulated attacks        | 105–135 min  |
| 09 | Standards, Compliance, Governance      | 62443 certification + NIS2 + CRA       | IEC 62443-3-2 zoning walkthrough             | 75–105 min   |
| 10 | Incident Response & Recovery           | 2-1 IR program, 3-3 SR 6               | Tabletop + Zeek-log forensics                | 90–120 min   |

Day-by-day pacing is in `bachelor/handouts/delivery-schedule.pdf`.

### Master (~60 h)

| #  | Section                                | Standards anchor                                | Lab focus                                            |
|----|----------------------------------------|-------------------------------------------------|------------------------------------------------------|
| 01 | Firmware Reverse Engineering           | OWASP FSTM + 62443-4-1 + ISO/IEC 29147          | binwalk → Ghidra on a real firmware image            |
| 02 | PLC Ladder Reverse Engineering         | IEC 61131-3 + 62443-4-2 CR 3.4                  | Lift ST/LD from OpenPLC artefacts, spot logic bombs  |
| 03 | Advanced ICS Protocols                 | IEC 62351 + IEC 61850 + OPC UA Parts 2/4        | S7commPlus dissection, GOOSE spoof in Wireshark      |
| 04 | Offensive ICS in Authorised Labs       | MITRE ATT&CK for ICS + ICS Cyber Kill Chain     | Contained pentest of the CybICS lab                  |
| 05 | Secure-by-Design Architectures         | IEC 62443-3-2 / -3-3 / -4-1 / -4-2 + NIST 800-207 | SL-T derivation + vendor SDL contract pack         |
| 06 | Threat Intelligence for OT             | Diamond Model + ATT&CK for ICS + STIX 2.1       | Industroyer2 walk-through; PIR authoring             |
| 07 | Safety / Security Co-Engineering       | IEC 61508 + 61511 + 62443 + ISA TR84.00.09      | Cyber-HAZOP / SECOP table on a worked node           |
| 08 | Research Methods and Seminar Work      | ACM AE badging + Cook & Campbell + ISO 29147    | Reproducible artefact + seminar presentation         |

## Lab architecture

All labs, Bachelor and Master, run on **one** local lab: no cloud account, no licence, no PLC hardware. The plant is [CybICS](https://github.com/CybICS-lab/CybICS) v1.2.8 (MIT), pinned by image digest, in the same contained setup as the [course lab of Industrial Cyber School](https://github.com/industrialcyberschool/labs); the course adds its own services next to it.

```
┌────────────────────────────────────────────────────────────────────────────┐
│  Your computer: web pages on 127.0.0.1 only, through one proxy (ui)        │
│    8000 course page + lab sheets   7681 attacker terminal   1881 HMI       │
│    8090 plant view   8080 OpenPLC   8082 CybICS landing/CTF   8443 IDS     │
│    captures (pcap) in bachelor/labs/_stack/captures/                       │
│                                                                            │
│  ┌── lab network 172.18.0.0/24: internal, no route out ──────────────────┐ │
│  │ CybICS  hwio .2 (process simulation)   fuxa .4 (HMI)                  │ │
│  │         openplc .3 (Modbus 502, S7 102, DNP3, EtherNet/IP, web 8080)  │ │
│  │         opcua .5   s7com .6   landing .20   ids .21                   │ │
│  │ course  mqtt .30 (broker)   gateway .31 (Modbus -> MQTT)              │ │
│  │         zeek + span: in the PLC's network stack (sensor, SPAN port)   │ │
│  │         attack-shell .100 (attacker terminal)   master-extras .40     │ │
│  └───────────────────────────────────────────────────────────────────────┘ │
└────────────────────────────────────────────────────────────────────────────┘
```

The register map, the process rules and every address are in [`bachelor/labs/_stack/PLANT.md`](bachelor/labs/_stack/PLANT.md). `./lab up` and `./lab check` run `checks/containment.sh`: the lab network is internal, nothing is privileged or uses the host network, only the proxy publishes pages (on 127.0.0.1), the lab cannot reach the internet or your computer, and the plant, the gateway and Zeek work.

**Before Day 1**, run the preflight. It starts the lab, tests every service the labs use and stops it again:

```bash
bachelor/labs/preflight.sh            # start, test, stop
bachelor/labs/preflight.sh --master   # also the Master analysis box
bachelor/labs/preflight.sh --keep     # leave the lab running afterwards
```

## Repository layout

```
.
├── README.md                  ← you are here
├── BRANDING.md                ← rebrand the whole course in two minutes
├── CLAUDE.md                  ← repo invariants (no overfull, typography, ...)
├── LICENSE                    ← MIT (code)
├── LICENSE-CONTENT            ← CC BY-SA 4.0 (slides, labs, exercises)
├── Makefile                   ← top-level build entry point
│
├── .github/
│   ├── workflows/             ← CI/CD: build, release, lab-stack smoke test
│   ├── ISSUE_TEMPLATE/
│   └── PULL_REQUEST_TEMPLATE.md
│
├── branding.tex               ← user-editable: logo, series line, colours, author
├── branding/
│   └── examples/              ← ready-made themes for rebranding
│
├── template/                  ← shared LaTeX preamble + TikZ styles + Make rules
│   ├── ics-brand.tex          ← Industrial Cyber School fonts, palette, identity
│   ├── slides-preamble.tex
│   ├── sheet-chrome.tex       ← A4 header / footer / title panel (sheets, labs)
│   ├── exercise-preamble.tex
│   ├── lab-preamble.tex
│   ├── tikz-styles.tex
│   ├── brand/                 ← Industrial Cyber School logo + marks (PDF)
│   ├── fonts/                 ← Barlow + IBM Plex Mono (SIL OFL 1.1)
│   └── *.mk
│
├── bachelor/                  ← introductory course (~40 h, course-ready)
│   ├── Makefile
│   ├── handouts/              ← delivery-schedule, acronyms, cheatsheets
│   ├── sections/NN-topic/     ← slides.tex → slides.pdf + notes.pdf
│   ├── exercises/NN-topic/    ← exercises.tex + solutions.tex
│   └── labs/
│       ├── preflight.sh       ← test the lab before Day 1
│       ├── _stack/            ← ./lab, compose.yml, PLANT.md, scripts/, zeek/, mqtt/
│       └── NN-topic/lab.tex
│
└── master/                    ← advanced course (~60 h, lecture-ready)
    ├── README.md
    ├── sections/, exercises/, labs/
    └── Makefile
```

## Build targets

```bash
# Everything
make                       # builds slides, notes, exercises, solutions, labs, handouts
make verify                # build + fail if any LaTeX log contains 'Overfull'
make clean                 # remove LaTeX intermediates
make distclean             # also remove PDFs

# By artefact class
make slides                # slide decks only (both courses)
make exercises             # exercise sheets only
make solutions             # solution sheets only

# By course
make -C bachelor           # everything in the Bachelor
make -C bachelor slides    # Bachelor slides only
make -C bachelor labs      # Bachelor labs only
make -C bachelor handouts  # delivery-schedule + acronyms + cheatsheets

# A single section / lab
make -C bachelor/sections/03-network-architecture
make -C bachelor/labs/04-protocols
```

`make verify` is the CI gate. It builds everything, then greps every LaTeX log for `^Overfull` and exits non-zero if any line matches. No silent overflow.

## Customising / rebranding

The PDFs ship in the **Industrial Cyber School** brand: Barlow and IBM Plex Mono, the HMI palette ("grey is normal, colour means something"), dark title cards with the ISA-5.1 tag bubble, and a light slide layout. The brand lives in [`template/ics-brand.tex`](template/ics-brand.tex) and [`branding.tex`](branding.tex).

The course is still designed to be **rebranded for your institution in two minutes** — no LaTeX surgery required. Edit `branding.tex`:

```latex
\renewcommand{\companyLogo}{../../../branding/my-logo}   % logo for the dark title / closing frames
\renewcommand{\companyMark}{../../../branding/my-mark}   % small mark in the slide footer
\renewcommand{\companyMarkDark}{../../../branding/my-mark-on-dark}   % small mark on dark surfaces
\renewcommand{\courseSeries}{ACME Industrial Security Training}
\definecolor{slideAccent}{HTML}{00205B}      % dark surfaces
\definecolor{slideSecondary}{HTML}{00A0DC}   % accent on those surfaces
\renewcommand{\courseAuthor}{Jane Doe}
\renewcommand{\courseInstitute}{Department of Computer Science}
```

Re-run `make`. The new logo, colours and series line roll out across every PDF. Full instructions in [`BRANDING.md`](BRANDING.md); example themes live in `branding/examples/`.

> The Industrial Cyber School name, logo and mark are **not** covered by the CC BY-SA 4.0 licence. If you redistribute a modified version, rebrand it and do not imply endorsement.

## Continuous integration

The repository ships three GitHub Actions workflows:

| Workflow            | Trigger                                  | What it does |
|---------------------|------------------------------------------|--------------|
| `build.yml`         | every push / PR to `main`                | Build all PDFs in a TeX Live container; run `make verify`; upload artefacts |
| `release.yml`       | git tag `v*`                             | Build PDFs; attach them to a GitHub Release |
| `lab-stack.yml`     | weekly, manual, and on lab changes       | `preflight.sh --master`: `./lab up`, containment check, service tests; stop |

Workflow definitions live in `.github/workflows/`. They build inside the official `texlive/texlive` container image (LuaLaTeX), so contributors don't need TeX Live locally to verify their changes will pass CI.

## Contributing

Patches and reports are welcome. Before opening a PR:

1. Run `make distclean && make verify` locally. The CI runs the same check; a clean log is the floor.
2. Read [`CLAUDE.md`](CLAUDE.md) — it lists the **load-bearing invariants** of the repo: no overfull boxes, typography rules, TikZ rules (arrows don't cross nodes, labels sit clearly off the line, no two nodes share pixels), source-citation policy (CISA advisories cited by ID + date, IEC standards by number + year, no invented URLs).
3. Keep the IT-student lens. Every new ICS/OT term needs an IT analogue on first use.
4. If you add a new lab or section, include a `\source{...}` block and `\note{...}` speaker notes.

Issue templates and a PR template live in `.github/`.

## Roadmap

- [x] Bachelor: 10 sections (slides + notes), 10 labs, 10 exercise+solution pairs, 3 handouts
- [x] Master: 8 sections (slides + notes), 8 labs, 8 exercise+solution pairs
- [x] One-command contained lab on the CybICS plant (`./lab up`)
- [x] IEC 62443 anchor frame in every section
- [x] IT-student-friendly glossary frame and inline IT analogues throughout Bachelor
- [x] Cross-references between Bachelor and Master sections
- [x] `\source{}` on every non-trivial-fact slide; per-section references frame
- [x] CI/CD: build + verify on every PR; PDF artefacts on tagged release
- [x] Speaker-notes PDFs gated by `make verify` (no silent overflow)
- [ ] Translations: DE (and EN if you write in another language)
- [ ] OPC UA secure-mode lab variant
- [ ] Add an EtherNet/IP lab using `pycomm3`
- [ ] Per-section flashcards (Anki deck export)

## License

Dual-licensed with a clean split between course content and code:

- **Course material** (slides, speaker notes, exercises, solutions, lab sheets, schedule, acronyms, cheat-sheets, and the LaTeX templates that produce them) is licensed under **CC BY-SA 4.0**. See [`LICENSE-CONTENT`](LICENSE-CONTENT).
- **Code and configuration** (lab Python helpers, Docker stack, shell scripts, Makefiles, landing-page HTML/CSS) is licensed under the **MIT License**. See [`LICENSE`](LICENSE).

**The Industrial Cyber School name, logo and mark are not covered by either licence**: when you reuse the material, credit "Industrial Cyber School", but do not use the logo or imply endorsement.
Bundled third-party files keep their own licences: Barlow and IBM Plex Mono (SIL Open Font License 1.1; `template/fonts/`, `bachelor/labs/_stack/landing/fonts/`).
Third-party material quoted inside the slides (logos, screenshots, CISA advisories, vendor documentation) remains the property of its respective owners and is used under fair use for educational purposes.

## How this course is made

> Produced with AI (Claude). Release approved by the maintainer, Matthias Niedermaier. The material is provided on a best-effort basis without any guarantee of correctness or completeness: verify critical information against the cited standards and official sources before you apply it in production environments. Every non-trivial fact carries a `\source{}` line. Found a mistake? Corrections for all Industrial Cyber School material are collected in one place: [industrialcyberschool.com/errata](https://industrialcyberschool.com/errata/).

## Support the project

The course is free and stays free. If it saved you preparation time, you can [buy me a coffee](https://buymeacoffee.com/mniedermaier) — or drop a ⭐ and tell us how you use it.

## Acknowledgements

This course stands on the shoulders of the people, tools, and reports that built the ICS-security field:

- **OpenPLC** (Thiago Alves et al.) — the soft PLC that makes the lab plant run on a laptop.
- **open62541** — the open-source OPC UA reference implementation.
- **Zeek** + **ICSNPP** (CISA / Idaho National Laboratory) — passive industrial-protocol analysers that turn a packet stream into structured logs.
- **Dragos** annual *Year in Review*, **Mandiant** *M-Trends*, and **ENISA** *Threat Landscape* — the case-study spine of Section 05.
- **CISA ICS advisories** — the running operational feed every defender should read weekly.
- **IEC 62443** (ISA / IEC TC 65) — the standard family that anchors the entire course.
- The **SANS ICS team** (Mike Assante, Rob Lee, Tim Conway) — the ICS Cyber Kill Chain and ICS515.
- Books we lean on: Knapp & Langill *Industrial Network Security*; Bodungen et al. *Hacking Exposed: ICS*; Bochman & Freeman *Countering Cyber Sabotage* (CCE); Zetter *Countdown to Zero Day*.

---

<div align="center">

**Made for the next generation of OT defenders.**

**[Latest release](https://github.com/industrialcyberschool/industrialSecurityLecture/releases/latest)** · **[Industrial Cyber School](https://industrialcyberschool.com/)** · **[OT Security Notes](https://industrialcyberschool.com/notes/)** · **[Errata](https://industrialcyberschool.com/errata/)** · **[Buy me a coffee](https://buymeacoffee.com/mniedermaier)**

</div>
