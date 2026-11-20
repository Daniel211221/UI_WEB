"""Module lõi thực hiện suy luận cho 2 mô hình SVM.

Tuân thủ nghiêm ngặt nguyên tắc:
1. Chỉ dùng các hàm thuần túy (không dùng class tự định nghĩa) để tránh lỗi deserialize joblib.
2. Suy luận bằng đối tượng scikit-learn chuẩn.
3. Không đổi tên hoặc di chuyển các hàm trong module này.
"""
from __future__ import annotations

import math
import os
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import joblib
import numpy as np
import regex
import sklearn
import unicodedata

# Bảng chuẩn hóa 13 từ viết tắt/teencode tiếng Việt
TOKEN_NORMALIZATION: Dict[str, str] = {
    "k": "không",
    "ko": "không",
    "khum": "không",
    "hok": "không",
    "hong": "không",
    "hông": "không",
    "sp": "sảnphẩm",
    "đt": "điệnthoại",
    "dt": "điệnthoại",
    "nv": "nhânviên",
    "bh": "bảohành",
    "oke": "ok",
    "oki": "ok",
}

# Regex tách từ tương thích hoàn toàn với Java (?U)\b\w+\b
JAVA_WORD_CHAR = r"[\p{L}\p{N}\p{Pc}\p{M}\u200c\u200d]"
WORD_PATTERN = regex.compile(r"\b" + JAVA_WORD_CHAR + r"+\b")
URL_PATTERN = regex.compile(r"https?://\S+|www\.\S+", regex.IGNORECASE)
HTML_PATTERN = regex.compile(r"<[^>]+>")
POSITIVE_EMOJI_PATTERN = regex.compile(r"[😍🥰😊😁👍❤💯👌]")
NEGATIVE_EMOJI_PATTERN = regex.compile(r"[😡🤬😞😢😭👎💔]")
REPEATED_LETTER_PATTERN = regex.compile(r"(\p{L})\1{2,}")

BASE_FEATURES: List[str] = [
    "duration_sec", "event_count", "view_count", "addtocart_count", "unique_items",
    "unique_view_items", "unique_cart_items", "time_to_first_cart_sec",
    "views_after_first_cart", "time_since_first_cart_sec", "last_event_is_cart",
    "mean_gap_sec", "max_gap_sec", "weekend", "is_returning", "cart_event_ratio",
    "cart_repeat_count",
]

DERIVED_FEATURES: List[str] = [
    "log1p_duration_sec", "log1p_mean_gap_sec", "log1p_max_gap_sec",
    "log1p_time_to_first_cart_sec", "log1p_time_since_first_cart_sec",
    "view_repeat_count", "item_repeat_count", "unique_item_ratio", "views_per_sec",
    "cart_position_ratio",
]

ALL_FEATURES: List[str] = BASE_FEATURES + DERIVED_FEATURES


def tokenize_sentiment(raw_text: str) -> List[str]:
    """Tách token tiếng Việt khớp 100% với logic Java SentimentService.tokenize()."""
    if not raw_text or not raw_text.strip():
        return []

    norm = unicodedata.normalize("NFKC", raw_text).lower()
    norm = URL_PATTERN.sub(" url ", norm)
    norm = HTML_PATTERN.sub(" ", norm)
    norm = POSITIVE_EMOJI_PATTERN.sub(" emopos ", norm)
    norm = NEGATIVE_EMOJI_PATTERN.sub(" emoneg ", norm)

    raw_tokens = WORD_PATTERN.findall(norm)
    tokens: List[str] = []
    for t in raw_tokens:
        tok = REPEATED_LETTER_PATTERN.sub(r"\1\1", t)
        tok = TOKEN_NORMALIZATION.get(tok, tok)
        tokens.append(tok)

    # Sinh unigram và bigram liền kề
    all_terms: List[str] = list(tokens)
    for i in range(1, len(tokens)):
        all_terms.append(f"{tokens[i-1]} {tokens[i]}")

    return all_terms


def enrich_behavior_features(raw_features: Dict[str, float]) -> List[float]:
    """Tính 10 feature dẫn xuất từ 17 feature cơ sở khớp 100% hàm enrich của V4D."""
    dur = float(raw_features.get("duration_sec", 0.0))
    evt_cnt = float(raw_features.get("event_count", 0.0))
    view_cnt = float(raw_features.get("view_count", 0.0))
    cart_cnt = float(raw_features.get("addtocart_count", 0.0))
    uniq_items = float(raw_features.get("unique_items", 0.0))
    uniq_view = float(raw_features.get("unique_view_items", 0.0))
    uniq_cart = float(raw_features.get("unique_cart_items", 0.0))
    t_first_cart = float(raw_features.get("time_to_first_cart_sec", 0.0))
    views_after_cart = float(raw_features.get("views_after_first_cart", 0.0))
    t_since_first_cart = float(raw_features.get("time_since_first_cart_sec", 0.0))
    last_is_cart = float(raw_features.get("last_event_is_cart", 0.0))
    mean_gap = float(raw_features.get("mean_gap_sec", 0.0))
    max_gap = float(raw_features.get("max_gap_sec", 0.0))
    weekend = float(raw_features.get("weekend", 0.0))
    is_ret = float(raw_features.get("is_returning", 0.0))
    cart_ratio = float(raw_features.get("cart_event_ratio", 0.0))
    cart_repeat = float(raw_features.get("cart_repeat_count", 0.0))

    # 10 feature dẫn xuất
    log1p_dur = math.log1p(max(0.0, dur))
    log1p_mean_gap = math.log1p(max(0.0, mean_gap))
    log1p_max_gap = math.log1p(max(0.0, max_gap))
    log1p_t_first_cart = math.log1p(max(0.0, t_first_cart))
    log1p_t_since_first_cart = math.log1p(max(0.0, t_since_first_cart))
    view_repeat = max(0.0, view_cnt - uniq_view)
    item_repeat = max(0.0, evt_cnt - uniq_items)
    uniq_item_ratio = (uniq_items / evt_cnt) if evt_cnt > 0.0 else 0.0
    views_per_sec = view_cnt / (dur + 1.0)
    has_cart = cart_cnt > 0.0
    ratio = max(0.0, min(1.0, views_after_cart / evt_cnt)) if evt_cnt > 0.0 else 0.0
    cart_pos_ratio = (1.0 - ratio) if has_cart else 0.0

    return [
        dur, evt_cnt, view_cnt, cart_cnt, uniq_items, uniq_view, uniq_cart,
        t_first_cart, views_after_cart, t_since_first_cart, last_is_cart,
        mean_gap, max_gap, weekend, is_ret, cart_ratio, cart_repeat,
        log1p_dur, log1p_mean_gap, log1p_max_gap, log1p_t_first_cart,
        log1p_t_since_first_cart, view_repeat, item_repeat, uniq_item_ratio,
        views_per_sec, cart_pos_ratio
    ]


