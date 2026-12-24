# Security Policy

## Scope

This repository ships **teaching material** — slides, exercises, lab sheets, a deliberately-vulnerable Docker lab built on the CybICS training plant — and a small amount of helper code (Python lab scripts, shell scripts, Makefiles, the Dockerfiles of the attacker terminal and the Master analysis box).

The lab is **intentionally insecure** so that students can attack it: OpenPLC with default credentials, weak HMI and OPC UA logins, Modbus and S7 without authentication, an MQTT broker with no auth. Do **not** report these as vulnerabilities — they are pedagogical features. Vulnerabilities in CybICS itself go to [CybICS](https://github.com/CybICS-lab/CybICS).

## What we treat as a security issue

- Credential or secret leak in the repository history.
- A flaw in the helper Python scripts or shell scripts that allows code execution outside the lab containers.
- A flaw in the build system that allows arbitrary execution during `make`.
- A flaw in the lab's containment (`bachelor/labs/_stack/checks/containment.sh` passes, but the lab can reach the internet, your network or the host, or a page is reachable from other machines).
- A supply-chain risk in the pinned dependencies (the CybICS images pinned by digest in `bachelor/labs/_stack/compose.yml`, `eclipse-mosquitto`, `nginx`, `zeek`, the Python packages of the attacker terminal and the Master box).

## Reporting

Please **do not** open a public GitHub issue for these. Instead, email the maintainer directly (commit history has the address) or use the **"Report a vulnerability"** button in the repository's *Security* tab to open a private advisory.

Expect an acknowledgement within 7 days and a fix or mitigation within 30 days for high-severity findings.

## Out of scope

- The default credentials in OpenPLC (`openplc` / `openplc`).
- The lack of TLS on the MQTT broker, and the OPC UA endpoint without security.
- The deliberately-vulnerable Modbus exposure on the lab network.
- Anything inside `bachelor/labs/_stack/` that exists for students to exploit.
