# Hướng Dẫn Vận Hành & Benchmark ML Service (FastAPI)

> **Dự án:** Nghiên cứu khoa học sinh viên DTSV/025-25  
> **Module:** `ml_service` — Python REST API phục vụ suy luận hai mô hình SVM (Sentiment V1 & Behavior V4D).

---

## 1. Yêu Cầu Môi Trường & Cài Đặt

* Python 3.10
* Virtual environment (`.venv`) tại thư mục gốc `UI_WEB`

Tại thư mục `UI_WEB`:
```powershell
# Kích hoạt virtualenv
.\.venv\Scripts\Activate.ps1

# Cài đặt toàn bộ thư viện đã ghim cứng
pip install -r ml_service/requirements.txt
```

---

## 2. Khởi Động Dịch Vụ API

Di chuyển vào thư mục `ml_service/` và khởi chạy Uvicorn:

```powershell
cd ml_service
uvicorn app.main:app --host 127.0.0.1 --port 8000
```

> [!NOTE]
> Mặc định service chỉ lắng nghe tại `127.0.0.1:8000` và tắt `--reload` theo đúng nguyên tắc bảo mật.
> Tài liệu tương tác Swagger UI có sẵn tại: `http://127.0.0.1:8000/docs`.

### Biến Môi Trường Tùy Chọn

| Biến | Mặc định | Ý nghĩa |
|---|---|---|
| `SENTIMENT_MODEL_PATH` | `models/sentiment-v1.pkl` | Đường dẫn file gói mô hình cảm xúc |
| `BEHAVIOR_MODEL_PATH` | `models/behavior-v4d.pkl` | Đường dẫn file gói mô hình hành vi |

---

## 3. Giao Kèo API (API Contracts) & Ví Dụ Gọi `curl`

### 3.1. `GET /health` — Kiểm tra sức khỏe dịch vụ
```bash
curl -X GET http://127.0.0.1:8000/health
```
**Response (200 OK):**
```json
{
  "status": "ok",
  "models": {
    "sentiment": {
      "version": "svm-uit-visfd-1.0.0",
      "created_at": "2026-11-20T06:52:13.811191+00:00"
    },
    "behavior": {
      "version": "behavior-svm-prefix-v4d-candidate",
      "created_at": "2026-11-20T06:52:15.403209+00:00"
    }
  }
}
```

---

### 3.2. `POST /api/classify-review` — Phân loại cảm xúc review
```bash
curl -X POST http://127.0.0.1:8000/api/classify-review \
  -H "Content-Type: application/json" \
  -d '{"text": "Laptop ASUS chạy rất mượt, pin trâu, bàn phím gõ êm ❤️"}'
```
**Response (200 OK):**
```json
{
  "label": "POSITIVE",
  "code": 1,
  "decision_margin": 2.145892,
  "scores": {
    "NEGATIVE": -1.240511,
    "NEUTRAL": -0.905381,
    "POSITIVE": 0.655212
  },
  "model_version": "svm-uit-visfd-1.0.0"
}
```
* **Mã nhãn số:** `1` = POSITIVE, `0` = NEGATIVE, `2` = NEUTRAL.
* Độ dài tối đa 2.000 ký tự. Văn bản rỗng $\rightarrow$ `422 Unprocessable Entity`.

---

### 3.3. `POST /api/predict-behavior` — Dự đoán hành vi người dùng trong phiên
```bash
curl -X POST http://127.0.0.1:8000/api/predict-behavior \
  -H "Content-Type: application/json" \
  -d '{
    "features": {
      "duration_sec": 150.0,
      "event_count": 5.0,
      "view_count": 4.0,
      "addtocart_count": 1.0,
      "unique_items": 3.0,
      "unique_view_items": 3.0,
      "unique_cart_items": 1.0,
      "time_to_first_cart_sec": 45.0,
      "views_after_first_cart": 1.0,
      "time_since_first_cart_sec": 105.0,
      "last_event_is_cart": 0.0,
      "mean_gap_sec": 30.0,
      "max_gap_sec": 60.0,
      "weekend": 0.0,
      "is_returning": 1.0,
      "cart_event_ratio": 0.2,
      "cart_repeat_count": 0.0
    }
  }'
```
**Response (200 OK):**
```json
{
  "label": "CART_NO_PURCHASE",
  "model_version": "behavior-svm-prefix-v4d-candidate",
  "scores": null,
  "votes": null,
  "decision_values": [-0.642105, 0.412093, -0.125881]
}
```
* **Nhãn đầu ra (3 lớp):** `BROWSING`, `CART_NO_PURCHASE`, `PURCHASE`.
* Chấp nhận trường dư thừa. Thiếu trường bắt buộc $\rightarrow$ `422` kèm danh sách thiếu.

---

## 4. Chạy Kiểm Thử Tự Động (Pytest)

