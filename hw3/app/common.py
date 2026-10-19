from pathlib import Path
import os
import pandas as pd

BASE = Path("/opt/project")
DATA = BASE / "data" / "train.csv"
MODELS = Path(os.getenv("MODEL_DIR", BASE / "models"))
REPORTS = BASE / "reports"
STATE = BASE / "state"
FEATURES = ["amount", "population_city", "jobs", "lat", "lon", "merchant_lat", "merchant_lon"]
CATEGORICAL = ["merch", "cat_id", "gender", "us_state"]

def load_data():
    df = pd.read_csv(DATA)
    required = ["transaction_time", "amount", "cat_id", "us_state", "target"]
    missing = set(required) - set(df.columns)
    if missing:
        raise ValueError(f"Missing columns: {sorted(missing)}")
    df["transaction_time"] = pd.to_datetime(df["transaction_time"], errors="coerce")
    return df
