#!/usr/bin/env python3
"""Huấn luyện Linear SVM tiếng Việt và xuất model để Java suy luận trực tiếp."""

from __future__ import annotations

import argparse
import csv
import gzip
import io
import json
import re
import unicodedata
import urllib.request
import zipfile
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path

import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix, f1_score
from sklearn.svm import LinearSVC


ROOT = Path(__file__).resolve().parents[1]
DATASET_URL = "https://raw.githubusercontent.com/LuongPhan/UIT-ViSFD/main/UIT-ViSFD.zip"
DEFAULT_DATASET = ROOT / "ml" / "data" / "UIT-ViSFD.zip"
DEFAULT_MODEL = ROOT / "src" / "main" / "resources" / "models" / "sentiment_svm_v1.json.gz"
DEFAULT_REPORT = ROOT / "ml" / "model_metrics.md"
DEFAULT_METRICS_JSON = ROOT / "ml" / "model_metrics.json"
DEFAULT_PROJECT_SQL = ROOT / "abc.sql"
MODEL_VERSION = "svm-uit-visfd-1.0.0"
LABELS = ("NEGATIVE", "NEUTRAL", "POSITIVE")

LABEL_PATTERN = re.compile(r"\{([^{}]+)\}")
URL_PATTERN = re.compile(r"https?://\S+|www\.\S+", re.IGNORECASE)
HTML_PATTERN = re.compile(r"<[^>]+>")
POSITIVE_EMOJI = re.compile(r"[😍🥰😊😁👍❤💯👌]")
NEGATIVE_EMOJI = re.compile(r"[😡🤬😞😢😭👎💔]")
TOKEN_PATTERN = re.compile(r"(?u)\b\w+\b")
REPEATED_LETTER = re.compile(r"([^\W\d_])\1{2,}", re.UNICODE)

