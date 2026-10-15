"""Train the experimental Behavior SVM V4D candidate.

V4D keeps V4C features and split strategy, changing only the relative class weight:
CART_NO_PURCHASE=1.25, PURCHASE=1.40. Configuration was selected on validation.
The script evaluates validation only and generates Java/Python parity checkpoints.
"""
from __future__ import annotations

import argparse
import gzip
import json
from pathlib import Path
from typing import Any

import numpy as np
import pandas as pd
from sklearn.metrics import (
    accuracy_score, classification_report, confusion_matrix, f1_score,
    precision_score, recall_score,
)
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_DATA_DIR = Path(__file__).resolve().parent / "behavior_v4b_data"
DEFAULT_MODEL = ROOT / "src/main/resources/models/behavior_svm_prefix_v4d.json.gz"
DEFAULT_METRICS = Path(__file__).resolve().parent / "behavior_svm_prefix_v4d_metrics.json"
DEFAULT_PARITY = ROOT / "src/test/resources/behavior_svm_v4d_parity_cases.json"

BASE_FEATURES = [
    "duration_sec", "event_count", "view_count", "addtocart_count", "unique_items",
    "unique_view_items", "unique_cart_items", "time_to_first_cart_sec",
    "views_after_first_cart", "time_since_first_cart_sec", "last_event_is_cart",
    "mean_gap_sec", "max_gap_sec", "weekend", "is_returning", "cart_event_ratio",
    "cart_repeat_count",
]
DERIVED_FEATURES = [
    "log1p_duration_sec", "log1p_mean_gap_sec", "log1p_max_gap_sec",
    "log1p_time_to_first_cart_sec", "log1p_time_since_first_cart_sec",
    "view_repeat_count", "item_repeat_count", "unique_item_ratio", "views_per_sec",
    "cart_position_ratio",
]
FEATURES = BASE_FEATURES + DERIVED_FEATURES
CLASSES = ["BROWSING", "CART_NO_PURCHASE", "PURCHASE"]
RANDOM_SEED = 2401
ROWS_PER_CLASS = 3000
C = 0.5
GAMMA = 1.0 / len(FEATURES)
CLASS_WEIGHT = {"CART_NO_PURCHASE": 1.25, "PURCHASE": 1.40}


def enrich(frame: pd.DataFrame) -> pd.DataFrame:
    data = frame.copy()
    for name in [
        "duration_sec", "mean_gap_sec", "max_gap_sec",
        "time_to_first_cart_sec", "time_since_first_cart_sec",
    ]:
        data[f"log1p_{name}"] = np.log1p(data[name].clip(lower=0))
    data["view_repeat_count"] = (data.view_count - data.unique_view_items).clip(lower=0)
    data["item_repeat_count"] = (data.event_count - data.unique_items).clip(lower=0)
    data["unique_item_ratio"] = (
        data.unique_items / data.event_count.replace(0, np.nan)
    ).fillna(0)
    data["views_per_sec"] = data.view_count / (data.duration_sec + 1)
    data["cart_position_ratio"] = np.where(
        data.addtocart_count > 0,
        1 - np.clip(
            (data.views_after_first_cart / data.event_count.replace(0, np.nan)).fillna(0), 0, 1
        ),
        0,
    )
    return data


def evaluate(y_true: pd.Series, y_pred: np.ndarray) -> dict[str, Any]:
    return {
        "accuracy": float(accuracy_score(y_true, y_pred)),
        "macro_f1": float(f1_score(y_true, y_pred, labels=CLASSES, average="macro", zero_division=0)),
        "macro_precision": float(precision_score(y_true, y_pred, labels=CLASSES, average="macro", zero_division=0)),
        "macro_recall": float(recall_score(y_true, y_pred, labels=CLASSES, average="macro", zero_division=0)),
        "confusion_matrix": confusion_matrix(y_true, y_pred, labels=CLASSES).tolist(),
        "classification_report": classification_report(y_true, y_pred, labels=CLASSES, output_dict=True, zero_division=0),
        "cart_no_purchase_precision": float(precision_score(y_true, y_pred, labels=["CART_NO_PURCHASE"], average="macro", zero_division=0)),
        "cart_no_purchase_recall": float(recall_score(y_true, y_pred, labels=["CART_NO_PURCHASE"], average="macro", zero_division=0)),
        "cart_no_purchase_f1": float(f1_score(y_true, y_pred, labels=["CART_NO_PURCHASE"], average="macro", zero_division=0)),
        "purchase_precision": float(precision_score(y_true, y_pred, labels=["PURCHASE"], average="macro", zero_division=0)),
        "purchase_recall": float(recall_score(y_true, y_pred, labels=["PURCHASE"], average="macro", zero_division=0)),
        "purchase_f1": float(f1_score(y_true, y_pred, labels=["PURCHASE"], average="macro", zero_division=0)),
    }


