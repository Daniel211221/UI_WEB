"""Script xuất 2 mô hình SVM thành file .pkl bằng joblib và tự động kiểm tra parity ngay lập tức.

Chạy:
    python ml_service/export_models.py
"""
from __future__ import annotations

from datetime import datetime, timezone
import gzip
import json
import math
import os
import sys
from pathlib import Path

# Đảm bảo đường dẫn import app.predictors
ROOT = Path(__file__).resolve().parent
PROJECT_ROOT = ROOT.parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

import joblib
import numpy as np
import pandas as pd
import scipy.sparse as sp
import sklearn
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import LinearSVC, SVC

from app.predictors import (
    BASE_FEATURES,
    DERIVED_FEATURES,
    ALL_FEATURES,
    tokenize_sentiment,
    enrich_behavior_features,
)


def export_sentiment_model() -> Path:
    print("--- 1. Xuất mô hình Sentiment SVM (V1) ---")
    source_json_gz = PROJECT_ROOT / "src/main/resources/models/sentiment_svm_v1.json.gz"
    out_pkl = ROOT / "models/sentiment-v1.pkl"

    if not source_json_gz.is_file():
        raise FileNotFoundError(f"Không tìm thấy model nguồn: {source_json_gz}")

    with gzip.open(source_json_gz, "rt", encoding="utf-8") as f:
        raw_model = json.load(f)

    vocab = raw_model["vocabulary"]
    idf = np.array(raw_model["idf"], dtype=np.float64)
    weights = np.array(raw_model["weights"], dtype=np.float64)
    intercept = np.array(raw_model["intercept"], dtype=np.float64)
    classes = np.array(raw_model["classes"])

    vec = TfidfVectorizer(
        tokenizer=tokenize_sentiment,
        ngram_range=(1, 1),
        sublinear_tf=True,
        norm="l2",
        vocabulary=vocab,
        token_pattern=None,
    )
    vec.idf_ = idf
    vec._tfidf._idf_diag = sp.diags(idf, offsets=0, shape=(len(idf), len(idf)), format="csr", dtype=np.float64)

    clf = LinearSVC()
    clf.coef_ = weights
    clf.intercept_ = intercept
    clf.classes_ = classes

    pipe = Pipeline([
        ("vectorizer", vec),
        ("classifier", clf)
    ])

    meta = {
        "model_id": "sentiment-svm-v1",
        "task_type": "sentiment_classification",
        "version": raw_model.get("version", "svm-uit-visfd-1.0.0"),
        "created_at": datetime.now(timezone.utc).isoformat(),
        "sklearn_version": sklearn.__version__,
        "labels": list(classes),
        "label_codes": {"NEGATIVE": 0, "POSITIVE": 1, "NEUTRAL": 2},
        "vocab_size": len(vocab),
        "metrics": {"accuracy": 0.9062, "macro_f1": 0.7362},
    }

    # KIỂM TRA PARITY NGAY TRÊN 303 CÂU
    parity_file = ROOT / "tests/parity_cases.json"
    if not parity_file.is_file():
        raise FileNotFoundError(f"Không tìm thấy file parity: {parity_file}")

    with open(parity_file, "r", encoding="utf-8") as f:
        cases = json.load(f)

    matches = 0
    max_margin_diff = 0.0
    for c in cases:
        text = c["text"]
        dec = pipe.decision_function([text])[0]
        pred_label = clf.classes_[np.argmax(dec)]
        sorted_d = np.sort(dec)
        margin = float(sorted_d[-1] - sorted_d[-2])

        if pred_label == c["expected_label"]:
            matches += 1
        diff = abs(margin - float(c["expected_margin"]))
        if diff > max_margin_diff:
            max_margin_diff = diff

    parity_pct = matches / len(cases)
    print(f"  Kiểm tra parity trên {len(cases)} câu: {matches}/{len(cases)} ({parity_pct:.2%})")
    print(f"  Độ lệch margin lớn nhất: {max_margin_diff:.8f}")

    if matches != len(cases) or max_margin_diff >= 1e-5:
        raise ValueError("LỆCH PARITY VỚI JAVA TRÊN CẢM XÚC! Hủy xuất file .pkl.")

    joblib.dump({"pipeline": pipe, "meta": meta}, out_pkl)
    print(f"  ==> Đã lưu gói model an toàn: {out_pkl} ({out_pkl.stat().st_size:,} bytes)")
    return out_pkl


