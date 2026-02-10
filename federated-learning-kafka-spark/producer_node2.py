from kafka import KafkaProducer
import json
import time
import random

producer = KafkaProducer(
    bootstrap_servers='localhost:9092',
    value_serializer=lambda v: json.dumps(v).encode('utf-8')
)

while True:
    data = {
        "temperature": random.uniform(25, 70),
        "vibration": random.uniform(1, 8)
    }

    producer.send("sensor-data-node-2", data)
    print("Node2 sent:", data)
    time.sleep(1)