Tại thư mục `UI_WEB`:
```powershell
python -m pytest ml_service/tests -v
```
Kết quả kiểm thử 10/10 test đạt (100% PASS), bao gồm:
1. Giao kèo định dạng trường & kiểu dữ liệu của 3 endpoint.
2. Xử lý lỗi ca biên: text rỗng/quá dài, thiếu feature, NaN, số đếm âm.
3. **Parity cảm xúc:** Khớp 100% nhãn và sai số margin $< 10^{-6}$ trên 303 câu so sánh với Java.
4. **Parity hành vi:** Khớp 50/50 checkpoint so sánh với Java.

---

## 5. Quy Trình Thay Đổi / Nâng Cấp Mô Hình (Không Cần Sửa Code API)

Việc huấn luyện và cải thiện mô hình do thành viên khác phụ trách (dữ liệu dự án gốc). Thành viên đó bàn giao **hai file `.pkl` (joblib)**; mỗi file là một `dict` có hai khóa:
* `pipeline`: pipeline scikit-learn đã huấn luyện (cảm xúc: TF-IDF + bộ phân loại tuyến tính; hành vi: `StandardScaler` + `SVC`).
* `meta`: thông tin đi kèm. Bắt buộc: `task_type` (`sentiment_classification` hoặc `behavior_prediction`, API từ chối nếu sai), `version` (hiện ở `/health` và được Java ghi vào DB). Cảm xúc cần thêm `label_codes`; hành vi cần `required_features`. Nên có `sklearn_version`.

**Điều kiện để thay mà không sửa mã:** huấn luyện cùng phiên bản thư viện đã ghim trong `requirements.txt` (scikit-learn 1.7.2, numpy 2.2.6; API hiện không cảnh báo khi lệch phiên bản), giữ nguyên ba nhãn đầu ra, và không đổi tập đặc trưng/cách tiền xử lý. Nếu đổi tiền xử lý (ví dụ tách từ bằng PyVi) thì bước đó phải nằm trong `pipeline` hoặc phải sửa `app/predictors.py`; nếu đổi tập 17 đặc trưng hành vi thì phải sửa cả `predictors.py` và `MlServiceClient.java`.

Các bước:
1. **Sao lưu** hai file `.pkl` cũ (để rollback).
2. **Chép file mới** vào `ml_service/models/` (ghi đè `sentiment-v1.pkl`, `behavior-v4d.pkl`, hoặc dùng tên mới và đặt `$env:SENTIMENT_MODEL_PATH` / `$env:BEHAVIOR_MODEL_PATH`).
3. **Khởi động lại uvicorn**, kiểm tra `GET /health` hiện đúng `version` mới.
4. **Kiểm định lại:**
   * `pytest`: bộ `tests/parity_cases.json` (303 câu) và checkpoint hành vi được sinh từ mô hình cũ, nên sẽ báo lệch với mô hình mới; phải sinh lại hoặc xác nhận lệch là do mô hình thay đổi.
   * Chạy lại luồng gửi review và theo dõi hành vi trên web; chạy lại benchmark mục 6.
   * Đo Accuracy/F1 trên tập Test do thành viên huấn luyện cung cấp, so với baseline (`ml/data/baseline/BASELINE.md`), rồi ghi vào hồ sơ.
5. **Mô hình dự phòng trong Java:** khi API tắt, web dùng `src/main/resources/models/*.json.gz` (vẫn là mô hình cũ). Hoặc xuất lại hai file này từ mô hình mới, hoặc ghi rõ trong báo cáo rằng dự phòng là mô hình cũ. Các dòng đã lưu trong DB mang `model_version` cũ.
6. **Rollback:** nếu mô hình mới có vấn đề, trả lại hai file `.pkl` cũ (hoặc xóa biến môi trường) và khởi động lại API.

---

## 6. Số Liệu Đo Lường Thực Tế (Benchmark 1.000 Lượt Gọi HTTP Thật)

Đo lường ngày 20/11/2026 trên máy cục bộ Windows 11, gửi 1.000 request HTTP thực tế xen kẽ (500 reviews và 500 behaviors):

| Chỉ số đo | Kết quả đo thực tế | Tiêu chuẩn nghiệm thu đề tài | Đánh giá |
|---|:---:|:---:|:---:|
| **Tổng số lượt gọi** | 1.000 requests | 1.000 requests | Đạt |
| **Tỷ lệ lỗi (Error rate)** | **0.00%** (0 lỗi) | 0% | **XUẤT SẮC** |
| **Thời gian phản hồi P95** | **15.13 ms** | **< 1.000 ms** (1 giây) | **Nhanh gấp 66 lần chuẩn** |
| **Thời gian phản hồi trung bình** | **6.82 ms** | < 100 ms | Rất nhanh |
| **Thời gian phản hồi P50** | **5.90 ms** | - | Ổn định |
| **Thời gian phản hồi P99** | **23.89 ms** | - | Không bị nghẽn |
| **Throughput (Thông lượng)** | **146.47 req/s** | - | Phục vụ tốt |
| **Mức chiếm dụng RAM** | ~35 MB ổn định | Không rò rỉ bộ nhớ | Đạt |

> **Kết luận:** Dịch vụ API đáp ứng hoàn hảo tiêu chí nghiệm thu thời gian phản hồi $< 1$ giây theo Bảng nghiệm thu Phần II của Thuyết minh đề tài NCKH.
