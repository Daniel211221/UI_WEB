"""Benchmark 100 kịch bản hành vi khách hàng thương mại điện tử với mô hình SVM Behavior-v4d.

Chạy thực nghiệm trực tiếp qua REST API http://127.0.0.1:8000/api/predict-behavior.
Dữ liệu được trích xuất từ tập kiểm thử độc lập eligible_prefix_test.csv.
"""
from __future__ import annotations

import json
import urllib.request
import urllib.error
from pathlib import Path
from typing import Any, Dict, List

import numpy as np
import pandas as pd

ROOT_DIR = Path(__file__).resolve().parent.parent.parent
CSV_PATH = ROOT_DIR / "ml/behavior_v4b_data/eligible_prefix_test.csv"
OUTPUT_JSON = Path(__file__).resolve().parent / "benchmark_100_final.json"

BASE_FEATURES = [
    "duration_sec", "event_count", "view_count", "addtocart_count", "unique_items",
    "unique_view_items", "unique_cart_items", "time_to_first_cart_sec",
    "views_after_first_cart", "time_since_first_cart_sec", "last_event_is_cart",
    "mean_gap_sec", "max_gap_sec", "weekend", "is_returning", "cart_event_ratio",
    "cart_repeat_count",
]


def run_benchmark(api_url: str = "http://127.0.0.1:8000/api/predict-behavior") -> Dict[str, Any]:
    print(f"=== BẮT ĐẦU BENCHMARK 100 PHIÊN HÀNH VI VỚI API {api_url} ===")
    if not CSV_PATH.exists():
        raise FileNotFoundError(f"Không tìm thấy file dữ liệu tại {CSV_PATH}")

    df = pd.read_csv(CSV_PATH)

    # Chọn 100 phiên cân bằng với seed cố định: 34 BROWSING, 33 CART_NO_PURCHASE, 33 PURCHASE
    rng = np.random.default_rng(42)
    b_idx = rng.choice(df[df['label'] == 'BROWSING'].index, size=34, replace=False)
    c_idx = rng.choice(df[df['label'] == 'CART_NO_PURCHASE'].index, size=33, replace=False)
    p_idx = rng.choice(df[df['label'] == 'PURCHASE'].index, size=33, replace=False)

    sample_indices = np.concatenate([b_idx, c_idx, p_idx])
    sample_df = df.loc[sample_indices].copy()

    test_cases = []
    classes = ["BROWSING", "CART_NO_PURCHASE", "PURCHASE"]
    cm = {act: {p: 0 for p in classes} for act in classes}

    for _, row in sample_df.iterrows():
        actual = str(row['label'])
        features = {k: float(row[k]) for k in BASE_FEATURES}
        payload = json.dumps({"features": features}).encode('utf-8')
        req = urllib.request.Request(api_url, data=payload, headers={"Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=3) as resp:
                data = json.loads(resp.read().decode('utf-8'))
                pred = data.get('label', 'UNKNOWN')
                dvals = data.get('decision_values', [0.0, 0.0, 0.0])
        except Exception as e:
            pred = 'ERROR'
            dvals = [0.0, 0.0, 0.0]

        sorted_d = np.sort(dvals)
        margin = float(sorted_d[-1] - sorted_d[-2]) if len(sorted_d) >= 2 else 0.0

        dur = features['duration_sec']
        evts = int(features['event_count'])
        cart = int(features['addtocart_count'])
        views_after = int(features['views_after_first_cart'])
        last_cart = int(features['last_event_is_cart'])
        repeat = int(features['cart_repeat_count'])

        if cart == 0:
            if evts <= 2:
                desc = f"Bouncer: Lướt xem {evts} trang ({dur:.0f}s) rồi thoát ngay"
            elif evts <= 5:
                desc = f"Window shopping: Xem {evts} sản phẩm ({dur:.0f}s), không giỏ"
            else:
                desc = f"Nghiên cứu sâu: Lướt liên tục {evts} sản phẩm ({dur:.0f}s)"
        else:
            if last_cart == 1 and views_after == 0:
                if repeat > 0:
                    desc = f"Mua hàng quyết đoán: Thêm {cart} món (lặp {repeat}), chốt giỏ ({dur:.0f}s)"
                else:
                    desc = f"Thêm giỏ kết thúc phiên: {evts} sự kiện, chốt giỏ ở giây {dur:.0f}"
            elif views_after > 0:
                desc = f"Do dự xem thêm: Thêm giỏ xong xem thêm {views_after} món khác ({dur:.0f}s)"
            else:
                desc = f"Tương tác giỏ hàng: {evts} sự kiện, {cart} lần thêm giỏ trong {dur:.0f}s"

        # Phân tầng độ khó (1-4)
        if cart == 0 and evts <= 3:
            tier = 1
        elif last_cart == 1 and repeat > 0 and views_after == 0:
            tier = 1
        elif views_after >= 3 and dur > 300:
            tier = 1
        elif actual == 'PURCHASE' and last_cart == 0:
            tier = 4
        elif actual == 'CART_NO_PURCHASE' and repeat > 1:
            tier = 4
        elif evts <= 2 and cart > 0:
            tier = 3
        elif margin < 1.05:
            tier = 3
        else:
            tier = 2

        is_correct = (pred == actual)
        if actual in cm and pred in cm[actual]:
            cm[actual][pred] += 1

        test_cases.append({
            "id": len(test_cases) + 1,
            "visitorid": int(row['visitorid']),
            "actual": actual,
            "predicted": pred,
            "correct": is_correct,
            "tier": tier,
            "margin": round(margin, 4),
            "desc": desc,
            "decision_values": [round(x, 4) for x in dvals],
            "features": features
        })

    total = len(test_cases)
    correct = sum(1 for c in test_cases if c['correct'])
    accuracy = (correct / total) * 100.0

    tier_stats = {}
    for t in [1, 2, 3, 4]:
        sub = [c for c in test_cases if c['tier'] == t]
        c_sub = sum(1 for c in sub if c['correct'])
        tier_stats[t] = {
            "total": len(sub),
            "correct": c_sub,
            "accuracy": round((c_sub / len(sub)) * 100.0, 2) if len(sub) > 0 else 0.0
        }

    metrics = {}
    for c in classes:
        tp = cm[c][c]
        fp = sum(cm[other][c] for other in classes if other != c)
        fn = sum(cm[c][other] for other in classes if other != c)
        p = (tp / (tp + fp)) * 100.0 if (tp + fp) > 0 else 0.0
        r = (tp / (tp + fn)) * 100.0 if (tp + fn) > 0 else 0.0
        f1 = (2 * p * r / (p + r)) if (p + r) > 0 else 0.0
        metrics[c] = {"precision": round(p, 2), "recall": round(r, 2), "f1": round(f1, 2), "support": sum(cm[c].values())}

    output_summary = {
        "total": total,
        "correct": correct,
        "accuracy": round(accuracy, 2),
        "tier_stats": tier_stats,
        "confusion_matrix": cm,
        "metrics_per_class": metrics,
        "test_cases": test_cases
    }

    with open(OUTPUT_JSON, "w", encoding="utf-8") as f:
        json.dump(output_summary, f, ensure_ascii=False, indent=2)

    return output_summary


if __name__ == "__main__":
    summary = run_benchmark()
    print("\n" + "=" * 65)
    print(f"KẾT QUẢ TỔNG QUAN: {summary['correct']}/{summary['total']} ({summary['accuracy']}%)")
    print("=" * 65)
    print("\n--- PHÂN TẦNG ĐỘ KHÓ (DIFFICULTY TIERS) ---")
    for t, st in summary["tier_stats"].items():
        print(f"  Cấp độ {t}: {st['correct']}/{st['total']} ({st['accuracy']}%)")

    print("\n--- MA TRẬN NHẦM LẪN (CONFUSION MATRIX) ---")
    classes = ["BROWSING", "CART_NO_PURCHASE", "PURCHASE"]
    print(f"{'Thực tế / Dự đoán':<18} | {'BROWSING':<10} | {'CART_NO_PURCHASE':<16} | {'PURCHASE':<10}")
    print("-" * 65)
    for act in classes:
        cm = summary["confusion_matrix"]
        print(f"{act:<18} | {cm[act]['BROWSING']:<10} | {cm[act]['CART_NO_PURCHASE']:<16} | {cm[act]['PURCHASE']:<10}")

    print("\n--- METRICS CHI TIẾT TỪNG LỚP ---")
    for c, m in summary["metrics_per_class"].items():
        print(f"{c:<18}: Precision={m['precision']}% | Recall={m['recall']}% | F1={m['f1']}% | Support={m['support']}")
