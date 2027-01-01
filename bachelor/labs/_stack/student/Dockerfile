# The course's attacker terminal: the CybICS attack shell (v1.2.8, pinned by digest; MIT, see ../NOTICE) plus the
# tools the course labs use that it does not ship: tshark, the Mosquitto clients and paho-mqtt.
# CybICS already brings nmap, tcpdump, hydra, scapy, pymodbus 3.11, asyncua and python-snap7.
FROM mniedermaier1337/cybics-attack-shell@sha256:a3a367c21285d058a1c1a560ed7b3350180bf93261842f73160389e97782e8d3

RUN apk add --no-cache tshark mosquitto-clients jq \
 && pip install --no-cache-dir "paho-mqtt==2.1.0"

# the lab sheets work in /labs: scripts (read only), captures (shared with this computer), zeek-logs (read only)
RUN mkdir -p /labs/captures /labs/scripts /labs/zeek-logs \
 && printf '\ncd /labs 2>/dev/null || true\n' >> /root/.bashrc
COPY motd /etc/motd
