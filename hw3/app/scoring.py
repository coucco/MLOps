import json
import os
import time
import joblib
import pandas as pd
from kafka import KafkaConsumer, KafkaProducer
from app.common import MODELS

bootstrap = os.getenv("KAFKA_BOOTSTRAP", "localhost:9092")
topic = os.getenv("KAFKA_TOPIC", "transactions")
consumer = KafkaConsumer(topic, bootstrap_servers=bootstrap, value_deserializer=lambda x: json.loads(x.decode()), auto_offset_reset="latest")
producer = KafkaProducer(bootstrap_servers=bootstrap, value_serializer=lambda x: json.dumps(x).encode())

model = None
mtime = 0
for message in consumer:
    path = MODELS / "model.joblib"
    if path.exists() and path.stat().st_mtime != mtime:
        model = joblib.load(path)
        mtime = path.stat().st_mtime
    if model is None:
        continue
    row = message.value
    features = [c for c in model.feature_names_in_] if hasattr(model, "feature_names_in_") else None
    frame = pd.DataFrame([row])
    score = float(model.predict_proba(frame[features])[:, 1][0]) if features else float(model.predict_proba(frame)[:, 1][0])
    version = (MODELS / "version.txt").read_text().strip()
    producer.send(topic + "_scored", {"score": score, "fraud_flag": int(score >= 0.5), "model_version": version, "transaction": row})
    producer.flush()
