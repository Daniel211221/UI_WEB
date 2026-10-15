"""Offline structural/parity audit for the exported Behavior SVM v4c artifact.

Uses Python's standard library only. This reconstructs the exported LIBSVM
one-vs-one vote calculation over the 50 checked checkpoints; it is not a
replacement for compiling and running the Java/JUnit test suite.
"""
from __future__ import annotations

import argparse
import gzip
import json
import math
import re
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_MODEL = ROOT / "src/main/resources/models/behavior_svm_prefix_v4c.json.gz"
DEFAULT_METRICS = ROOT / "ml/behavior_svm_prefix_v4c_metrics.json"
DEFAULT_CASES = ROOT / "src/test/resources/behavior_svm_v4c_parity_cases.json"
DEFAULT_FEATURES_JAVA = ROOT / "src/main/java/model/BehaviorFeatures.java"
DEFAULT_SERVICE_JAVA = ROOT / "src/main/java/service/BehaviorPredictionService.java"


def load_json_gz(path: Path) -> dict[str, Any]:
    with gzip.open(path, "rt", encoding="utf-8") as stream:
        result = json.load(stream)
    if not isinstance(result, dict):
        raise ValueError(f"Expected a JSON object in {path}")
    return result


def read_java_feature_order(path: Path) -> list[str]:
    source = path.read_text(encoding="utf-8")
    match = re.search(r"FEATURE_ORDER\s*=\s*List\.of\((.*?)\);", source, re.S)
    if match is None:
        raise ValueError(f"Could not find FEATURE_ORDER in {path}")
    return re.findall(r'"([a-z0-9_]+)"', match.group(1))


def predict_exported_svm(raw_features: list[float], model: dict[str, Any]) -> str:
    means = model["scaler_mean"]
    scales = model["scaler_scale"]
    standardized = [(float(value) - mean) / scale
                    for value, mean, scale in zip(raw_features, means, scales)]

    vectors = model["support_vectors"]
    gamma = float(model["gamma"])
    kernel_values: list[float] = []
    for support_vector in vectors:
        squared_distance = sum(
            (value - float(support_value)) ** 2
            for value, support_value in zip(standardized, support_vector)
        )
        kernel_values.append(math.exp(-gamma * squared_distance))

    support_counts = model["n_support"]
    starts: list[int] = []
    total = 0
    for count in support_counts:
        starts.append(total)
        total += int(count)

    classes = model["classes"]
    dual_coef = model["dual_coef"]
    intercepts = model["intercept"]
    votes = [0] * len(classes)
    pair = 0

    # Same one-vs-one coefficient layout and vote rule as the Java service.
    for i in range(len(classes)):
        for j in range(i + 1, len(classes)):
            start_i, start_j = starts[i], starts[j]
            count_i, count_j = int(support_counts[i]), int(support_counts[j])
            decision = sum(
                float(dual_coef[j - 1][start_i + k]) * kernel_values[start_i + k]
                for k in range(count_i)
            )
            decision += sum(
                float(dual_coef[i][start_j + k]) * kernel_values[start_j + k]
                for k in range(count_j)
            )
            decision += float(intercepts[pair])
            if decision > 0.0:
                votes[i] += 1
            else:
                votes[j] += 1
            pair += 1

    best_class = 0
    for index in range(1, len(votes)):
        if votes[index] > votes[best_class]:
            best_class = index
    return str(classes[best_class])


def verify(args: argparse.Namespace) -> None:
    model = load_json_gz(args.model)
    metrics = json.loads(args.metrics.read_text(encoding="utf-8"))
    cases = json.loads(args.cases.read_text(encoding="utf-8"))
    java_features = read_java_feature_order(args.java_features)
    service_source = args.java_service.read_text(encoding="utf-8")

    assert model["model_version"] == "behavior-svm-prefix-v4c-candidate"
    assert model["model_version"] == metrics["model_version"]
    assert java_features == model["feature_order"] == metrics["features"]
    assert len(java_features) == 27
    assert "/models/behavior_svm_prefix_v4c.json.gz" in service_source
    assert len(model["scaler_mean"]) == len(model["scaler_scale"]) == len(java_features)
    assert len(model["support_vectors"]) == sum(model["n_support"])
    assert all(len(vector) == len(java_features) for vector in model["support_vectors"])
    assert len(model["dual_coef"]) == len(model["classes"]) - 1
    assert all(len(row) == len(model["support_vectors"]) for row in model["dual_coef"])
    expected_pair_count = len(model["classes"]) * (len(model["classes"]) - 1) // 2
    assert len(model["intercept"]) == expected_pair_count
    assert len(cases) >= 40

    mismatches = []
    for case in cases:
        if len(case["features"]) != len(java_features):
            raise AssertionError(f"case {case.get('case_id')} has wrong feature count")
        predicted = predict_exported_svm(case["features"], model)
        if predicted != case["expected_label"]:
            mismatches.append((case.get("case_id"), predicted, case["expected_label"]))
    assert not mismatches, f"Prediction mismatches: {mismatches[:5]}"

    for split in ("validation", "test"):
        stats = metrics[split]
        matrix = stats["confusion_matrix"]
        total = sum(sum(row) for row in matrix)
        accuracy = sum(matrix[i][i] for i in range(len(matrix))) / total
        assert abs(accuracy - float(stats["accuracy"])) < 1e-12

    print(f"Model: {model['model_version']}")
    print(f"Java/model feature order: MATCH ({len(java_features)} features)")
    print(f"Support vectors: {len(model['support_vectors'])}; dimensions: {len(java_features)}")
    print(f"Checkpoint predictions: PASS ({len(cases)}/{len(cases)} matched)")
    for split in ("validation", "test"):
        stats = metrics[split]
        print(
            f"{split}: accuracy={stats['accuracy'] * 100:.2f}%, "
            f"macro-F1={stats['macro_f1'] * 100:.2f}%, "
            f"CART_NO_PURCHASE-F1={stats['cart_no_purchase_f1'] * 100:.2f}%, "
            f"PURCHASE-recall={stats['purchase_recall'] * 100:.2f}%"
        )
    print("Metrics/confusion-matrix accuracy: MATCH")
    print("Note: this is a Python reconstruction of the Java vote calculation, not a Maven/JUnit run.")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--model", type=Path, default=DEFAULT_MODEL)
    parser.add_argument("--metrics", type=Path, default=DEFAULT_METRICS)
    parser.add_argument("--cases", type=Path, default=DEFAULT_CASES)
    parser.add_argument("--java-features", type=Path, default=DEFAULT_FEATURES_JAVA)
    parser.add_argument("--java-service", type=Path, default=DEFAULT_SERVICE_JAVA)
    verify(parser.parse_args())


if __name__ == "__main__":
    main()
