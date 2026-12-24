#!/usr/bin/env bash
# Is the course lab healthy and contained? Run by ./lab up and ./lab check. Adapted from the public course lab of
# Industrial Cyber School (github.com/industrialcyberschool/labs). It fails closed:
# anything it cannot verify counts as a failure.
# Contained means:
#   - the lab network is internal and the computer has no address on it (no route out, no way to this computer);
#   - every container is only on the lab network (the web proxy also on its own network), not on the host network,
#     not privileged, without the Docker socket, host PID or IPC, devices or SYS_ADMIN; no IPv6;
#   - only the web proxy publishes ports, and only on 127.0.0.1; nothing in the lab can reach the proxy;
#   - from inside the lab, the internet, public DNS, this computer and the proxy network are unreachable;
#   - and the plant runs.
set -u
PROJ="${ICS_PROJECT:-ics-course}"; PRE="${ICS_PREFIX:-172.18.0}"; UIPRE="${ICS_UI_PREFIX:-172.19.250}"   # tests move the lab to other addresses
LABNET="${PROJ}_virt-cybics"; UINET="${PROJ}_ui-net"
fail=0
ok()  { printf '  ok    %s\n' "$1"; }
bad() { printf '  FAIL  %s\n' "$1"; fail=1; }
ctr() { docker ps -q --filter label=com.docker.compose.project="$PROJ" --filter label=com.docker.compose.service="$1" | head -n1; }
sorted() { tr ' ' '\n' | grep -v '^$' | sort | tr '\n' ' '; }

ids=$(docker ps -q --filter label=com.docker.compose.project="$PROJ")
[ -n "$ids" ] || { echo "The lab is not running. Start it with ./lab up"; exit 2; }

echo "Checking the lab"
# networks
[ "$(docker network inspect -f '{{.Internal}}' "$LABNET" 2>/dev/null)" = true ] && ok "the lab network has no route out" || bad "the lab network is NOT internal"
[ "$(docker network inspect -f '{{index .Options "com.docker.network.bridge.inhibit_ipv4"}}' "$LABNET" 2>/dev/null)" = true ] \
  && ok "this computer has no address on the lab network" || bad "this computer has an address on the lab network"
[ "$(docker network inspect -f '{{index .Options "com.docker.network.bridge.enable_ip_masquerade"}}' "$UINET" 2>/dev/null)" = false ] \
  && ok "the web proxy's network has no NAT" || bad "the web proxy's network has NAT, or is missing"
for n in "$LABNET" "$UINET"; do
  [ "$(docker network inspect -f '{{.EnableIPv6}}' "$n" 2>/dev/null)" = false ] || bad "$n has IPv6 on, or is missing"
done

# containers
n=0; before=$fail; fail=0
for id in $ids; do
  name=$(docker inspect -f '{{.Name}}' "$id" | sed 's#^/##')
  svc=$(docker inspect -f '{{index .Config.Labels "com.docker.compose.service"}}' "$id")
  mode=$(docker inspect -f '{{.HostConfig.NetworkMode}}' "$id")
  nets=$(docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{$k}} {{end}}' "$id")
  case "$mode" in
    host) bad "$name uses the host network" ;;
    container:*) ;;   # shares another lab container's network stack (attack-machine → attack-shell, zeek → openplc)
    *) want="$LABNET"; [ "$svc" = ui ] && want="$LABNET $UINET"
       [ "$(echo "$nets" | sorted)" = "$(echo "$want" | sorted)" ] || bad "$name is on other networks: $nets" ;;
  esac
  [ "$(docker inspect -f '{{.HostConfig.Privileged}}' "$id")" = false ] || bad "$name is privileged"
  [ "$(docker inspect -f '{{.HostConfig.PidMode}}{{.HostConfig.IpcMode}}' "$id" | grep -c host)" = 0 ] || bad "$name shares the host's PID or IPC namespace"
  [ "$(docker inspect -f '{{len .HostConfig.Devices}}' "$id")" = 0 ] || bad "$name has host devices"
  case "$(docker inspect -f '{{.HostConfig.CapAdd}}' "$id")" in *SYS_ADMIN*|*ALL*) bad "$name has SYS_ADMIN or all capabilities" ;; esac
  docker inspect -f '{{range .Mounts}}{{.Source}} {{end}}' "$id" | grep -q docker.sock && bad "$name mounts the Docker socket"
  pub=$(docker inspect -f '{{range $p, $b := .NetworkSettings.Ports}}{{range $b}}[{{.HostIp}}] {{end}}{{end}}' "$id")
  if [ "$svc" = ui ]; then
    [ -n "$pub" ] || bad "the web proxy publishes no ports"
    for ip in $pub; do [ "$ip" = "[127.0.0.1]" ] || bad "the web proxy publishes on ${ip}, not only on 127.0.0.1"; done
  else
    [ -z "$pub" ] || bad "$name publishes ports"
  fi
  n=$((n + 1))
