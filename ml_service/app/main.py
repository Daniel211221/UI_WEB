"""Technomous Python ML API.

Current runtime contract:
- Sentiment: the same Binary Word TF-IDF exp1 JSON artifact used by Java V2.
- Behavior: SVM K5 runs in Java; the legacy Python V4D endpoint is disabled.
"""
from __future__ import annotations

from contextlib import asynccontextmanager
from typing import Any, Dict

from fastapi import FastAPI, HTTPException, status
from pydantic import BaseModel, Field

try:
    from ml_service.app.sentiment_v2_json import load_configured_model, MODEL_VERSION
except ImportError:  # pytest may place ml_service/ directly on sys.path
    from app.sentiment_v2_json import load_configured_model, MODEL_VERSION

app_state: Dict[str, Any] = {
    "sentiment_model": None,
    "sentiment_error": None,
}


@asynccontextmanager
async def lifespan(app: FastAPI):
    try:
        model = load_configured_model()
        if model.version != MODEL_VERSION:
            raise RuntimeError("Loaded Sentiment model version is not the approved V2 Binary exp1")
        app_state["sentiment_model"] = model
        app_state["sentiment_error"] = None
        print(f"[OK] Loaded Sentiment V2 JSON model: {model.version}")
    except Exception as exc:  # startup stays diagnosable; /health reports 503
        app_state["sentiment_model"] = None
        app_state["sentiment_error"] = f"{type(exc).__name__}: {exc}"
        print(f"[ERROR] Cannot load Sentiment V2 model: {app_state['sentiment_error']}")

    yield
    app_state.clear()


app = FastAPI(
    title="Technomous ML Microservice",
    description=(
        "Sentiment V2 Binary Word TF-IDF API. Behavior SVM K5 inference is provided by Java."
    ),
    version="2.0.0",
    lifespan=lifespan,
)


class ReviewRequest(BaseModel):
    text: str = Field(..., description="Nội dung đánh giá tiếng Việt cần phân loại")


class ReviewResponse(BaseModel):
    label: str
    code: int
    decision_margin: float
    scores: Dict[str, float]
    model_version: str
    model_sha256: str
    inference_source: str


@app.get("/health", status_code=status.HTTP_200_OK)
def health_check():
    model = app_state.get("sentiment_model")
    if model is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail={
                "status": "error",
                "message": "Sentiment V2 model is not ready",
                "error": app_state.get("sentiment_error") or "Not loaded",
            },
        )

    return {
        "status": "ok",
        "models": {
            "sentiment": {
                "version": model.version,
                "runtime": "PYTHON_FASTAPI",
                "sha256": model.artifact_sha256,
            },
            "behavior": {
                "version": "behavior-svm-k5-rbf-59f-20261123",
                "runtime": "JAVA_IN_JVM",
                "note": "Behavior K5 is not served by this Python API.",
            },
        },
    }


@app.post("/api/classify-review", response_model=ReviewResponse, status_code=status.HTTP_200_OK)
def classify_review(req: ReviewRequest):
    model = app_state.get("sentiment_model")
    if model is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Sentiment V2 model is not loaded.",
        )

    try:
        result = model.predict(req.text)
        if result is None:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
                detail="Không có feature thuộc vocabulary V2; Java fallback sẽ xử lý tiếp.",
            )
        return result
    except ValueError as exc:
        raise HTTPException(status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail=str(exc))
    except HTTPException:
        raise
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Sentiment V2 inference failed: {type(exc).__name__}",
        )


@app.post("/api/predict-behavior", status_code=status.HTTP_410_GONE)
def predict_behavior_legacy():
    """The old V4D endpoint is deliberately disabled; current Behavior is Java K5."""
    raise HTTPException(
        status_code=status.HTTP_410_GONE,
        detail="Behavior V4D is legacy and disabled. Use the Java Behavior SVM K5 runtime.",
    )
