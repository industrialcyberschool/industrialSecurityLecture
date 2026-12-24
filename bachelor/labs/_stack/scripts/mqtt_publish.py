#!/usr/bin/env python3
"""Lab side-quest: anonymous publish to the lab MQTT broker."""
import time
import paho.mqtt.client as mqtt

BROKER = "172.28.0.12"

# paho-mqtt 2.x wants the callback API version spelled out; 1.x has no
# such argument. Support both so the student image can float.
if hasattr(mqtt, "CallbackAPIVersion"):
    c = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
else:
    c = mqtt.Client()
c.connect(BROKER, 1883, 60)
for i in range(5):
    c.publish("sensors/vibration", f'{{"v": {i*0.5}, "ts": {int(time.time())}}}')
    time.sleep(0.2)
c.disconnect()
print("published 5 messages to topic sensors/vibration")
