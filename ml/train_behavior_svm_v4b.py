"""Re-train the Behavior SVM v4b candidate from the checked prefix datasets.

The prefix CSVs are generated from RetailRocket events.csv during the data-audit
step and contain only pre-outcome behavior features. This script intentionally
keeps the training/inference feature contract identical to the Java code.
"""
from __future__ import annotations

import argparse
import gzip
import json
from pathlib import Path

import numpy as np
import pandas as pd
from sklearn.metrics import (
    accuracy_score,
    classification_report,
    confusion_matrix,
    f1_score,
    precision_score,
    recall_score,
)
from sklearn.preprocessing import StandardScaler
from sklearn.svm import SVC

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


def enrich(df: pd.DataFrame) -> pd.DataFrame:
    d = df.copy()
    for c in [
        "duration_sec", "mean_gap_sec", "max_gap_sec",
        "time_to_first_cart_sec", "time_since_first_cart_sec",
    ]:
        d[f"log1p_{c}"] = np.log1p(d[c].clip(lower=0))
    d["view_repeat_count"] = (d.view_count - d.unique_view_items).clip(lower=0)
    d["item_repeat_count"] = (d.event_count - d.unique_items).clip(lower=0)
    d["unique_item_ratio"] = (
        d.unique_items / d.event_count.replace(0, np.nan)
    ).fillna(0)
    d["views_per_sec"] = d.view_count / (d.duration_sec + 1)
    d["cart_position_ratio"] = np.where(
        d.addtocart_count > 0,
        1 - np.clip(d.views_after_first_cart / d.event_count.replace(0, np.nan), 0, 1).fillna(0),
        0,
    )
    return d


def evaluate(y_true, y_pred):
    return {
        "accuracy": accuracy_score(y_true, y_pred),
        "macro_f1": f1_score(y_true, y_pred, average="macro"),
        "macro_precision": precision_score(y_true, y_pred, average="macro", zero_division=0),
        "macro_recall": recall_score(y_true, y_pred, average="macro"),
        "purchase_precision": precision_score(y_true, y_pred, labels=["PURCHASE"], average="macro", zero_division=0),
        "purchase_recall": recall_score(y_true, y_pred, labels=["PURCHASE"], average="macro"),
        "purchase_f1": f1_score(y_true, y_pred, labels=["PURCHASE"], average="macro"),
        "confusion_matrix": confusion_matrix(y_true, y_pred, labels=CLASSES).tolist(),
        "classification_report": classification_report(y_true, y_pred, labels=CLASSES, output_dict=True, zero_division=0),
    }


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--data-dir", type=Path, default=Path(__file__).parent / "behavior_v4b_data")
    parser.add_argument("--output-model", type=Path, default=Path(__file__).parent / "../src/main/resources/models/behavior_svm_prefix_v4b.json.gz")
    parser.add_argument("--output-metrics", type=Path, default=Path(__file__).parent / "behavior_svm_prefix_v4b_metrics.json")
    args = parser.parse_args()

    train = enrich(pd.read_csv(args.data_dir / "eligible_prefix_train.csv"))
    val = enrich(pd.read_csv(args.data_dir / "eligible_prefix_val.csv"))
    test = enrich(pd.read_csv(args.data_dir / "eligible_prefix_test.csv"))

    scaler = StandardScaler().fit(train[FEATURES])
    X_train = scaler.transform(train[FEATURES])
    X_val = scaler.transform(val[FEATURES])
    X_test = scaler.transform(test[FEATURES])

    model = SVC(
        kernel="rbf",
        C=1.0,
        gamma=0.5 / len(FEATURES),
        class_weight={"PURCHASE": 1.75},
        decision_function_shape="ovr",
        cache_size=4096,
    )
    model.fit(X_train, train.label)

    pred_val = model.predict(X_val)
    pred_test = model.predict(X_test)
    metrics = {
        "model_version": "behavior-svm-prefix-v4b-candidate",
        "algorithm": "RBF_SVM",
        "features": FEATURES,
        "C": 1.0,
        "gamma": 0.5 / len(FEATURES),
        "class_weight": {"PURCHASE": 1.75},
        "train_rows": len(train),
        "val_rows": len(val),
        "test_rows": len(test),
        "validation": evaluate(val.label, pred_val),
        "test": evaluate(test.label, pred_test),
    }

    artifact = {
        "model_version": metrics["model_version"],
        "algorithm": metrics["algorithm"],
        "classes": CLASSES,
        "feature_order": FEATURES,
        "C": 1.0,
        "gamma": 0.5 / len(FEATURES),
        "class_weight": {"PURCHASE": 1.75},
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
    with gzip.open(args.output_model, "wt", encoding="utf-8") as fh:
        json.dump(artifact, fh, separators=(",", ":"))
    args.output_metrics.write_text(json.dumps(metrics, indent=2), encoding="utf-8")
    print(json.dumps(metrics, indent=2))


if __name__ == "__main__":
    main()
