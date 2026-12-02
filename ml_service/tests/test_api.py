"""Tests for the unified Sentiment V2 API and Java Behavior K5 ownership contract."""
from __future__ import annotations

import hashlib
from pathlib import Path
import sys

from fastapi.testclient import TestClient

ROOT = Path(__file__).resolve().parent.parent
PROJECT_ROOT = ROOT.parent
for path in (ROOT, PROJECT_ROOT):
    if str(path) not in sys.path:
        sys.path.insert(0, str(path))

from app.main import app
from app.sentiment_v2_json import default_model_path, load_configured_model, MODEL_VERSION

client = TestClient(app)
EXPECTED_V2_SHA256 = "8704eac1371191e83869d0e9f2f69ab8a8c26f0a0abddd9bcdf91fc3e26ad312"


def test_v2_artifact_hash_and_metadata_are_pinned():
    path = default_model_path()
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    assert digest == EXPECTED_V2_SHA256
    model = load_configured_model()
    assert model.version == MODEL_VERSION
    assert len(model.vocabulary) == 19435
    assert model.classes == ["NEGATIVE", "NEUTRAL", "POSITIVE"]


def test_health_reports_current_runtime_owners():
    with client:
        response = client.get("/health")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "ok"
    assert data["models"]["sentiment"]["version"] == MODEL_VERSION
    assert data["models"]["sentiment"]["runtime"] == "PYTHON_FASTAPI"
    assert data["models"]["sentiment"]["sha256"] == EXPECTED_V2_SHA256
    assert data["models"]["behavior"]["runtime"] == "JAVA_IN_JVM"


def test_classify_review_returns_v2_contract():
    with client:
        response = client.post("/api/classify-review", json={"text": "Laptop dùng ổn, pin tốt"})
    assert response.status_code == 200
    data = response.json()
    assert data["label"] in {"NEGATIVE", "NEUTRAL", "POSITIVE"}
    assert data["code"] in {0, 1, 2}
    assert isinstance(data["decision_margin"], float)
    assert data["decision_margin"] >= 0
    assert set(data["scores"]) == {"NEGATIVE", "NEUTRAL", "POSITIVE"}
    assert data["model_version"] == MODEL_VERSION
    assert data["model_sha256"] == EXPECTED_V2_SHA256
    assert data["inference_source"] == "PYTHON_API"


def test_three_sanity_classes_match_java_contract_examples():
    examples = [
        ("Sản phẩm rất tốt, pin trâu, giao hàng nhanh", "POSITIVE"),
        ("Máy lỗi liên tục, nhân viên không hỗ trợ, quá thất vọng", "NEGATIVE"),
        ("Sản phẩm dùng tạm được, không có gì đặc biệt", "NEUTRAL"),
    ]
    with client:
        for text, expected in examples:
            response = client.post("/api/classify-review", json={"text": text})
            assert response.status_code == 200
            assert response.json()["label"] == expected


def test_classify_review_rejects_empty_text():
    with client:
        assert client.post("/api/classify-review", json={"text": ""}).status_code == 422
        assert client.post("/api/classify-review", json={"text": "   "}).status_code == 422


def test_classify_review_rejects_text_over_2000_characters():
    with client:
        response = client.post("/api/classify-review", json={"text": "tốt " * 600})
    assert response.status_code == 422


def test_unknown_vocabulary_returns_422_for_java_fallback():
    with client:
        response = client.post("/api/classify-review", json={"text": "qxzv qxzv qxzv"})
    assert response.status_code == 422


def test_behavior_v4d_python_endpoint_is_disabled():
    with client:
        response = client.post("/api/predict-behavior", json={"features": {}})
    assert response.status_code == 410
    assert "Java Behavior SVM K5" in response.json()["detail"]


def test_sentiment_prediction_is_deterministic():
    model = load_configured_model()
    text = "Máy chạy ổn định, màn hình đẹp, pin dùng lâu"
    first = model.predict(text)
    second = model.predict(text)
    assert first == second


def test_v2_alias_and_trigram_path_is_available():
    model = load_configured_model()
    tokens = model.predict("sp này dùng ok, pin bthg và không nóng")
    assert tokens is not None
    assert tokens["model_version"] == MODEL_VERSION
    assert tokens["label"] in {"NEGATIVE", "NEUTRAL", "POSITIVE"}
