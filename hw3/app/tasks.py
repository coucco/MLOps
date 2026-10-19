from pathlib import Path
import json
import os
import shutil
import tempfile
import joblib
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.impute import SimpleImputer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import roc_auc_score
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from app.common import BASE, DATA, MODELS, REPORTS, STATE, FEATURES, CATEGORICAL, load_data

def prepare_training_data():
    """Reads the labelled CSV and writes a time-ordered three-month training window; retries overwrite the same file."""
    df = load_data().dropna(subset=["transaction_time", "target"]).copy()
    df["month"] = df["transaction_time"].dt.to_period("M")
    months = sorted(df["month"].unique())
    if len(months) < 2:
        raise ValueError("At least two different months are required")
    selected = months[-3:]
    df = df[df["month"].isin(selected)].sort_values("transaction_time")
    test_month = selected[-1]
    train = df[df["month"] < test_month]
    test = df[df["month"] == test_month]
    if train.empty or test.empty:
        raise ValueError("Time split produced an empty train or test set")
    out = BASE / "state" / "training.csv"
    out.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(out, index=False)
    (BASE / "state" / "split.json").write_text(json.dumps({"test_month": str(test_month)}))
    return str(out)

def train_and_evaluate():
    """Reads the prepared time split and writes a candidate model and metrics; retry replaces only the candidate."""
    df = pd.read_csv(BASE / "state" / "training.csv", parse_dates=["transaction_time"])
    test_month = json.loads((BASE / "state" / "split.json").read_text())["test_month"]
    train = df[df.transaction_time.dt.to_period("M").astype(str) < test_month]
    test = df[df.transaction_time.dt.to_period("M").astype(str) == test_month]
    features = [c for c in FEATURES + CATEGORICAL if c in df.columns]
    numeric = [c for c in FEATURES if c in features]
    categorical = [c for c in CATEGORICAL if c in features]
    transformers = []
    if numeric:
        transformers.append(("num", Pipeline([("imputer", SimpleImputer(strategy="median")), ("scale", StandardScaler())]), numeric))
    if categorical:
        transformers.append(("cat", Pipeline([("imputer", SimpleImputer(strategy="most_frequent")), ("encode", OneHotEncoder(handle_unknown="ignore"))]), categorical))
    model = Pipeline([("prep", ColumnTransformer(transformers)), ("model", LogisticRegression(max_iter=300, class_weight="balanced"))])
    model.fit(train[features], train["target"].astype(int))
    score = float(roc_auc_score(test["target"].astype(int), model.predict_proba(test[features])[:, 1]))
    MODELS.mkdir(parents=True, exist_ok=True)
    joblib.dump(model, MODELS / "candidate.joblib")
    (MODELS / "candidate.json").write_text(json.dumps({"roc_auc": score, "test_month": test_month}))
    return score

def publish_model():
    """Reads the candidate and current production metrics, atomically publishes only a non-worse model; retries are idempotent."""
    candidate = MODELS / "candidate.joblib"
    metrics = json.loads((MODELS / "candidate.json").read_text())
    current_metrics = MODELS / "production.json"
    if current_metrics.exists():
        old = json.loads(current_metrics.read_text())["roc_auc"]
        if metrics["roc_auc"] < old:
            return "Candidate rejected"
    fd, tmp = tempfile.mkstemp(dir=MODELS, suffix=".joblib")
    os.close(fd)
    shutil.copyfile(candidate, tmp)
    os.replace(tmp, MODELS / "model.joblib")
    current_metrics.write_text(json.dumps(metrics))
    version = metrics["test_month"] + "-" + str(metrics["roc_auc"])
    (MODELS / "version.txt").write_text(version)
    return version

def append_month():
    """Adds one deterministic shifted-month batch and trims history; a state marker prevents duplicate month shifts on retries."""
    df = load_data().dropna(subset=["transaction_time"]).copy()
    marker = STATE / "last_month.txt"
    STATE.mkdir(parents=True, exist_ok=True)
    current = marker.read_text().strip() if marker.exists() else ""
    source_months = sorted(df.transaction_time.dt.to_period("M").unique())
    latest = str(source_months[-1])
    next_month = str(pd.Period(latest, freq="M") + 1)
    if current == next_month:
        return f"{next_month} already added"
    batch = df.sample(n=min(100000, len(df)), random_state=42).copy()
    batch["transaction_time"] = batch["transaction_time"] + pd.DateOffset(months=1)
    batch["transaction_time"] = batch["transaction_time"].dt.to_period("M").dt.to_timestamp() + (batch["transaction_time"] - batch["transaction_time"].dt.to_period("M").dt.to_timestamp())
    batch["transaction_time"] = pd.to_datetime(next_month + "-01") + (batch["transaction_time"] - batch["transaction_time"].dt.to_period("M").dt.to_timestamp())
    out = BASE / "data" / "mart.csv"
    if out.exists():
        old = pd.read_csv(out, parse_dates=["transaction_time"])
        data = pd.concat([old, batch], ignore_index=True)
    else:
        data = batch
    cutoff = pd.Timestamp(next_month + "-01") - pd.DateOffset(years=3)
    data = data[data.transaction_time >= cutoff]
    tmp = out.with_suffix(".tmp")
    data.to_csv(tmp, index=False)
    tmp.replace(out)
    marker.write_text(next_month)
    return next_month

def run_data_quality():
    """Reads the training CSV and writes an HTML DQ report; the same report path is overwritten on retry."""
    df = load_data()
    checks = {
        "transaction_time_not_null": int(df.transaction_time.notna().sum()) == len(df),
        "amount_not_null": int(df.amount.notna().sum()) == len(df),
        "amount_non_negative": bool((pd.to_numeric(df.amount, errors="coerce") >= 0).all()),
        "state_not_null": bool(df.us_state.notna().all()),
        "category_not_null": bool(df.cat_id.notna().all()),
        "target_binary": set(df.target.dropna().unique()).issubset({0, 1}),
    }
    REPORTS.mkdir(parents=True, exist_ok=True)
    rows = "".join(f"<tr><td>{name}</td><td>{'PASS' if ok else 'FAIL'}</td></tr>" for name, ok in checks.items())
    (REPORTS / "data_quality.html").write_text(f"<html><body><h1>Data Quality</h1><p>{sum(checks.values())}/{len(checks)} passed</p><table>{rows}</table></body></html>")
    if not all(checks.values()):
        raise ValueError("Data Quality checks failed")
