# Model Card — Behavior SVM K5 RBF (59 feature)

**Model version:** `behavior-svm-k5-rbf-59f-20261123`\
**Vai trò:** mô hình Behavior đang được cấu hình làm inference trong source Java này.\
**Thuật toán:** One-vs-One RBF SVM; pairwise Platt calibration; Wu–Lin–Weng probability coupling.

## 1. Bài toán và thời điểm dự đoán

Mô hình phân loại phiên thành ba lớp:

1. `BROWSING`
2. `CART_NO_PURCHASE`
3. `PURCHASE`

Đầu vào là tối đa **5 event quan sát đầu tiên** thuộc `PRODUCT_VIEW` / `ADD_TO_CART`, dừng trước event `PURCHASE`, cộng với lịch sử của visitor chỉ từ những phiên trước phiên hiện tại. Đây là cùng thời điểm dự đoán K5 mà DAO hiện tại tạo ra; không phải K10 maximum-available-prefix.

## 2. Feature contract

Có đúng 59 feature theo thứ tự `BehaviorFeatures.FEATURE_ORDER`:

- 27 feature mô tả prefix phiên hiện tại.
- 32 feature lịch sử visitor.

Không thay đổi feature builder của website để đưa mô hình này vào. Service kiểm tra nghiêm ngặt số lượng và thứ tự tên feature trong binary model trước khi báo `isAvailable=true`.

## 3. Cấu hình

| Thành phần | Cấu hình |
|---|---|
| Kernel | RBF |
| C | 0.5 |
| Gamma | 1/59 |
| Class weights | balanced |
| Decomposition | One-vs-One: BROWSING/CART, BROWSING/PURCHASE, CART/PURCHASE |
| Pair calibrator | Logistic Regression / Platt, C=0.3 |
| Multiclass probabilities | Wu–Lin–Weng coupling |
| Decision offsets | CART=0, PURCHASE=0 |
| Support vectors | 1,140 / 3,049 / 13,144 (tổng 17,333) |

### Lựa chọn hyperparameter trên validation

Đã dò các biến thể RBF bằng nested visitor-group cross-fit trên validation (calibration slice loại visitor của fold đang chấm). Một số điểm so sánh:

| C | Gamma | Nested Macro-F1 | BROWSING F1 | CART F1 | PURCHASE F1 |
|---:|---:|---:|---:|---:|---:|
| 0.5 | 0.5/59 | 74.16% | 94.33% | 70.32% | 57.83% |
| **0.5** | **1/59** | **74.64%** | 94.43% | **70.73%** | 58.75% |
| 0.5 | 2/59 | 73.43% | 94.37% | 67.14% | 58.77% |
| 1.0 | 1/59 | 74.62% | 94.74% | 70.13% | 58.99% |
| 2.0 | 1/59 | 74.67% | 94.68% | 69.89% | 59.43% |

C=2.0 chỉ cao hơn C=0.5 khoảng 0.03 điểm phần trăm Macro-F1, nhưng CART F1 thấp hơn khoảng 0.84 điểm. Chọn C=0.5 là lựa chọn cân bằng/bớt aggressive hơn, không phải khẳng định đây là cực đại toàn cục của mọi hyperparameter. Các kết quả validation được dùng để chọn cấu hình; test chỉ được báo cáo sau khi chọn và vẫn là retrospective.

Inference được viết bằng Java thuần và đọc model nén tại `src/main/resources/models/behavior_svm_k5_rbf_59.bin.gz`. Không cần Python runtime, native libsvm hay thêm Maven dependency.

## 4. Bằng chứng nghiên cứu K5 / 59 feature

Các tập dữ liệu được dựng lại từ RetailRocket với contract đúng 59 feature của Java:

| Tập | Phiên | Visitor |
|---|---:|---:|
| Train | 27,000 | 24,226 |
| Validation | 6,165 | 5,451 |
| Test | 6,015 | 5,409 |

Ba tập không giao visitor, nhưng có chồng lấn thời gian lịch. Do đó đây **không phải temporal holdout**.

Nested visitor-group policy cross-fit trên validation đạt Macro-F1 **74.64%**. Với policy được chọn trên validation, kết quả test hồi cứu:

| Chỉ số | Kết quả |
|---|---:|
| Accuracy | 75.30% |
| Macro-F1 | 74.77% |
| BROWSING F1 | 94.76% |
| CART F1 | 70.21% |
| PURCHASE F1 | 59.35% |
| PURCHASE AP | 66.06% |
| PURCHASE AUC | 80.35% |

Confusion matrix (hàng thực tế, cột dự đoán; BROWSING/CART/PURCHASE):

```text
[[1944,    5,   56],
 [   0, 1504,  501],
 [ 154,  770, 1081]]
```

So với CatBoost D5 trên cùng 6,015 dòng test cân bằng: D5 Macro-F1 khoảng 74.96%, CART F1 70.95%, PURCHASE F1 59.15%; SVM RBF thấp hơn khoảng 0.19 điểm Macro-F1, thấp hơn khoảng 0.73 điểm CART F1 và cao hơn khoảng 0.20 điểm PURCHASE F1. Vì vậy đây là ứng viên SVM **gần baseline**, không phải bằng chứng mô hình đã vượt D5 toàn diện.

## 5. Parity Python–Java

Đã tạo 200 checkpoint từ inference Python trên cùng mô hình/export và chạy qua Java evaluator độc lập:

- Nhãn sai khác: **0/200**.
- Sai số xác suất tuyệt đối lớn nhất: **2.36e-10**.
- Java kiểm tra model class order, feature count, feature order, scaler, support-vector dimensions và pair order khi load.

Đây là kiểm tra parity trực tiếp cho evaluator model. Maven/JUnit toàn dự án chưa chạy được trong môi trường tạo gói do Maven Wrapper không truy cập được `repo.maven.apache.org` (DNS `UnknownHostException`). Cần chạy lại `mvnw.cmd clean test` trên máy Windows có mạng và dependency cache trước khi đưa lên Tomcat.

## 6. Giới hạn bắt buộc

1. Test cân bằng đã được dùng trong các vòng nghiên cứu trước; kết quả trên là retrospective, không phải blind holdout mới.
2. Dữ liệu train/validation/test tách visitor nhưng không tách hoàn toàn theo thời gian.
3. RetailRocket là dữ liệu bên ngoài, không phải telemetry thực tế của website bán laptop.
4. Pairwise Platt calibrators được fit trên calibration slice của benchmark cân bằng. Các xác suất hiện tại **không phải xác suất mua hàng đã hiệu chỉnh theo prevalence tự nhiên của website**. Không diễn giải 59% là 59% xác suất mua thực tế. Cần hiệu chỉnh lại bằng traffic đại diện của website sau khi có đủ dữ liệu.
5. Support vector count tương đối lớn. Cần đo latency và throughput trên Tomcat/DB thực tế; parity không thay thế benchmark tải.
6. SVM này chưa chứng minh cải thiện Macro-F1 so với CatBoost D5. Lý do chọn là giữ đúng yêu cầu SVM và khớp luồng K5/59 feature sẵn có.

## 7. Cách kiểm tra sau khi nhận source

Từ thư mục dự án:

```powershell
.\mvnw.cmd clean test
.\mvnw.cmd clean package
```

Sau đó triển khai trên Tomcat TEST + database TEST, kiểm tra `/admin/behavior`, model version `behavior-svm-k5-rbf-59f-20261123`, tracking phiên, prediction rows và thời gian inference. Không chạy migration lên DB chính trong lượt đầu.
