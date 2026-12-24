#!/usr/bin/env bash
#
# Pre-flight test of the course lab (Bachelor and Master). Run it before Day 1, and after every change to
# bachelor/labs/_stack/, while there is still time to fix what it finds.
#
# It starts the lab with ./lab up (which runs the containment check), then tests each service the labs use from
# inside the attacker terminal, and stops the lab again.
#
# Usage:
#   bachelor/labs/preflight.sh            # start, test, stop
#   bachelor/labs/preflight.sh --keep     # leave the lab running afterwards
#   bachelor/labs/preflight.sh --master   # also start and test the Master analysis box
#   bachelor/labs/preflight.sh --pull     # pull the pinned images first
#
# Exits 0 when every check passes.

set -u
set -o pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
STACK_DIR="${SCRIPT_DIR}/_stack"
cd "${STACK_DIR}" || { echo "FATAL: cannot cd to ${STACK_DIR}"; exit 2; }
PROJ="${ICS_PROJECT:-ics-course}"
PRE="${ICS_PREFIX:-172.18.0}"          # the lab's addresses (tests move them)

KEEP=0; PULL=0; MASTER=0
for arg in "$@"; do
  case "$arg" in
    --keep) KEEP=1 ;;
    --pull) PULL=1 ;;
    --master) MASTER=1 ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Unknown flag: $arg"; exit 2 ;;
  esac
done

if [[ -t 1 ]]; then GREEN=$'\033[0;32m'; RED=$'\033[0;31m'; BOLD=$'\033[1m'; OFF=$'\033[0m'; else GREEN=""; RED=""; BOLD=""; OFF=""; fi
PASS=(); FAIL=()
OUT="$(mktemp)"; trap 'rm -f "$OUT"' EXIT
check() {
  local name="$1"; shift
  printf "  %-62s " "${name}"
  if "$@" >"$OUT" 2>&1; then echo "${GREEN}PASS${OFF}"; PASS+=("$name")
  else echo "${RED}FAIL${OFF}"; FAIL+=("$name"); sed 's/^/      | /' "$OUT" | head -10; fi
}
dc() { docker compose -p "$PROJ" --profile master --profile full "$@"; }
sh_in() { dc exec -T attack-shell sh -c "$1"; }            # run in the attacker terminal
in_svc() { dc exec -T "$1" sh -c "$2"; }                   # run in another lab container
web() { curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$1$2" | grep -qE "^(200|302)$"; }

echo "${BOLD}[1/4] Prerequisites${OFF}"
check "docker installed"                       command -v docker
check "docker compose v2"                      docker compose version
check "Docker Engine 28 or newer"              bash -c 'v=$(docker version -f "{{.Server.Version}}"); [ "${v%%.*}" -ge 28 ]'
check "at least 8 GB free for Docker (heuristic)" \
  bash -c 'd=$(docker info -f "{{.DockerRootDir}}" 2>/dev/null || echo /var/lib/docker); df -B1G "$d" 2>/dev/null | awk "NR==2 { exit (\$4 < 8) }"'
(( ${#FAIL[@]} == 0 )) || { echo; echo "${RED}Prerequisites missing -- fix these first.${OFF}"; exit 1; }

echo; echo "${BOLD}[2/4] Start the lab (./lab up runs the containment check)${OFF}"
if (( PULL )); then echo "  pulling the pinned images ..."; dc pull --quiet --ignore-buildable >/dev/null 2>&1 || true; fi
prof=(); (( MASTER )) && prof=(master)
check "./lab up ${prof[*]:-}"                  ./lab up ${prof[@]+"${prof[@]}"}

echo; echo "${BOLD}[3/4] Services${OFF}"
for p in "${LAB_PORT_COURSE:-8000}/" "${LAB_PORT_TERMINAL:-7681}/" "${LAB_PORT_HMI:-1881}/" "${LAB_PORT_PLANT:-8090}/" \
         "${LAB_PORT_OPENPLC:-8080}/login" "${LAB_PORT_LANDING:-8082}/" "${LAB_PORT_IDS:-8443}/"; do
  check "web page http://127.0.0.1:${p}"     web "${p%%/*}" "/${p#*/}"
done
check "course page serves a lab sheet PDF (after make labs)" \
  bash -c "[ ! -f ../02-ics-fundamentals/02-ics-fundamentals-lab.pdf ] || curl -sf -o /dev/null http://127.0.0.1:${LAB_PORT_COURSE:-8000}/labs/02-ics-fundamentals/02-ics-fundamentals-lab.pdf"
check "tools in the attacker terminal (nmap tcpdump tshark mosquitto_sub)" \
  sh_in 'for t in nmap tcpdump tshark mosquitto_sub hydra jq; do command -v $t >/dev/null || { echo "missing $t"; exit 1; }; done; python3 -c "import pymodbus, scapy, asyncua, snap7, paho.mqtt"'
check "Modbus read of the plant (modbus_read.py)" \
  sh_in "python3 /labs/scripts/modbus_read.py --host $PRE.3 | grep -q 'GST .* HPT'"
check "Modbus write is accepted and undone (modbus_inject.py stop/run)" \
  sh_in "python3 /labs/scripts/modbus_inject.py stop --host $PRE.3 | grep -q 'read back 1' && python3 /labs/scripts/modbus_inject.py run --host $PRE.3 | grep -q 'read back 0'"
check "Zeek raised ModbusWatch::Unsolicited_Write for that write" \
  sh_in "for i in 1 2 3 4 5 6 7 8 9 10; do grep -q '\"id.orig_h\":\"$PRE.100\".*Unsolicited_Write' /labs/zeek-logs/notice.log 2>/dev/null && exit 0; sleep 2; done; exit 1"
check "OPC UA server lists its endpoints (opcua_browse.py)" \
  sh_in "python3 /labs/scripts/opcua_browse.py --url opc.tcp://$PRE.5:4840 | grep -q 'Basic256Sha256'"
check "S7comm answers on the PLC (port 102) and s7com (1102)" \
  sh_in "timeout 3 nc -z $PRE.3 102 && timeout 3 nc -z $PRE.6 1102"
check "MQTT: the edge gateway publishes the plant" \
  sh_in "timeout 8 mosquitto_sub -h $PRE.30 -t cybics/gst/pressure -C 1 | grep -qE '^[0-9]+$'"
check "span capture point sees the PLC's traffic" \
  in_svc span "timeout 8 tcpdump -i eth0 -c 5 -nn port 502 >/dev/null 2>&1"
if (( MASTER )); then
  check "Master analysis box: binwalk tshark scapy stix2 boofuzz" \
    in_svc master-extras "command -v binwalk >/dev/null && command -v tshark >/dev/null && python3 -c 'import scapy, stix2, boofuzz, pymodbus'"
  check "Master analysis box reaches the PLC" \
    in_svc master-extras "timeout 3 bash -c 'echo > /dev/tcp/$PRE.3/502'"
fi

echo; echo "${BOLD}[4/4] Stop${OFF}"
if (( KEEP )); then echo "  --keep: the lab keeps running. Stop it with: ${STACK_DIR}/lab down"
else ./lab down >/dev/null 2>&1 && echo "  the lab is stopped."; fi

echo; echo "${BOLD}Summary${OFF}: ${GREEN}PASS ${#PASS[@]}${OFF}, ${RED}FAIL ${#FAIL[@]}${OFF}"
if (( ${#FAIL[@]} > 0 )); then
  for f in "${FAIL[@]}"; do echo "  - $f"; done
  echo "Fix these before Day 1, then run this script again."; exit 1
fi
echo "${GREEN}All checks passed.${OFF} The lab is ready."
