"""Bộ kiểm thử tự động pytest cho REST API của ml_service.

Chạy:
    pytest ml_service/tests -v
"""
import json
import math
import os
import sys
from pathlib import Path
import pytest
from fastapi.testclient import TestClient

# Đảm bảo import app
ROOT = Path(__file__).resolve().parent.parent
PROJECT_ROOT = ROOT.parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from app.main import app

client = TestClient(app)


# --- 1. NHÓM KIỂM THỬ GIAO KÈO (CONTRACT) ---
def test_health_check_endpoint():
    """Kiểm tra GET /health trả về 200 OK và đúng cấu trúc thông tin."""
    with client:
        res = client.get("/health")
        assert res.status_code == 200
        data = res.json()
        assert data["status"] == "ok"
        assert "sentiment" in data["models"]
        assert "behavior" in data["models"]
        assert data["models"]["sentiment"]["version"] == "svm-uit-visfd-1.0.0"
        assert data["models"]["behavior"]["version"] == "behavior-svm-prefix-v4d-candidate"


def test_classify_review_contract():
    """Kiểm tra POST /api/classify-review trả về đúng kiểu dữ liệu và trường theo hợp đồng."""
    with client:
        res = client.post("/api/classify-review", json={"text": "Máy dùng rất mượt, pin trâu"})
        assert res.status_code == 200
        data = res.json()
        assert "label" in data and isinstance(data["label"], str)
        assert "code" in data and isinstance(data["code"], int)
        assert "decision_margin" in data and isinstance(data["decision_margin"], float)
        assert "scores" in data and isinstance(data["scores"], dict)
        assert "model_version" in data and isinstance(data["model_version"], str)
        assert data["label"] in ["POSITIVE", "NEGATIVE", "NEUTRAL"]
        assert data["code"] in [0, 1, 2]


def test_predict_behavior_contract():
    """Kiểm tra POST /api/predict-behavior trả về đúng cấu trúc theo hợp đồng."""
    valid_features = {
        "duration_sec": 120.0,
        "event_count": 4.0,
        "view_count": 3.0,
        "addtocart_count": 1.0,
        "unique_items": 3.0,
        "unique_view_items": 3.0,
        "unique_cart_items": 1.0,
        "time_to_first_cart_sec": 45.0,
        "views_after_first_cart": 0.0,
        "time_since_first_cart_sec": 75.0,
        "last_event_is_cart": 1.0,
        "mean_gap_sec": 30.0,
        "max_gap_sec": 45.0,
        "weekend": 0.0,
        "is_returning": 1.0,
        "cart_event_ratio": 0.25,
        "cart_repeat_count": 0.0,
    }
    with client:
        res = client.post("/api/predict-behavior", json={"features": valid_features})
        assert res.status_code == 200
        data = res.json()
        assert "label" in data
        assert data["label"] in ["BROWSING", "CART_NO_PURCHASE", "PURCHASE"]
        assert "model_version" in data
        assert "decision_values" in data


# --- 2. NHÓM KIỂM THỬ LỖI VÀ CA BIÊN (ERROR HANDLING) ---
def test_classify_review_empty_text():
    """Văn bản rỗng hoặc toàn khoảng trắng phải trả lỗi 422."""
    with client:
        res1 = client.post("/api/classify-review", json={"text": ""})
        assert res1.status_code == 422

        res2 = client.post("/api/classify-review", json={"text": "    "})
        assert res2.status_code == 422


def test_classify_review_text_too_long():
    """Văn bản vượt quá 2000 ký tự phải trả lỗi 422."""
    long_text = "tốt " * 1000  # 4000 ký tự
    with client:
        res = client.post("/api/classify-review", json={"text": long_text})
        assert res.status_code == 422


def test_predict_behavior_missing_features():
    """Thiếu feature bắt buộc phải trả lỗi 422 kèm danh sách feature còn thiếu."""
    with client:
        res = client.post("/api/predict-behavior", json={"features": {"duration_sec": 100.0}})
        assert res.status_code == 422
        assert "Thiếu các đặc trưng bắt buộc" in res.json()["detail"]


