# The course's attacker terminal: the CybICS attack shell (v1.2.8, pinned by digest; MIT, see ../NOTICE) plus the
# tools the course labs use that it does not ship: tshark, the Mosquitto clients and paho-mqtt.
# CybICS already brings nmap, tcpdump, hydra, scapy, pymodbus 3.11, asyncua and python-snap7.
FROM mniedermaier1337/cybics-attack-shell@sha256:6cb23643a394c39b2dbd45b4419f2595a16426c3eba34467f13489f9837d0a1f

RUN apk add --no-cache tshark mosquitto-clients jq \
 && pip install --no-cache-dir "paho-mqtt==2.1.0"

# the lab sheets work in /labs: scripts (read only), captures (shared with this computer), zeek-logs (read only)
RUN mkdir -p /labs/captures /labs/scripts /labs/zeek-logs \
 && printf '\ncd /labs 2>/dev/null || true\n' >> /root/.bashrc
COPY motd /etc/motd
