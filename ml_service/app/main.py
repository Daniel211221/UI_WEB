"""FastAPI Application phục vụ 2 bài toán SVM: Cảm xúc review và Hành vi người dùng.

Chạy:
    uvicorn app.main:app --host 127.0.0.1 --port 8000
"""
from __future__ import annotations

from contextlib import asynccontextmanager
import os
from pathlib import Path
import sys
from typing import Any, Dict, List, Optional

# Đảm bảo thư mục ml_service nằm trong sys.path để joblib unpickle được module app
_ml_service_dir = str(Path(__file__).resolve().parent.parent)
if _ml_service_dir not in sys.path:
    sys.path.insert(0, _ml_service_dir)

from fastapi import FastAPI, HTTPException, status
from pydantic import BaseModel, Field

from app.predictors import (
    load_model_package,
    predict_sentiment,
    predict_behavior,
)

# Đường dẫn mặc định tới 2 model
DEFAULT_SENTIMENT_PATH = str(Path(__file__).resolve().parent.parent / "models/sentiment-v1.pkl")
DEFAULT_BEHAVIOR_PATH = str(Path(__file__).resolve().parent.parent / "models/behavior-v4d.pkl")

# Quản lý state của model
app_state: Dict[str, Any] = {
    "sentiment_pipeline": None,
    "sentiment_meta": None,
    "sentiment_error": None,
    "behavior_pipeline": None,
    "behavior_meta": None,
    "behavior_error": None,
}


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Nạp cả 2 gói model khi khởi động service."""
    sentiment_path = os.getenv("SENTIMENT_MODEL_PATH", DEFAULT_SENTIMENT_PATH)
    behavior_path = os.getenv("BEHAVIOR_MODEL_PATH", DEFAULT_BEHAVIOR_PATH)

    try:
        pipe_s, meta_s = load_model_package(sentiment_path, expected_task="sentiment_classification")
        app_state["sentiment_pipeline"] = pipe_s
        app_state["sentiment_meta"] = meta_s
        print(f"[OK] Loaded Sentiment model: {meta_s.get('version')}")
    except Exception as e:
        app_state["sentiment_error"] = str(e)
        print(f"[ERROR] Failed to load Sentiment model: {e}")

    try:
        pipe_b, meta_b = load_model_package(behavior_path, expected_task="behavior_prediction")
        app_state["behavior_pipeline"] = pipe_b
        app_state["behavior_meta"] = meta_b
        print(f"[OK] Loaded Behavior model: {meta_b.get('version')}")
    except Exception as e:
        app_state["behavior_error"] = str(e)
        print(f"[ERROR] Failed to load Behavior model: {e}")

    yield

    app_state.clear()


app = FastAPI(
    title="Technomous ML Microservice",
    description="REST API phân tích cảm xúc đánh giá và dự đoán hành vi khách hàng sử dụng SVM",
    version="1.0.0",
    lifespan=lifespan,
)


# --- Pydantic Schemas ---
class ReviewRequest(BaseModel):
    text: str = Field(..., description="Nội dung đánh giá tiếng Việt cần phân loại")


class ReviewResponse(BaseModel):
    label: str
    code: int
    decision_margin: float
    scores: Dict[str, float]
    model_version: str


class BehaviorRequest(BaseModel):
    features: Dict[str, Any] = Field(..., description="Dictionary 17 đặc trưng cơ sở theo tên")


class BehaviorResponse(BaseModel):
    label: str
    model_version: str
    scores: Optional[Dict[str, float]] = None
    votes: Optional[List[int]] = None
    decision_values: Optional[List[float]] = None


# --- Endpoints ---
@app.get("/health", status_code=status.HTTP_200_OK)
def health_check():
    """Kiểm tra sức khỏe của dịch vụ và trạng thái nạp của 2 mô hình."""
    has_sentiment = app_state.get("sentiment_pipeline") is not None
    has_behavior = app_state.get("behavior_pipeline") is not None

    if not (has_sentiment and has_behavior):
        errors = {}
        if not has_sentiment:
            errors["sentiment"] = app_state.get("sentiment_error", "Not loaded")
        if not has_behavior:
            errors["behavior"] = app_state.get("behavior_error", "Not loaded")
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail={"status": "error", "message": "Một hoặc nhiều mô hình chưa sẵn sàng", "errors": errors},
        )

    return {
        "status": "ok",
        "models": {
            "sentiment": {
                "version": app_state["sentiment_meta"].get("version"),
                "created_at": app_state["sentiment_meta"].get("created_at"),
            },
            "behavior": {
                "version": app_state["behavior_meta"].get("version"),
                "created_at": app_state["behavior_meta"].get("created_at"),
            },
        },
    }


@app.post("/api/classify-review", response_model=ReviewResponse, status_code=status.HTTP_200_OK)
def classify_review(req: ReviewRequest):
    """Phân loại cảm xúc đánh giá sản phẩm (POSITIVE / NEGATIVE / NEUTRAL)."""
    pipe = app_state.get("sentiment_pipeline")
    meta = app_state.get("sentiment_meta")

    if pipe is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Mô hình phân loại cảm xúc chưa được nạp.",
        )

    try:
        return predict_sentiment(pipe, meta, req.text)
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=f"Lỗi suy luận: {e}")


@app.post("/api/predict-behavior", response_model=BehaviorResponse, status_code=status.HTTP_200_OK)
def predict_behavior_endpoint(req: BehaviorRequest):
    """Dự đoán hành vi phiên truy cập (BROWSING / CART_NO_PURCHASE / PURCHASE)."""
    pipe = app_state.get("behavior_pipeline")
    meta = app_state.get("behavior_meta")

    if pipe is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Mô hình dự đoán hành vi chưa được nạp.",
        )

    try:
        return predict_behavior(pipe, meta, req.features)
    except ValueError as e:
        raise HTTPException(status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=status.HTTP_500_INTERNAL_SERVER_ERROR, detail=f"Lỗi suy luận: {e}")