def make_parity_cases(validation: pd.DataFrame, predicted: np.ndarray, path: Path, count: int = 50) -> None:
    rng = np.random.default_rng(RANDOM_SEED)
    chosen = np.sort(rng.choice(len(validation), size=min(count, len(validation)), replace=False))
    cases = []
    for index in chosen:
        cases.append({
            "case_id": int(index),
            "features": [float(validation.iloc[index][column]) for column in FEATURES],
            "expected_label": str(predicted[index]),
        })
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(cases, indent=2), encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--data-dir", type=Path, default=DEFAULT_DATA_DIR)
    parser.add_argument("--output-model", type=Path, default=DEFAULT_MODEL)
    parser.add_argument("--output-metrics", type=Path, default=DEFAULT_METRICS)
    parser.add_argument("--parity-cases", type=Path, default=DEFAULT_PARITY)
    args = parser.parse_args()

    train = enrich(pd.read_csv(args.data_dir / "eligible_prefix_train.csv"))
    validation = enrich(pd.read_csv(args.data_dir / "eligible_prefix_val.csv"))

    train = pd.concat([
        train[train.label == label].sample(n=ROWS_PER_CLASS, random_state=RANDOM_SEED)
        for label in CLASSES
    ]).sample(frac=1, random_state=RANDOM_SEED).reset_index(drop=True)

    scaler = StandardScaler().fit(train[FEATURES])
    x_train = scaler.transform(train[FEATURES])
    x_val = scaler.transform(validation[FEATURES])

    model = SVC(
        kernel="rbf", C=C, gamma=GAMMA, class_weight=CLASS_WEIGHT,
        decision_function_shape="ovr", cache_size=2048,
    )
    model.fit(x_train, train.label)
    pred_val = model.predict(x_val)

    metrics = {
        "model_version": "behavior-svm-prefix-v4d-candidate",
        "algorithm": "RBF_SVM",
        "features": FEATURES,
        "C": C,
        "gamma": GAMMA,
        "class_weight": CLASS_WEIGHT,
        "training_rows": int(len(train)),
        "training_rows_per_class": {str(k): int(v) for k, v in train.label.value_counts().items()},
        "training_seed": RANDOM_SEED,
        "train_sampling": f"{ROWS_PER_CLASS} rows per class from eligible_prefix_train.csv",
        "validation_rows": int(len(validation)),
        "validation": evaluate(validation.label, pred_val),
        "selection_note": "Candidate selected on validation only; no test metrics are used to select this configuration.",
        "evaluation_note": "Balanced, visitor-disjoint validation snapshot; not a time-separated holdout. Candidate only, not final production score.",
    }

    artifact = {
        "model_version": metrics["model_version"],
        "algorithm": metrics["algorithm"],
        "classes": CLASSES,
        "feature_order": FEATURES,
        "C": C,
        "gamma": GAMMA,
        "class_weight": CLASS_WEIGHT,
        "n_support": model.n_support_.tolist(),
        "support_vectors": model.support_vectors_.tolist(),
        "dual_coef": model.dual_coef_.tolist(),
        "intercept": model.intercept_.tolist(),
        "scaler_mean": scaler.mean_.tolist(),
        "scaler_scale": scaler.scale_.tolist(),
        "training_metadata": metrics,
    }

    args.output_model.parent.mkdir(parents=True, exist_ok=True)
    args.output_metrics.parent.mkdir(parents=True, exist_ok=True)
    with gzip.open(args.output_model, "wt", encoding="utf-8") as stream:
        json.dump(artifact, stream, separators=(",", ":"))
    args.output_metrics.write_text(json.dumps(metrics, indent=2), encoding="utf-8")
    make_parity_cases(validation, pred_val, args.parity_cases)
    print(json.dumps({
        "model_version": metrics["model_version"],
        "train_rows": len(train),
        "support_vectors": model.n_support_.tolist(),
        "total_support_vectors": int(sum(model.n_support_)),
        "validation": {key: value for key, value in metrics["validation"].items() if key != "classification_report"},
    }, indent=2))


if __name__ == "__main__":
    main()