TOKEN_NORMALIZATION = {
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


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dataset-zip", type=Path, default=DEFAULT_DATASET)
    parser.add_argument("--model-output", type=Path, default=DEFAULT_MODEL)
    parser.add_argument("--report-output", type=Path, default=DEFAULT_REPORT)
    parser.add_argument("--metrics-json", type=Path, default=DEFAULT_METRICS_JSON)
    parser.add_argument(
        "--project-sql",
        type=Path,
        default=DEFAULT_PROJECT_SQL,
        help="SQL seed của project để thích nghi miền bằng nhãn yếu từ số sao.",
    )
    parser.add_argument(
        "--no-project-adaptation",
        action="store_true",
        help="Không bổ sung feedback seed của project vào tập huấn luyện cuối.",
    )
    parser.add_argument(
        "--no-download",
        action="store_true",
        help="Không tự tải UIT-ViSFD nếu file dataset chưa tồn tại.",
    )
    return parser.parse_args()


def ensure_dataset(path: Path, allow_download: bool) -> None:
    if path.exists():
        return
    if not allow_download:
        raise FileNotFoundError(f"Không tìm thấy dataset: {path}")
    path.parent.mkdir(parents=True, exist_ok=True)
    print(f"Đang tải UIT-ViSFD từ {DATASET_URL}")
    urllib.request.urlretrieve(DATASET_URL, path)


def extract_overall_label(raw_label: str) -> str | None:
    """
    Ưu tiên nhãn GENERAL. Nếu không có GENERAL, chỉ nhận bình luận mà tất cả
    khía cạnh có cùng cực tính. Bình luận đa cảm xúc bị loại để tránh gán nhãn sai.
    """
    labels = LABEL_PATTERN.findall(raw_label or "")
    general = [item.split("#", 1)[1].upper() for item in labels if item.startswith("GENERAL#")]
    polarities = [item.split("#", 1)[1].upper() for item in labels if "#" in item]

    if general:
        candidate = general[0]
    elif polarities and len(set(polarities)) == 1:
        candidate = polarities[0]
    else:
        return None
    return candidate if candidate in LABELS else None


def load_split(archive: zipfile.ZipFile, filename: str) -> tuple[list[str], list[str]]:
    comments: list[str] = []
    labels: list[str] = []
    with archive.open(filename) as raw:
        with io.TextIOWrapper(raw, encoding="utf-8-sig", newline="") as text_stream:
            for row in csv.DictReader(text_stream):
                label = extract_overall_label(row.get("label", ""))
                comment = (row.get("comment") or "").strip()
                if label and comment:
                    comments.append(comment)
                    labels.append(label)
    return comments, labels


def load_project_feedback_sql(path: Path) -> tuple[list[str], list[str]]:
    """
    Đọc feedback seed trong abc.sql. Rating chỉ tạo nhãn yếu và tuyệt đối không
    được đưa vào vector đặc trưng của SVM.
    """
    if not path.exists():
        return [], []

    sql_text = path.read_text(encoding="utf-16")
    pattern = re.compile(
        r"INSERT \[dbo\]\.\[Feedback\].*?VALUES "
        r"\(\d+, \d+, \d+, (\d+), N'((?:''|[^'])*)'",
        re.MULTILINE,
    )
    seen_comments: set[str] = set()
    comments: list[str] = []
    labels: list[str] = []
    for rating_text, escaped_comment in pattern.findall(sql_text):
        comment = escaped_comment.replace("''", "'").strip()
        if not comment or comment in seen_comments:
            continue
        seen_comments.add(comment)
        rating = int(rating_text)
        label = "NEGATIVE" if rating <= 2 else ("NEUTRAL" if rating == 3 else "POSITIVE")
        comments.append(comment)
        labels.append(label)
    return comments, labels


def tokenize(raw_text: str) -> list[str]:
    """Phải được giữ đồng bộ với service.SentimentService.tokenize()."""
    normalized = unicodedata.normalize("NFKC", str(raw_text)).lower()
    normalized = URL_PATTERN.sub(" url ", normalized)
    normalized = HTML_PATTERN.sub(" ", normalized)
    normalized = POSITIVE_EMOJI.sub(" emopos ", normalized)
    normalized = NEGATIVE_EMOJI.sub(" emoneg ", normalized)

    result: list[str] = []
    for token in TOKEN_PATTERN.findall(normalized):
        token = REPEATED_LETTER.sub(r"\1\1", token)
        result.append(TOKEN_NORMALIZATION.get(token, token))
    return result


def make_vectorizer() -> TfidfVectorizer:
    return TfidfVectorizer(
        analyzer="word",
        tokenizer=tokenize,
        preprocessor=None,
        token_pattern=None,
        lowercase=False,
        ngram_range=(1, 2),
        min_df=2,
        max_df=0.98,
        max_features=40_000,
        sublinear_tf=True,
        norm="l2",
        dtype=np.float64,
    )


def balanced_weights(labels: list[str], neutral_multiplier: float) -> dict[str, float]:
    counts = Counter(labels)
    total = len(labels)
    weights = {label: total / (len(LABELS) * counts[label]) for label in LABELS}
    weights["NEUTRAL"] *= neutral_multiplier
    return weights


def train_classifier(features, labels: list[str], c_value: float, neutral_multiplier: float) -> LinearSVC:
    classifier = LinearSVC(
        C=c_value,
        class_weight=balanced_weights(labels, neutral_multiplier),
        dual="auto",
        max_iter=20_000,
        random_state=42,
    )
    classifier.fit(features, labels)
    return classifier


def select_hyperparameters(
    train_text: list[str],
    train_label: list[str],
    dev_text: list[str],
    dev_label: list[str],
) -> tuple[float, float, list[dict[str, float]]]:
    vectorizer = make_vectorizer()
    train_features = vectorizer.fit_transform(train_text)
    dev_features = vectorizer.transform(dev_text)

    trials: list[dict[str, float]] = []
    best_score = -1.0
    best_c = 1.0
    best_neutral_multiplier = 1.0

    for c_value in (0.25, 0.5, 1.0, 2.0):
        for neutral_multiplier in (1.0, 1.5):
            classifier = train_classifier(
                train_features, train_label, c_value, neutral_multiplier
            )
            prediction = classifier.predict(dev_features)
            macro_f1 = float(f1_score(dev_label, prediction, average="macro"))
            trials.append(
                {
                    "C": c_value,
                    "neutral_multiplier": neutral_multiplier,
                    "dev_macro_f1": macro_f1,
                }
            )
            if macro_f1 > best_score:
                best_score = macro_f1
                best_c = c_value
                best_neutral_multiplier = neutral_multiplier

    return best_c, best_neutral_multiplier, trials


def export_model(
    output_path: Path,
    vectorizer: TfidfVectorizer,
    classifier: LinearSVC,
    train_count: int,
    test_count: int,
    c_value: float,
    neutral_multiplier: float,
    project_adaptation_count: int,
) -> None:
    vocabulary = {
        term: int(index)
        for term, index in sorted(vectorizer.vocabulary_.items(), key=lambda item: item[1])
    }
    payload = {
        "version": MODEL_VERSION,
        "algorithm": "LinearSVC one-vs-rest",
        "features": "TF-IDF word unigram + bigram",
        "dataset": "UIT-ViSFD",
        "trainedAtUtc": datetime.now(timezone.utc).isoformat(),
        "trainCount": train_count,
        "heldOutTestCount": test_count,
        "C": c_value,
        "neutralWeightMultiplier": neutral_multiplier,
        "projectWeakLabelCount": project_adaptation_count,
        "classes": classifier.classes_.tolist(),
        "vocabulary": vocabulary,
        "idf": np.round(vectorizer.idf_, 10).tolist(),
        "weights": np.round(classifier.coef_, 10).tolist(),
        "intercept": np.round(classifier.intercept_, 10).tolist(),
    }
    encoded = json.dumps(payload, ensure_ascii=False, separators=(",", ":")).encode("utf-8")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("wb") as raw:
        with gzip.GzipFile(fileobj=raw, mode="wb", mtime=0) as compressed:
            compressed.write(encoded)


def write_reports(
    report_path: Path,
    metrics_path: Path,
    split_counts: dict[str, Counter],
    c_value: float,
    neutral_multiplier: float,
    trials: list[dict[str, float]],
    expected: list[str],
    predicted: np.ndarray,
    feature_count: int,
) -> None:
    report = classification_report(
        expected,
        predicted,
        labels=list(LABELS),
        output_dict=True,
        zero_division=0,
    )
    matrix = confusion_matrix(expected, predicted, labels=list(LABELS))
    accuracy = float(accuracy_score(expected, predicted))
    macro_f1 = float(f1_score(expected, predicted, average="macro"))

    metrics = {
        "model_version": MODEL_VERSION,
        "accuracy": accuracy,
        "macro_f1": macro_f1,
        "labels": list(LABELS),
        "confusion_matrix": matrix.tolist(),
        "classification_report": report,
        "feature_count": feature_count,
        "selected_C": c_value,
        "neutral_weight_multiplier": neutral_multiplier,
        "hyperparameter_trials": trials,
        "split_counts": {name: dict(counts) for name, counts in split_counts.items()},
    }

    metrics_path.parent.mkdir(parents=True, exist_ok=True)
    metrics_path.write_text(json.dumps(metrics, ensure_ascii=False, indent=2), encoding="utf-8")

    lines = [
        "# Kết quả mô hình SVM phân tích cảm xúc",
        "",
        f"- Model: `{MODEL_VERSION}`",
        "- Thuật toán: Linear SVM one-vs-rest (`LinearSVC`)",
        "- Đặc trưng: TF-IDF từ đơn + cụm hai từ",
        f"- Số đặc trưng: {feature_count:,}",
        f"- Tham số được chọn trên Dev: `C={c_value}`, hệ số lớp Neutral `{neutral_multiplier}`",
        f"- Accuracy trên Test: **{accuracy:.4f}**",
        f"- Macro F1 trên Test: **{macro_f1:.4f}**",
        "",
        "## Phân bố dữ liệu sử dụng",
        "",
        "| Tập | Negative | Neutral | Positive | Tổng |",
        "|---|---:|---:|---:|---:|",
    ]
    for split_name in ("Train", "Dev", "ProjectWeakTrain", "Test"):
        counts = split_counts[split_name]
        total = sum(counts.values())
        display_name = "Project weak-label" if split_name == "ProjectWeakTrain" else split_name
        lines.append(
            f"| {display_name} | {counts['NEGATIVE']} | {counts['NEUTRAL']} | "
            f"{counts['POSITIVE']} | {total} |"
        )

    lines.extend(
        [
            "",
            "## Chỉ số theo lớp trên tập Test",
            "",
            "| Nhãn | Precision | Recall | F1 | Support |",
            "|---|---:|---:|---:|---:|",
        ]
    )
    for label in LABELS:
        row = report[label]
        lines.append(
            f"| {label} | {row['precision']:.4f} | {row['recall']:.4f} | "
            f"{row['f1-score']:.4f} | {int(row['support'])} |"
        )

    lines.extend(
        [
            "",
            "## Ma trận nhầm lẫn",
            "",
            "Hàng là nhãn thật, cột là nhãn dự đoán theo thứ tự "
            "`NEGATIVE`, `NEUTRAL`, `POSITIVE`.",
            "",
            "| Thật \\ Dự đoán | Negative | Neutral | Positive |",
            "|---|---:|---:|---:|",
        ]
    )
    for label, row in zip(LABELS, matrix.tolist()):
        lines.append(f"| {label} | {row[0]} | {row[1]} | {row[2]} |")

    lines.extend(
        [
            "",
            "## Quy tắc tạo nhãn tổng thể",
            "",
            "UIT-ViSFD là dữ liệu cảm xúc theo khía cạnh. Script ưu tiên nhãn `GENERAL`; "
            "nếu không có `GENERAL`, chỉ giữ bình luận mà mọi khía cạnh có cùng cực tính. "
            "Các bình luận nhiều cực tính bị loại để tránh gán nhãn tổng thể sai.",
            "",
            f"{sum(split_counts['ProjectWeakTrain'].values())} feedback seed duy nhất của project "
            "được bổ sung vào lần huấn luyện cuối bằng "
            "nhãn yếu: 1–2 sao là Negative, 3 sao là Neutral, 4–5 sao là Positive. "
            "Số sao không phải đặc trưng đầu vào và các mẫu này không nằm trong số liệu Test.",
            "",
            "> `decision_margin` được website hiển thị là biên quyết định của SVM, không phải xác suất.",
            "",
            "Nguồn dữ liệu: Luong Luc Phan et al., UIT-ViSFD (2021), "
            "https://github.com/LuongPhan/UIT-ViSFD. Dữ liệu được sử dụng cho bài tập/nghiên cứu.",
            "",
        ]
    )
    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text("\n".join(lines), encoding="utf-8")


def main() -> None:
    args = parse_args()
    ensure_dataset(args.dataset_zip, allow_download=not args.no_download)

    with zipfile.ZipFile(args.dataset_zip) as archive:
        train_text, train_label = load_split(archive, "Train.csv")
        dev_text, dev_label = load_split(archive, "Dev.csv")
        test_text, test_label = load_split(archive, "Test.csv")

    if args.no_project_adaptation:
        project_text, project_label = [], []
    else:
        project_text, project_label = load_project_feedback_sql(args.project_sql)

    split_counts = {
        "Train": Counter(train_label),
        "Dev": Counter(dev_label),
        "Test": Counter(test_label),
        "ProjectWeakTrain": Counter(project_label),
    }
    print("Phân bố nhãn:", split_counts)

    c_value, neutral_multiplier, trials = select_hyperparameters(
        train_text, train_label, dev_text, dev_label
    )
    print(f"Đã chọn C={c_value}, neutral_multiplier={neutral_multiplier}")

    final_train_text = train_text + dev_text + project_text
    final_train_label = train_label + dev_label + project_label
    vectorizer = make_vectorizer()
    train_features = vectorizer.fit_transform(final_train_text)
    test_features = vectorizer.transform(test_text)
    classifier = train_classifier(
        train_features, final_train_label, c_value, neutral_multiplier
    )
    predicted = classifier.predict(test_features)

    export_model(
        args.model_output,
        vectorizer,
        classifier,
        len(final_train_label),
        len(test_label),
        c_value,
        neutral_multiplier,
        len(project_label),
    )
    write_reports(
        args.report_output,
        args.metrics_json,
        split_counts,
        c_value,
        neutral_multiplier,
        trials,
        test_label,
        predicted,
        len(vectorizer.vocabulary_),
    )

    print(f"Đã ghi model: {args.model_output}")
    print(f"Đã ghi báo cáo: {args.report_output}")


if __name__ == "__main__":
    main()
