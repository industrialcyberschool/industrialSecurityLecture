#!/usr/bin/env python3
"""IIoT edge gateway of the course lab (172.18.0.31).

Reads the plant's values from the PLC over Modbus/TCP once a second and publishes them on the lab's MQTT broker,
the way a cloud or dashboard connector does at many sites. Like many such gateways it uses no TLS and no login
on either side: anyone on the network can read the topics, and anyone can publish fake values next to the real ones.

Topics (plain-text payloads, retained):
  cybics/gst/pressure        gas storage tank, 0-255 bar      (HR 1124)
  cybics/hpt/pressure        high-pressure tank, 0-255 bar    (HR 1126)
  cybics/plc/stop            0 = run, 1 = stopped             (HR 1128)
  cybics/plc/manual          0 = automatic, 1 = manual        (HR 1130)
  cybics/system/operational  0/1                              (HR 1132)
  cybics/blowout/open        0/1                              (HR 1134)
  cybics/compressor/on       0/1                              (coil 1)
  cybics/valve/open          0/1                              (coil 2)
  cybics/gateway/status      online / offline (last will)
"""
import time

import paho.mqtt.client as mqtt
from pymodbus.client import ModbusTcpClient

PLC, BROKER = "172.18.0.3", "172.18.0.30"
HR = {"gst/pressure": 0, "hpt/pressure": 2, "plc/stop": 4, "plc/manual": 6, "system/operational": 8, "blowout/open": 10}
COILS = {"compressor/on": 1, "valve/open": 2}


def main():
    m = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2, client_id="edge-gateway")
    m.will_set("cybics/gateway/status", "offline", retain=True)
    while True:
        try:
            m.connect(BROKER, 1883, 30)
            break
        except OSError:
            time.sleep(2)
    m.loop_start()
    m.publish("cybics/gateway/status", "online", retain=True)
    plc = ModbusTcpClient(PLC, port=502, timeout=2)
    while True:
        try:
            if not plc.connected:
                plc.connect()
            r = plc.read_holding_registers(1124, count=11)
            c = plc.read_coils(0, count=4)
            if not r.isError() and not c.isError():
                for topic, i in HR.items():
                    v = r.registers[i]
                    m.publish(f"cybics/{topic}", str(v if "pressure" in topic else int(v != 0)), retain=True)
                for topic, i in COILS.items():
                    m.publish(f"cybics/{topic}", str(int(c.bits[i])), retain=True)
        except Exception:   # the PLC restarts in some labs; keep trying
            plc.close()
        time.sleep(1)


if __name__ == "__main__":
    main()