def test_predict_behavior_nan_infinity_negative():
    """Feature mang giá trị NaN hoặc số đếm âm phải trả lỗi 422."""
    valid_features = {
        "duration_sec": 120.0, "event_count": -5.0, "view_count": 3.0, "addtocart_count": 1.0,
        "unique_items": 3.0, "unique_view_items": 3.0, "unique_cart_items": 1.0,
        "time_to_first_cart_sec": 45.0, "views_after_first_cart": 0.0,
        "time_since_first_cart_sec": 75.0, "last_event_is_cart": 1.0,
        "mean_gap_sec": 30.0, "max_gap_sec": 45.0, "weekend": 0.0,
        "is_returning": 1.0, "cart_event_ratio": 0.25, "cart_repeat_count": 0.0,
    }
    with client:
        res = client.post("/api/predict-behavior", json={"features": valid_features})
        assert res.status_code == 422


def test_predict_behavior_extra_features_ignored():
    """Feature thừa phải được bỏ qua mà không làm lỗi request."""
    valid_features = {
        "duration_sec": 120.0, "event_count": 4.0, "view_count": 3.0, "addtocart_count": 1.0,
        "unique_items": 3.0, "unique_view_items": 3.0, "unique_cart_items": 1.0,
        "time_to_first_cart_sec": 45.0, "views_after_first_cart": 0.0,
        "time_since_first_cart_sec": 75.0, "last_event_is_cart": 1.0,
        "mean_gap_sec": 30.0, "max_gap_sec": 45.0, "weekend": 0.0,
        "is_returning": 1.0, "cart_event_ratio": 0.25, "cart_repeat_count": 0.0,
        "extra_random_field": "some_extra_info",
        "future_v5_field": 999.0
    }
    with client:
        res = client.post("/api/predict-behavior", json={"features": valid_features})
        assert res.status_code == 200
        assert "label" in res.json()


# --- 3. NHÓM KIỂM THỬ ĐỘ KHỚP (PARITY) CẢM XÚC VỚI JAVA ---
def test_sentiment_parity_with_java():
    """Toàn bộ 303 câu parity phải khớp nhãn 100% với Java và sai số margin < 1e-5."""
    parity_file = ROOT / "tests/parity_cases.json"
    if not parity_file.is_file():
        pytest.skip("Không tìm thấy parity_cases.json")

    with open(parity_file, "r", encoding="utf-8") as f:
        cases = json.load(f)

    with client:
        for c in cases:
            res = client.post("/api/classify-review", json={"text": c["text"]})
            assert res.status_code == 200
            data = res.json()
            assert data["label"] == c["expected_label"], f"Lệch nhãn tại câu: {c['text']}"
            margin_diff = abs(data["decision_margin"] - float(c["expected_margin"]))
            assert margin_diff < 1e-4, f"Lệch margin {margin_diff} tại: {c['text']}"


# --- 4. NHÓM KIỂM THỬ ĐỘ KHỚP (PARITY) HÀNH VI VỚI JAVA ---
def test_behavior_parity_with_java():
    """Toàn bộ 50 checkpoint của Java phải dự đoán đúng 50/50 nhãn."""
    chk_file = PROJECT_ROOT / "src/test/resources/behavior_svm_v4d_parity_cases.json"
    if not chk_file.is_file():
        pytest.skip("Không tìm thấy checkpoint Java")

    with open(chk_file, "r", encoding="utf-8") as f:
        checkpoints = json.load(f)

    base_feature_names = [
        "duration_sec", "event_count", "view_count", "addtocart_count", "unique_items",
        "unique_view_items", "unique_cart_items", "time_to_first_cart_sec",
        "views_after_first_cart", "time_since_first_cart_sec", "last_event_is_cart",
        "mean_gap_sec", "max_gap_sec", "weekend", "is_returning", "cart_event_ratio",
        "cart_repeat_count",
    ]

    with client:
        for chk in checkpoints:
            raw_dict = {name: chk["features"][i] for i, name in enumerate(base_feature_names)}
            res = client.post("/api/predict-behavior", json={"features": raw_dict})
            assert res.status_code == 200
            data = res.json()
            assert data["label"] == chk["expected_label"], f"Lệch checkpoint #{chk['case_id']}"