def export_behavior_model() -> Path:
    print("\n--- 2. Xuất mô hình Behavior SVM (V4D) ---")
    train_csv = PROJECT_ROOT / "ml/behavior_v4b_data/eligible_prefix_train.csv"
    val_csv = PROJECT_ROOT / "ml/behavior_v4b_data/eligible_prefix_val.csv"
    parity_json = PROJECT_ROOT / "src/test/resources/behavior_svm_v4d_parity_cases.json"
    out_pkl = ROOT / "models/behavior-v4d.pkl"

    if not train_csv.is_file():
        raise FileNotFoundError(f"Không tìm thấy: {train_csv}")

    # Đọc và enrich dữ liệu huấn luyện
    def enrich_df(df: pd.DataFrame) -> pd.DataFrame:
        data = df.copy()
        for name in [
            "duration_sec", "mean_gap_sec", "max_gap_sec",
            "time_to_first_cart_sec", "time_since_first_cart_sec",
        ]:
            data[f"log1p_{name}"] = np.log1p(data[name].clip(lower=0))
        data["view_repeat_count"] = (data.view_count - data.unique_view_items).clip(lower=0)
        data["item_repeat_count"] = (data.event_count - data.unique_items).clip(lower=0)
        data["unique_item_ratio"] = np.where(data.event_count > 0, data.unique_items / data.event_count, 0.0)
        data["views_per_sec"] = data.view_count / (data.duration_sec + 1.0)
        has_cart = data.addtocart_count > 0
        ratio = np.where(data.event_count > 0, data.views_after_first_cart / data.event_count, 0.0).clip(0, 1)
        data["cart_position_ratio"] = np.where(has_cart, 1.0 - ratio, 0.0)
        return data

    train_raw = pd.read_csv(train_csv)
    train_enriched = enrich_df(train_raw)

    classes = ["BROWSING", "CART_NO_PURCHASE", "PURCHASE"]
    balanced = []
    for label in classes:
        subset = train_enriched[train_enriched["label"] == label]
        balanced.append(subset.sample(n=3000, random_state=2401))

    train_data = pd.concat(balanced, ignore_index=True)
    X_train = train_data[ALL_FEATURES]
    y_train = train_data["label"]

    scaler = StandardScaler()
    X_train_scaled = scaler.fit_transform(X_train)

    svc = SVC(
        kernel="rbf",
        C=0.5,
        gamma=1.0 / len(ALL_FEATURES),
        class_weight={"CART_NO_PURCHASE": 1.25, "PURCHASE": 1.40},
        decision_function_shape="ovr"
    )
    svc.fit(X_train_scaled, y_train)

    pipe = Pipeline([
        ("scaler", scaler),
        ("classifier", svc)
    ])

    meta = {
        "model_id": "behavior-svm-prefix-v4d-candidate",
        "task_type": "behavior_prediction",
        "version": "behavior-svm-prefix-v4d-candidate",
        "created_at": datetime.now(timezone.utc).isoformat(),
        "sklearn_version": sklearn.__version__,
        "labels": classes,
        "required_features": BASE_FEATURES,
        "all_features": ALL_FEATURES,
        "metrics": {"validation_accuracy": 0.7343, "validation_macro_f1": 0.7307},
    }

    # 1. Kiểm tra 50 checkpoint của Java
    if parity_json.is_file():
        with open(parity_json, "r", encoding="utf-8") as f:
            checkpoints = json.load(f)
        chk_matches = 0
        for chk in checkpoints:
            feat = chk["features"]
            pred = pipe.predict([feat])[0]
            if pred == chk["expected_label"]:
                chk_matches += 1
        print(f"  Kiểm tra 50 checkpoint Java: {chk_matches}/{len(checkpoints)} ({chk_matches/len(checkpoints):.2%})")
        if chk_matches != len(checkpoints):
            raise ValueError("LỆCH CHECKPOINT HÀNH VI VỚI JAVA!")

    # 2. Kiểm tra validation 6.165 mẫu
    if val_csv.is_file():
        val_raw = pd.read_csv(val_csv)
        val_enriched = enrich_df(val_raw)
        val_preds = pipe.predict(val_enriched[ALL_FEATURES])
        val_acc = (val_preds == val_enriched["label"]).mean()
        print(f"  Kiểm tra validation (6.165 mẫu) accuracy: {val_acc:.4%}")
        if abs(val_acc - 0.734307) > 0.001:
            raise ValueError(f"Accuracy validation không khớp mốc chuẩn: {val_acc:.4%}")

    joblib.dump({"pipeline": pipe, "meta": meta}, out_pkl)
    print(f"  ==> Đã lưu gói model an toàn: {out_pkl} ({out_pkl.stat().st_size:,} bytes)")
    return out_pkl


if __name__ == "__main__":
    export_sentiment_model()
    export_behavior_model()
    print("\n[SUCCESS] Hoàn tất xuất và xác minh cả 2 gói mô hình .pkl!")