done
[ $fail = 0 ] && ok "$n containers: lab network only, nothing privileged, no Docker socket; web pages on 127.0.0.1 only"
[ $before = 1 ] && fail=1

# probes from inside the lab: each starts with a positive control using the same tool, so a broken probe cannot pass
sh_id=$(ctr attack-shell); ui_id=$(ctr ui)
[ -n "$sh_id" ] || bad "the attacker container is not running"
[ -n "$ui_id" ] || bad "the web proxy is not running"
if [ -n "$sh_id" ]; then
  if docker exec "$sh_id" bash -c "timeout 3 bash -c 'echo > /dev/tcp/$PRE.3/502'" 2>/dev/null; then
    reach=$(docker exec "$sh_id" bash -c '
      for t in 1.1.1.1/443 8.8.8.8/53 '"$PRE"'.1/22 '"$PRE"'.1/80 '"$PRE"'.1/443 '"$UIPRE"'.1/22 '"$UIPRE"'.1/80 '"$UIPRE"'.2/10002 '"$PRE"'.250/10002; do
        timeout 2 bash -c "echo > /dev/tcp/${t%/*}/${t#*/}" 2>/dev/null && printf "%s " "$t"
      done
      timeout 3 getent hosts example.com >/dev/null 2>&1 && printf "public-DNS "
      if h=$(timeout 3 getent hosts host.docker.internal 2>/dev/null); then
        for p in 22 80 443; do timeout 2 bash -c "echo > /dev/tcp/${h%% *}/$p" 2>/dev/null && printf "host.docker.internal/%s " "$p"; done
      fi; true' 2>/dev/null)
    [ -z "$reach" ] && ok "from the lab: no internet, no public DNS, not this computer, not the web proxy" || bad "the lab reaches: $reach"
  else
    bad "the probe in the attacker container does not work (it cannot even reach the PLC)"
  fi
fi
if [ -n "$ui_id" ]; then
  if docker exec "$ui_id" sh -c "wget -q -T3 -O /dev/null http://$PRE.4:1881/" 2>/dev/null; then
    out=$(docker exec "$ui_id" sh -c 'wget -q -T3 -O /dev/null http://1.1.1.1 >/dev/null 2>&1 && echo HTTP; nslookup -timeout=2 example.com >/dev/null 2>&1 && echo DNS; true' 2>/dev/null)
    [ -z "$out" ] && ok "the web proxy cannot reach the internet" || bad "the web proxy reaches the internet: $out"
  else
    bad "the probe in the web proxy does not work (it cannot even reach the HMI)"
  fi
fi

# the plant runs: the storage tank holds gas or a pressure moves (all zero and still = the simulation is stopped)
vals=""
[ -n "$sh_id" ] && vals=$(docker exec "$sh_id" python3 -c '
import time
from pymodbus.client import ModbusTcpClient
c = ModbusTcpClient("'"$PRE"'.3", port=502); c.connect(); v = []
for _ in range(3):
    r = c.read_holding_registers(1124, count=3); v.append((r.registers[0], r.registers[2])); time.sleep(1.5)
print(" ".join(f"{h}" for g, h in v) if any(g or h for g, h in v) or len(set(v)) > 1 else "")' 2>/dev/null)
[ -n "$vals" ] && ok "the plant runs (high-pressure tank over 3 s: $vals bar)" || bad "the PLC does not answer inside the lab, or the plant is not running"

# the course services: the gateway publishes on the broker, Zeek writes its logs
if [ -n "$sh_id" ]; then
  m=$(docker exec "$sh_id" timeout 8 mosquitto_sub -h "$PRE.30" -t cybics/hpt/pressure -C 1 2>/dev/null)
  [ -n "$m" ] && ok "the edge gateway publishes over MQTT (cybics/hpt/pressure = $m)" || bad "no plant values on the MQTT broker ($PRE.30)"
  z=0; for _ in 1 2 3 4 5 6 7 8 9 10; do docker exec "$sh_id" test -s /labs/zeek-logs/conn.log 2>/dev/null && { z=1; break; }; sleep 3; done
  [ $z = 1 ] && ok "the Zeek sensor writes its logs (/labs/zeek-logs)" || bad "the Zeek sensor writes no conn.log"
fi

if [ $fail = 0 ]; then echo "The lab is healthy and contained."; else echo "The lab is NOT contained or not healthy. Run ./lab down, then ./lab up, and see README.md."; fi
exit $fail
