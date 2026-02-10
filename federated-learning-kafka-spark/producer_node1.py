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
        "temperature": random.uniform(20, 80),
        "vibration": random.uniform(0, 10)
    }

    producer.send("sensor-data-node-1", data)
    print("Node1 sent:", data)
    time.sleep(1)
