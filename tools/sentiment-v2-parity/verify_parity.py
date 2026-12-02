from __future__ import annotations

"""Differential smoke test between the Python API port and Java V2 scoring logic.

Uses only synthetic phrases; it does not contain customer review text or training data.
Requires JDK 21 (javac/java) and the project's Python API dependencies.
"""

import base64
import gzip
import hashlib
import json
import math
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parents[2]
MODEL_PATH = PROJECT_ROOT / "src/main/resources/models/sentiment_svm_v2_candidate.json.gz"
JAVA_SOURCE = Path(__file__).with_name("JavaSentimentV2Reference.java")

sys.path.insert(0, str(PROJECT_ROOT))
from ml_service.app.sentiment_v2_json import load_configured_model


def synthetic_cases() -> list[str]:
    cases = [
        "Sản phẩm rất tốt, pin trâu, giao hàng nhanh",
        "Máy lỗi liên tục, nhân viên không hỗ trợ, quá thất vọng",
        "Sản phẩm dùng tạm được, không có gì đặc biệt",
        "Màn hình OLED 2.8K, tần số quét 90Hz.",
        "quạt êm, con chơi game buổi tối ko ồn",
        "Mik thik sp này, dùng ok lắm",
        "Máy không nóng, pin không tụt nhanh",
        "Máy nóng, quạt ồn, hiệu năng kém",
        "https://example.com máy tốt 👍",
        "<b>Máy rất tệ</b> 😡",
        "Tốt đẹpppp nhưng giá hơi cao",
        "Không rõ chất lượng thế nào",
        "Sản phẩm, bảo hành và nhân viên đều ổn",
        "Laptop chạy mượt khi mở nhiều tab",
        "Pin dùng được khoảng 5 tiếng",
    ]
    fragments = [
        "pin trâu", "máy nóng", "quạt êm", "màn hình đẹp", "giao hàng nhanh",
        "giá hợp lý", "không ổn", "dùng tạm", "lỗi liên tục", "bàn phím tốt",
        "âm thanh rõ", "sản phẩm mới", "bảo hành tốt", "ko tốt", "sp này dc",
        "bthg thôi", "đẹp quá", "rất thất vọng", "không có gì đặc biệt", "ổn định",
    ]
    for i in range(185):
        a = fragments[(i * 7) % len(fragments)]
        b = fragments[(i * 11 + 3) % len(fragments)]
        c = fragments[(i * 13 + 5) % len(fragments)]
        emoji = "👍" if i % 3 == 0 else ("😡" if i % 3 == 1 else "")
        cases.append(f"{a}, {b}; {c} {emoji}".strip())
    return cases


def main() -> int:
    if not MODEL_PATH.is_file():
        raise FileNotFoundError(MODEL_PATH)
    digest = hashlib.sha256(MODEL_PATH.read_bytes()).hexdigest()
    expected = "8704eac1371191e83869d0e9f2f69ab8a8c26f0a0abddd9bcdf91fc3e26ad312"
    if digest != expected:
        raise RuntimeError(f"Sentiment V2 artifact hash mismatch: {digest}")

    with gzip.open(MODEL_PATH, "rt", encoding="utf-8") as stream:
        raw = json.load(stream)
    cases = synthetic_cases()

    with tempfile.TemporaryDirectory(prefix="sentiment-v2-parity-") as temp_name:
        temp = Path(temp_name)
        meta_path = temp / "meta.properties"
        meta_path.write_text(
            "classes=" + ",".join(raw["classes"]) + "\n"
            + "wordNgramMax=" + str(raw["wordNgramMax"]) + "\n"
            + "intercept=" + ",".join(map(str, raw["intercept"])) + "\n"
            + "offsets=" + ",".join(map(str, raw.get("decisionOffsets", [0, 0, 0]))) + "\n"
            + "vocabSize=" + str(len(raw["vocabulary"])) + "\n",
            encoding="utf-8",
        )
        with (temp / "vocab.tsv").open("w", encoding="utf-8") as stream:
            for term, index in sorted(raw["vocabulary"].items(), key=lambda pair: pair[1]):
                stream.write(f"{index}\t{term}\n")
        with (temp / "idf.bin").open("wb") as stream:
            for value in raw["idf"]:
                stream.write(struct.pack(">d", float(value)))
        with (temp / "weights.bin").open("wb") as stream:
            for row in raw["weights"]:
                for value in row:
                    stream.write(struct.pack(">d", float(value)))
        inputs = temp / "inputs.txt"
        inputs.write_text(
            "".join(base64.b64encode(text.encode("utf-8")).decode("ascii") + "\n" for text in cases),
            encoding="utf-8",
        )

        subprocess.run(["javac", "-encoding", "UTF-8", "-d", str(temp), str(JAVA_SOURCE)], check=True)
        java = subprocess.run(
            ["java", "-cp", str(temp), "JavaSentimentV2Reference", str(temp), str(inputs)],
            check=True,
            capture_output=True,
            text=True,
            encoding="utf-8",
        )
        java_rows = [line.split("\t") for line in java.stdout.splitlines()]
        py_model = load_configured_model()
        max_error = 0.0
        mismatch_count = 0
        for text, row in zip(cases, java_rows):
            java_label, java_margin = row
            prediction = py_model.predict(text)
            if prediction is None:
                if java_label != "NONE":
                    mismatch_count += 1
                continue
            error = abs(float(java_margin) - float(prediction["decision_margin"]))
            max_error = max(max_error, error)
            if java_label != prediction["label"] or error > 1e-10:
                mismatch_count += 1

    print(f"cases={len(cases)} mismatch_count={mismatch_count} max_margin_abs_error={max_error:.12g}")
    return 0 if mismatch_count == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
