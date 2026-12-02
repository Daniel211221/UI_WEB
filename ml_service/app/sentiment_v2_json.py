"""Pure-Python inference for the exact Java Sentiment V2 Binary Word TF-IDF artifact.

The API reads the same gzip JSON artifact as Java; it does not load the legacy
Phuoc sentiment-v1.pkl model. Feature construction and score accumulation are
kept explicit to make Java/Python parity testable.
"""
from __future__ import annotations

import gzip
import hashlib
import json
import math
import os
import unicodedata
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Dict, List, Mapping, Optional

import regex

MODEL_VERSION = "svm-vietnamese-binary-word-tfidf-exp1-20261119"
MODEL_SHA256 = "8704eac1371191e83869d0e9f2f69ab8a8c26f0a0abddd9bcdf91fc3e26ad312"
MAX_TEXT_LENGTH = 2000

URL_PATTERN = regex.compile(r"https?://\S+|www\.\S+", regex.IGNORECASE)
HTML_PATTERN = regex.compile(r"<[^>]+>")
POSITIVE_EMOJI_PATTERN = regex.compile(r"[😍🥰😊😁👍❤💯👌]")
NEGATIVE_EMOJI_PATTERN = regex.compile(r"[😡🤬😞😢😭👎💔]")
# Mirrors Java Pattern (?U)\b\w+\b as closely as the `regex` package permits.
WORD_PATTERN = regex.compile(r"(?V1)\b[\p{L}\p{N}\p{Pc}\p{M}\u200c\u200d]+\b")
REPEATED_LETTER_PATTERN = regex.compile(r"(\p{L})\1{2,}")

TOKEN_NORMALIZATION_V2: Dict[str, str] = {
    "k": "không", "ko": "không", "khum": "không", "hok": "không",
    "hong": "không", "hông": "không", "sp": "sảnphẩm", "đt": "điệnthoại",
    "dt": "điệnthoại", "nv": "nhânviên", "bh": "bảohành", "oke": "ok",
    "oki": "ok", "dc": "được", "đc": "được", "bthg": "bìnhthường",
    "mik": "mình", "mn": "mọingười", "cx": "cũng", "thik": "thích",
    "thx": "cảmơn", "thanks": "cảmơn", "tks": "cảmơn", "thui": "thôi",
}


