#!/usr/bin/env python3
"""Publish to the lab's MQTT broker without any login (as anyone on the network can).

    python3 /labs/scripts/mqtt_publish.py cybics/hpt/pressure 42        # one fake reading next to the gateway's
    python3 /labs/scripts/mqtt_publish.py cybics/hpt/pressure 42 -n 10  # ten, one every 0.5 s

The edge gateway (172.18.0.31) publishes the real values once a second, so a subscriber sees both.
"""
import argparse
import time

import paho.mqtt.client as mqtt

ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
ap.add_argument("topic")
ap.add_argument("payload")
ap.add_argument("-n", type=int, default=1)
ap.add_argument("--broker", default="172.18.0.30")
a = ap.parse_args()

c = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
c.connect(a.broker, 1883, 30)
c.loop_start()
for _ in range(a.n):
    c.publish(a.topic, a.payload).wait_for_publish()
    time.sleep(0.5)
c.loop_stop()
c.disconnect()
print(f"published {a.n} message(s) to {a.topic}: {a.payload}")