def load_model_package(file_path: str, expected_task: str) -> Tuple[Any, Dict[str, Any]]:
    """Nạp file .pkl và kiểm tra tính toàn vẹn fail-fast."""
    path = Path(file_path)
    if not path.is_file():
        raise FileNotFoundError(f"Không tìm thấy file model tại: {file_path}")

    data = joblib.load(path)
    if not isinstance(data, dict) or "pipeline" not in data or "meta" not in data:
        raise ValueError(f"File model {file_path} không đúng cấu trúc dict {{pipeline, meta}}.")

    meta = data["meta"]
    if meta.get("task_type") != expected_task:
        raise ValueError(
            f"Loại nhiệm vụ không khớp: mong đợi '{expected_task}', thực tế '{meta.get('task_type')}'."
        )

    saved_sklearn = meta.get("sklearn_version")
    current_sklearn = sklearn.__version__
    if saved_sklearn and saved_sklearn != current_sklearn:
        # Cảnh báo khác biệt phiên bản
        pass

    return data["pipeline"], meta


def predict_sentiment(pipeline: Any, meta: Dict[str, Any], text: str) -> Dict[str, Any]:
    """Thực hiện suy luận cảm xúc và tính margin."""
    if not text or not text.strip():
        raise ValueError("Văn bản đánh giá không được để trống hoặc chỉ chứa khoảng trắng.")

    if len(text) > 2000:
        raise ValueError("Văn bản đánh giá vượt quá độ dài tối đa cho phép (2000 ký tự).")

    # Pipeline nhận list các chuỗi
    decision = pipeline.decision_function([text])[0]
    classes = pipeline.classes_

    best_idx = int(np.argmax(decision))
    sorted_d = np.sort(decision)
    margin = float(sorted_d[-1] - sorted_d[-2])
    pred_label = str(classes[best_idx])

    label_codes = meta.get("label_codes", {"NEGATIVE": 0, "POSITIVE": 1, "NEUTRAL": 2})
    code = int(label_codes.get(pred_label, -1))

    scores = {str(classes[i]): float(decision[i]) for i in range(len(classes))}

    return {
        "label": pred_label,
        "code": code,
        "decision_margin": round(margin, 6),
        "scores": scores,
        "model_version": meta.get("version", "svm-uit-visfd-1.0.0"),
    }


def predict_behavior(pipeline: Any, meta: Dict[str, Any], raw_features: Dict[str, Any]) -> Dict[str, Any]:
    """Thực hiện suy luận hành vi người dùng từ 17 feature cơ sở."""
    required = meta.get("required_features", BASE_FEATURES)
    missing = [f for f in required if f not in raw_features]
    if missing:
        raise ValueError(f"Thiếu các đặc trưng bắt buộc: {missing}")

    # Validate numbers
    clean_raw: Dict[str, float] = {}
    for k in required:
        v = raw_features[k]
        try:
            val = float(v)
            if math.isnan(val) or math.isinf(val):
                raise ValueError(f"Giá trị đặc trưng '{k}' không hợp lệ (NaN hoặc Infinity).")
            if k in ["event_count", "view_count", "addtocart_count", "unique_items", "unique_view_items", "unique_cart_items"] and val < 0:
                raise ValueError(f"Đặc trưng đếm '{k}' không được là số âm.")
            clean_raw[k] = val
        except (TypeError, ValueError) as err:
            raise ValueError(f"Giá trị đặc trưng '{k}' không thể chuyển thành số: {err}")

    # Tính 27 features
    enriched_vector = enrich_behavior_features(clean_raw)

    pred = pipeline.predict([enriched_vector])[0]
    pred_label = str(pred)

    result: Dict[str, Any] = {
        "label": pred_label,
        "model_version": meta.get("version", "behavior-svm-prefix-v4d-candidate"),
        "scores": None,
        "votes": None,
        "decision_values": None,
    }

    if hasattr(pipeline, "decision_function"):
        try:
            dec = pipeline.decision_function([enriched_vector])[0]
            result["decision_values"] = [round(float(x), 6) for x in dec]
        except Exception:
            pass

    return result