@dataclass(frozen=True)
class SentimentV2JsonModel:
    version: str
    classes: List[str]
    vocabulary: Mapping[str, int]
    idf: List[float]
    weights: List[List[float]]
    intercept: List[float]
    decision_offsets: List[float]
    word_ngram_max: int
    binary_tf: bool
    artifact_sha256: str

    @classmethod
    def load(cls, path: str | Path) -> "SentimentV2JsonModel":
        model_path = Path(path).expanduser().resolve()
        if not model_path.is_file():
            raise FileNotFoundError(f"Không tìm thấy Sentiment V2 artifact: {model_path}")
        archive_bytes = model_path.read_bytes()
        artifact_sha256 = hashlib.sha256(archive_bytes).hexdigest()
        if artifact_sha256 != MODEL_SHA256:
            raise ValueError(
                f"Sentiment V2 artifact SHA-256 mismatch: expected {MODEL_SHA256}, got {artifact_sha256}"
            )
        raw = json.loads(gzip.decompress(archive_bytes).decode("utf-8"))

        version = raw.get("version")
        classes = raw.get("classes")
        vocabulary = raw.get("vocabulary")
        idf = raw.get("idf")
        weights = raw.get("weights")
        intercept = raw.get("intercept")
        offsets = raw.get("decisionOffsets") or [0.0, 0.0, 0.0]
        ngram_max = int(raw.get("wordNgramMax", 2))
        binary_tf = bool(raw.get("binaryTf", False))

        if version != MODEL_VERSION:
            raise ValueError(f"Sai model version: mong đợi {MODEL_VERSION}, nhận {version!r}")
        if classes != ["NEGATIVE", "NEUTRAL", "POSITIVE"]:
            raise ValueError("Class order không khớp Java Sentiment V2")
        if not isinstance(vocabulary, dict) or not vocabulary:
            raise ValueError("Vocabulary rỗng hoặc sai định dạng")
        if not isinstance(idf, list) or len(idf) != len(vocabulary):
            raise ValueError("Vocabulary/IDF không cùng kích thước")
        if not isinstance(weights, list) or len(weights) != 3 or any(len(row) != len(idf) for row in weights):
            raise ValueError("Weights không khớp số lớp hoặc chiều feature")
        if not isinstance(intercept, list) or len(intercept) != 3 or len(offsets) != 3:
            raise ValueError("Intercept/decisionOffsets sai số lớp")
        if ngram_max != 3 or not binary_tf:
            raise ValueError("Sentiment V2 artifact không đúng Binary Word TF-IDF unigram–trigram")
        if any(not str(term).startswith("w:") for term in vocabulary):
            raise ValueError("Artifact V2 hiện tại phải là word-only; không hỗ trợ char channels")

        indices = list(vocabulary.values())
        if len(set(indices)) != len(indices) or sorted(indices) != list(range(len(indices))):
            raise ValueError("Vocabulary index không liên tục hoặc bị trùng")
        if any(not math.isfinite(float(value)) or float(value) < 0 for value in idf):
            raise ValueError("IDF chứa giá trị không hợp lệ")
        for row in weights:
            if any(not math.isfinite(float(value)) for value in row):
                raise ValueError("Weights chứa giá trị không hữu hạn")
        if any(not math.isfinite(float(value)) for value in list(intercept) + list(offsets)):
            raise ValueError("Intercept/offset chứa giá trị không hữu hạn")

        return cls(
            version=version,
            classes=list(classes),
            vocabulary={str(key): int(value) for key, value in vocabulary.items()},
            idf=[float(value) for value in idf],
            weights=[[float(value) for value in row] for row in weights],
            intercept=[float(value) for value in intercept],
            decision_offsets=[float(value) for value in offsets],
            word_ngram_max=ngram_max,
            binary_tf=binary_tf,
            artifact_sha256=artifact_sha256,
        )

    def predict(self, raw_text: str) -> Optional[Dict[str, Any]]:
        if raw_text is None or not raw_text.strip():
            raise ValueError("Văn bản đánh giá không được để trống hoặc chỉ chứa khoảng trắng.")
        if len(raw_text) > MAX_TEXT_LENGTH:
            raise ValueError(f"Văn bản đánh giá vượt quá độ dài tối đa {MAX_TEXT_LENGTH} ký tự.")

        tokens = tokenize_v2(raw_text)
        if not tokens:
            return None

        term_indices: Dict[int, int] = {}
        for index, token in enumerate(tokens):
            _add_term(self.vocabulary, "w:" + token, term_indices)
            if index > 0:
                _add_term(self.vocabulary, "w:" + tokens[index - 1] + " " + token, term_indices)
            if index > 1 and self.word_ngram_max >= 3:
                _add_term(
                    self.vocabulary,
                    "w:" + tokens[index - 2] + " " + tokens[index - 1] + " " + token,
                    term_indices,
                )

        if not term_indices:
            return None

        # Java uses TreeMap<Integer, Integer>; accumulate in sorted feature-index order.
        tfidf: List[tuple[int, float]] = []
        norm_squared = 0.0
        for feature_index in sorted(term_indices):
            tf = 1.0 if self.binary_tf else 1.0 + math.log(term_indices[feature_index])
            value = tf * self.idf[feature_index]
            tfidf.append((feature_index, value))
            norm_squared += value * value

        norm = math.sqrt(norm_squared)
        if norm == 0.0:
            return None

        scores: List[float] = []
        for class_index in range(len(self.classes)):
            score = self.intercept[class_index]
            class_weights = self.weights[class_index]
            for feature_index, value in tfidf:
                score += class_weights[feature_index] * (value / norm)
            score += self.decision_offsets[class_index]
            scores.append(score)

        # Keep the same stable tie handling as SentimentService.java.
        best_index = 0
        second_index = 1
        if scores[second_index] > scores[best_index]:
            best_index, second_index = second_index, best_index
        for index in range(2, len(scores)):
            if scores[index] > scores[best_index]:
                second_index = best_index
                best_index = index
            elif scores[index] > scores[second_index]:
                second_index = index

        label = self.classes[best_index]
        margin = scores[best_index] - scores[second_index]
        code_map = {"NEGATIVE": 0, "POSITIVE": 1, "NEUTRAL": 2}
        return {
            "label": label,
            "code": code_map[label],
            "decision_margin": margin,
            "scores": {self.classes[i]: scores[i] for i in range(len(self.classes))},
            "model_version": self.version,
            "model_sha256": self.artifact_sha256,
            "inference_source": "PYTHON_API",
        }


def tokenize_v2(raw_text: str) -> List[str]:
    normalized = unicodedata.normalize("NFKC", raw_text).lower()
    normalized = URL_PATTERN.sub(" url ", normalized)
    normalized = HTML_PATTERN.sub(" ", normalized)
    normalized = POSITIVE_EMOJI_PATTERN.sub(" emopos ", normalized)
    normalized = NEGATIVE_EMOJI_PATTERN.sub(" emoneg ", normalized)
    tokens: List[str] = []
    for raw_token in WORD_PATTERN.findall(normalized):
        token = REPEATED_LETTER_PATTERN.sub(r"\1\1", raw_token)
        tokens.append(TOKEN_NORMALIZATION_V2.get(token, token))
    return tokens


def _add_term(vocabulary: Mapping[str, int], term: str, counts: Dict[int, int]) -> None:
    index = vocabulary.get(term)
    if index is not None:
        counts[index] = counts.get(index, 0) + 1


def default_model_path() -> Path:
    # ml_service/app/sentiment_v2_json.py -> repository/project root
    project_root = Path(__file__).resolve().parents[2]
    return project_root / "src" / "main" / "resources" / "models" / "sentiment_svm_v2_candidate.json.gz"


def load_configured_model() -> SentimentV2JsonModel:
    configured = os.getenv("SENTIMENT_V2_JSON_MODEL_PATH")
    return SentimentV2JsonModel.load(configured or default_model_path())
