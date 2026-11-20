# UI_WEB — Hướng dẫn cài đặt, dữ liệu và hai mô hình SVM

> Đây là tài liệu hướng dẫn chính của project. Đọc từ trên xuống để hiểu dự án đi từ dữ liệu đến mô hình và website như thế nào. Các file model đã được đóng gói sẵn, vì vậy **không cần Python để chạy website**. Python chỉ cần khi muốn huấn luyện lại hoặc xem lại quá trình tạo model.

## 1. Project này có hai bài toán SVM

| Mô-đun | Mục tiêu | Dữ liệu | Thuật toán / đầu ra |
|---|---|---|---|
| **Behavior SVM V4D** | Phân loại hành vi trong phiên truy cập | RetailRocket `events.csv` | `StandardScaler` + SVM kernel RBF; `BROWSING`, `CART_NO_PURCHASE`, `PURCHASE` |
| **Sentiment SVM** | Phân loại cảm xúc đánh giá sản phẩm | UIT-ViSFD và 195 feedback seed của project trong lần huấn luyện model hiện tại | TF-IDF + Linear SVM; `NEGATIVE`, `NEUTRAL`, `POSITIVE` |

Luồng tổng thể: **chọn dataset → tải/đọc dữ liệu → tiền xử lý và tạo nhãn → tạo đặc trưng số → huấn luyện Python → đánh giá → xuất model → Java nạp model để dự đoán trên website**.

Một điều cần phân biệt: mã nguồn và model trong repo cho thấy cách hệ thống được triển khai; báo cáo/metrics ghi lại kết quả đã lưu; còn việc nói “đã chạy thành công” cần có log chạy thực tế tương ứng.

**Phân công cập nhật ngày 20/11/2026:** việc huấn luyện và cải thiện hai mô hình do một thành viên khác thực hiện trên dữ liệu của dự án gốc. Mô hình mới được bàn giao thành hai file `.pkl` và thay vào `ml_service/models/` theo quy trình ở mục 5 của [ml_service/README.md](ml_service/README.md). Bảng trên mô tả hai mô hình **hiện đang đóng gói**.

**Quyết định yêu cầu ngày 10/11/2026:** model/API hành vi dùng ba nhãn `BROWSING`, `CART_NO_PURCHASE`, `PURCHASE`, thay cho mô tả nhị phân Mua/Không mua của kế hoạch ban đầu. `is_purchased` 0/1 có thể được lưu như outcome quan sát để đối chiếu, nhưng không phải target của model. Xem [kế hoạch cập nhật](Ke-hoach-ho-tro.md).

---

## 2. Behavior SVM V4D: từ chọn dataset đến model đang chạy

### 2.1 Vì sao chọn RetailRocket?

Bài toán của website là phân tích hành vi thương mại điện tử. RetailRocket phù hợp làm dữ liệu nghiên cứu ban đầu vì nó ghi lại tương tác của người truy cập với sản phẩm, gồm xem (`view`), thêm giỏ (`addtocart`) và giao dịch (`transaction`). Các loại sự kiện này gần với hành vi mà website Technomous cần theo dõi.

Dataset được công bố trên Kaggle:

**Link tải:** <https://www.kaggle.com/datasets/retailrocket/ecommerce-dataset>

Trang dataset mô tả khoảng 2,76 triệu sự kiện và hơn 1,4 triệu visitor. Dữ liệu đã ẩn danh. Dataset gốc có thêm tệp thuộc tính sản phẩm và cây danh mục, nhưng pipeline Behavior SVM hiện tại chỉ cần `events.csv` để nghiên cứu hành vi phiên. Hãy đọc điều kiện sử dụng/license đang hiển thị trên Kaggle trước khi sử dụng hoặc phân phối lại dữ liệu.

### 2.2 Cách tải `events.csv`

**Cách dùng giao diện Kaggle**

1. Mở link Kaggle phía trên và đăng nhập.
2. Chọn Download để tải dataset ZIP.
3. Giải nén và lấy riêng `events.csv`.
4. Đặt file ở thư mục làm việc riêng, ví dụ `data/raw/retailrocket/events.csv`. Không cần đưa file raw lớn vào GitHub.

**Cách dùng Kaggle CLI (tùy chọn)**

Sau khi cài Kaggle CLI và cấu hình API token theo hướng dẫn của Kaggle, chạy:

```bash
kaggle datasets download -d retailrocket/ecommerce-dataset --unzip -p data/raw/retailrocket
```

Trong `events.csv`, các cột chính là:

| Cột | Ý nghĩa |
|---|---|
| `timestamp` | Thời điểm sự kiện, dạng Unix timestamp mili giây |
| `visitorid` | Mã visitor đã ẩn danh |
| `event` | `view`, `addtocart` hoặc `transaction` |
| `itemid` | Mã sản phẩm |
| `transactionid` | Mã giao dịch; thường rỗng với `view` và `addtocart` |

Không được nhầm `transaction` trong RetailRocket với `CHECKOUT_START` của website. `CHECKOUT_START` là sự kiện riêng trong ứng dụng Technomous, không phải một loại event có sẵn trong `events.csv`.

### 2.3 Từ event thô đến nhãn hành vi

Quy trình xử lý đã dùng trong quá trình xây dựng mô hình như sau:

1. Sắp xếp event theo `visitorid` và thời gian.
2. Gom event của cùng visitor thành phiên; khoảng không hoạt động trên 30 phút được dùng làm ranh giới giữa hai phiên. Đây là quy ước sessionization của pipeline, không phải một cột gốc trong dataset.
3. Suy ra nhãn từ kết quả cuối của phiên:
   - `BROWSING`: chỉ xem sản phẩm, không có thêm giỏ hoặc giao dịch.
   - `CART_NO_PURCHASE`: có thêm giỏ nhưng không có giao dịch.
   - `PURCHASE`: phiên có ít nhất một `transaction`.
4. Tạo prefix, tức phần hành vi đã quan sát tại một thời điểm trước khi biết kết quả cuối cùng của phiên. Nhãn của prefix được lấy từ kết quả phiên, còn feature đầu vào chỉ được tính từ các event có trước thời điểm dự đoán.

**Ba nhãn trên là nhãn tự suy ra theo quy tắc, không phải nhãn do RetailRocket cung cấp sẵn.** Do đó, quy tắc tạo phiên và nhãn ảnh hưởng trực tiếp đến kết quả mô hình. Một phiên `PURCHASE` cũng không nhất thiết phải có `addtocart` trước đó trong dữ liệu gốc.

### 2.4 Giới hạn tái tạo từ `events.csv` trong repo hiện tại

Repo có ba snapshot dữ liệu hành vi đã xử lý ở `ml/behavior_v4b_data/`:

- `eligible_prefix_train.csv`
- `eligible_prefix_val.csv`
- `eligible_prefix_test.csv`

Các snapshot này không phải `events.csv` thô. **ZIP hiện tại chưa có script hoàn chỉnh chuyển trực tiếp `events.csv` thành các snapshot session/prefix nói trên.** Vì vậy:

- Có thể tải `events.csv` theo hướng dẫn để kiểm tra dữ liệu nguồn.
- Có thể đọc các snapshot đã lưu và chạy lại script huấn luyện V4D từ các snapshot đó.
- Chưa thể tái tạo chính xác toàn bộ bước raw events → session → nhãn → prefix chỉ bằng ZIP hiện tại. Muốn tái lập tuyệt đối từ dữ liệu gốc, cần bổ sung và kiểm thử riêng script tiền xử lý bị thiếu; README này không giả định rằng bước đó đã có sẵn.

Tên thư mục `behavior_v4b_data` được giữ nguyên vì các phiên bản V4B/V4C/V4D dùng chung bộ snapshot đã xử lý. Tên thư mục không có nghĩa model đang chạy là V4B.

### 2.5 Cửa sổ prefix hiện tại trên website

Trong code Java hiện tại, `dal/BehaviorFeatureDAO.java` lấy tối đa **5 event `PRODUCT_VIEW`/`ADD_TO_CART`** trước `PURCHASE` đầu tiên và không đưa event `PURCHASE` vào feature đầu vào. Đây là cách tránh cho dự đoán trước mua nhìn thấy transaction tương lai.

Hệ quả của giới hạn này: sau khi đã có đủ 5 event phù hợp, feature có thể không tiếp tục thay đổi theo event thứ 6 trở đi. V4D hiện là ứng viên tích hợp theo quy ước này; muốn dự đoán cập nhật từ prefix dài hơn cần đồng bộ lại việc tạo dữ liệu huấn luyện, feature Java và huấn luyện/đánh giá model. **Không đổi riêng giới hạn Java mà không huấn luyện lại**, vì như vậy phân bố đầu vào lúc chạy sẽ khác dữ liệu model đã học.

### 2.6 27 đặc trưng (features)

17 feature cơ sở lấy số liệu từ chuỗi event; 10 feature còn lại là phép biến đổi được bổ sung trong `ml/train_behavior_svm_v4d.py`. Thứ tự dưới đây là giao ước giữa Python và Java. Không tự ý đổi tên hoặc thứ tự nếu không huấn luyện và xuất model lại.

| # | Tên feature | Ý nghĩa |
|---:|---|---|
| 1 | `duration_sec` | Giây từ event đầu đến event cuối trong prefix được dùng |
| 2 | `event_count` | Số event được dùng, tối đa 5 trong pipeline website hiện tại |
| 3 | `view_count` | Số lượt xem sản phẩm |
| 4 | `addtocart_count` | Số lần thêm giỏ |
| 5 | `unique_items` | Số mã sản phẩm khác nhau trong prefix |
| 6 | `unique_view_items` | Số sản phẩm khác nhau được xem |
| 7 | `unique_cart_items` | Số sản phẩm khác nhau được thêm giỏ |
| 8 | `time_to_first_cart_sec` | Giây từ event đầu tới lần thêm giỏ đầu tiên; bằng 0 nếu chưa thêm giỏ |
| 9 | `views_after_first_cart` | Số lượt xem sau lần thêm giỏ đầu tiên |
| 10 | `time_since_first_cart_sec` | Giây từ lần thêm giỏ đầu tiên đến event cuối prefix; bằng 0 nếu chưa thêm giỏ |
| 11 | `last_event_is_cart` | 1 nếu event cuối là thêm giỏ, ngược lại 0 |
| 12 | `mean_gap_sec` | Khoảng cách thời gian trung bình giữa các event liên tiếp |
| 13 | `max_gap_sec` | Khoảng cách dài nhất giữa hai event liên tiếp |
| 14 | `weekend` | 1 nếu event cuối rơi vào thứ Bảy/Chủ Nhật theo UTC, ngược lại 0 |
| 15 | `is_returning` | Cờ khách quay lại: trong dữ liệu huấn luyện, được tạo từ lịch sử visitor có sẵn trong dữ liệu đã xử lý; trên website, chỉ bật nếu cùng `user_id` đã có phiên trước trong database. Nếu người dùng chưa đăng nhập (`user_id` rỗng), Java đặt bằng 0. Xem phần lưu ý ngay dưới bảng. |
| 16 | `cart_event_ratio` | `addtocart_count / event_count`; bằng 0 nếu không có event |
| 17 | `cart_repeat_count` | `max(0, addtocart_count - unique_cart_items)` |
| 18 | `log1p_duration_sec` | `log(1 + duration_sec)`, chặn giá trị âm về 0 trước khi tính |
| 19 | `log1p_mean_gap_sec` | `log(1 + mean_gap_sec)` |
| 20 | `log1p_max_gap_sec` | `log(1 + max_gap_sec)` |
| 21 | `log1p_time_to_first_cart_sec` | `log(1 + time_to_first_cart_sec)` |
| 22 | `log1p_time_since_first_cart_sec` | `log(1 + time_since_first_cart_sec)` |
| 23 | `view_repeat_count` | `max(0, view_count - unique_view_items)` |
| 24 | `item_repeat_count` | `max(0, event_count - unique_items)` |
| 25 | `unique_item_ratio` | `unique_items / event_count`; bằng 0 nếu `event_count` bằng 0 |
| 26 | `views_per_sec` | `view_count / (duration_sec + 1)` |
| 27 | `cart_position_ratio` | Nếu có thêm giỏ: `1 - clamp(views_after_first_cart / event_count, 0, 1)`; nếu không, bằng 0 |

#### Lưu ý quan trọng về `is_returning` khi so sánh offline với website

Tên feature giống nhau nhưng cách xác định trong hai môi trường không hoàn toàn giống nhau:

- **Offline (RetailRocket):** các snapshot huấn luyện đã xử lý chứa `is_returning` được tạo từ lịch sử visitor có sẵn trong dữ liệu. Đây là lịch sử visitor của dataset, không phải tài khoản đăng nhập của Technomous.
- **Online (Java/website):** `dal/BehaviorFeatureDAO.java` gọi `isReturningUser(...)`. Feature chỉ bằng 1 khi phiên hiện tại có `user_id` và database tìm thấy một phiên khác của cùng `user_id` xảy ra trước đó. Nếu chưa đăng nhập (`user_id == null`), không có `started_at`, hoặc truy vấn lỗi, giá trị trả về là 0.

Vì vậy, `is_returning` có **ý nghĩa gần nhau** (người truy cập đã từng có phiên trước) nhưng **không đo lường hoàn toàn tương đương**. Khách chưa đăng nhập có thể đã quay lại trên cùng trình duyệt nhưng vẫn được Java đánh dấu 0; còn offline, visitor được nhận diện bằng `visitorid` trong dataset. Khác biệt này tạo ra độ lệch giữa dữ liệu huấn luyện và dữ liệu website, đặc biệt với khách vãng lai/chưa đăng nhập, và có thể ảnh hưởng đến dự đoán cũng như tỷ lệ khớp online.

Khi diễn giải kết quả, không nên coi chỉ số offline là bảo đảm cho website. Muốn hai môi trường tương thích hơn trong một lần cải tiến sau này, cần thống nhất định nghĩa feature và cơ chế nhận diện visitor, rồi tái tạo dữ liệu/huấn luyện và kiểm định lại model. **README này chỉ ghi nhận khác biệt; bản code/model hiện tại không được thay đổi trong bước cập nhật tài liệu này.**

`StandardScaler` được fit trên Train và lưu hai dãy `scaler_mean`/`scaler_scale`. Java sử dụng lại các giá trị ấy; không fit scaler riêng trên từng phiên web.

### 2.7 Thuật toán và thông số V4D

V4D dùng `sklearn.svm.SVC(kernel="rbf")`:

- **SVM** là mô hình phân loại có giám sát, học ranh giới giữa các nhóm dữ liệu.
- **RBF kernel** cho phép ranh giới phi tuyến. Kernel có dạng `K(x,z) = exp(-gamma * ||x-z||²)` trên feature đã chuẩn hóa.
- **`C = 0.5`**: điều chỉnh mức phạt với mẫu phân loại sai.
- **`gamma = 1/27 ≈ 0.037037`**: điều chỉnh phạm vi ảnh hưởng của điểm dữ liệu trong RBF.
- **`class_weight`**: tăng/giảm mức phạt sai theo lớp. V4D dùng `CART_NO_PURCHASE = 1.25`, `PURCHASE = 1.40`; `BROWSING` giữ trọng số mặc định 1.0.

| Thông số | V4D đang đóng gói |
|---|---|
| Model ID | `behavior-svm-prefix-v4d-candidate` |
| Số feature | 27 |
| `C` | `0.5` |
| `gamma` | `1/27` |
| Class weights | `BROWSING=1.0` mặc định; `CART_NO_PURCHASE=1.25`; `PURCHASE=1.40` |
| Random seed | `2401` |
| Train dùng bởi script V4D | 9.000 mẫu: 3.000 mẫu mỗi lớp |
| Validation | 6.165 mẫu: 2.055 mẫu mỗi lớp |
| Support vectors | 5.393 tổng: 561 / 2.389 / 2.443 theo thứ tự lớp trong artifact |
| Model Java nạp | `src/main/resources/models/behavior_svm_prefix_v4d.json.gz` |

### 2.8 Huấn luyện lại V4D từ snapshot đã đóng gói

Yêu cầu Python tương thích với `ml/requirements.txt` (NumPy, pandas, scikit-learn). Tại thư mục project có `pom.xml`, mở PowerShell:

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r ml/requirements.txt
python ml/train_behavior_svm_v4d.py
```

Script `ml/train_behavior_svm_v4d.py` thực hiện:

1. Đọc `eligible_prefix_train.csv` và `eligible_prefix_val.csv`.
2. Tạo 10 feature dẫn xuất từ 17 feature cơ sở, thành tổng cộng 27 feature.
3. Lấy 3.000 mẫu mỗi lớp từ Train bằng seed `2401`, tổng 9.000 mẫu.
4. Fit `StandardScaler` chỉ trên Train, rồi transform Train và Validation.
5. Fit RBF SVM với `C=0.5`, `gamma=1/27` và class weights V4D.
6. Tính Accuracy, Macro F1, Precision/Recall/F1 theo lớp và confusion matrix trên Validation.
7. Xuất model, metrics JSON và 50 checkpoint dự đoán để đối chiếu Java/Python.

Đầu ra mặc định:

- Model: `src/main/resources/models/behavior_svm_prefix_v4d.json.gz`
- Metrics: `ml/behavior_svm_prefix_v4d_metrics.json`
- Checkpoints: `src/test/resources/behavior_svm_v4d_parity_cases.json`

Script V4D **không đọc `eligible_prefix_test.csv`**. Không được gọi kết quả từ script này là điểm Test.

### 2.9 Kết quả validation và lịch sử V4B → V4C → V4D

Metrics được lưu trong `ml/behavior_svm_prefix_v4d_metrics.json`:

| Chỉ số | V4D validation |
|---|---:|
| Accuracy | 73.43% |
| Macro F1 | 73.07% |
| `BROWSING` Precision / Recall / F1 | 90.95% / 96.89% / 93.83% |
| `CART_NO_PURCHASE` Precision / Recall / F1 | 66.75% / 65.84% / 66.29% |
| `PURCHASE` Precision / Recall / F1 | 60.70% / 57.57% / 59.09% |

Lịch sử điều chỉnh ngắn gọn:

- **V4B:** ứng viên prefix trước đó, có xu hướng dự đoán `PURCHASE` khá nhiều và gây nhầm một số phiên chỉ thêm giỏ.
- **V4C:** giảm trọng số `PURCHASE` để tăng khả năng phân biệt `CART_NO_PURCHASE`; đổi lại Recall `PURCHASE` giảm.
- **V4D:** giữ bộ 27 feature và tăng trọng số tương đối của `PURCHASE` từ 1.25 lên 1.40, còn `CART_NO_PURCHASE` giữ 1.25. Trên Validation đã lưu, V4D tăng Recall `PURCHASE` so với V4C nhưng giảm F1 `CART_NO_PURCHASE` một ít.

Validation được tách theo visitor và cân bằng lớp, nhưng không tách theo thời gian. Cấu hình cũng đã được chọn bằng Validation qua các vòng thử. Vì vậy, các số trên là **kết quả Validation của ứng viên**, chưa phải Test độc lập cuối cùng và không phải độ chính xác trên khách hàng thật. Các phiên tự tạo trên website chủ yếu dùng để kiểm tra tích hợp, không nên gộp với metrics offline.

---

## 3. Sentiment SVM: dữ liệu và huấn luyện

### 3.1 Nguồn dữ liệu

Nguồn chính là [UIT-ViSFD — Vietnamese Smartphone Feedback Dataset](https://github.com/LuongPhan/UIT-ViSFD), gồm phản hồi smartphone tiếng Việt có nhãn cảm xúc theo khía cạnh. Script `ml/train_sentiment_svm.py` có thể tải dataset ZIP từ repository chính thức nếu chưa có file dữ liệu cục bộ.

### 3.2 Xử lý nhãn

UIT-ViSFD có nhãn theo nhiều khía cạnh. Script ưu tiên nhãn `GENERAL`; nếu không có, chỉ giữ bình luận mà các khía cạnh được gán đều có cùng cực tính. Bình luận có cực tính mâu thuẫn bị loại khỏi bài toán phân loại tổng thể ba lớp.

Model hiện đóng gói được huấn luyện cuối cùng với 195 feedback seed của project, sử dụng nhãn yếu lấy từ sao đánh giá: 1–2 sao → Negative, 3 sao → Neutral, 4–5 sao → Positive. Số sao chỉ được dùng để tạo nhãn cho các feedback seed này, không làm feature đầu vào. `abc.sql` không có trong ZIP; do đó, huấn luyện lại chỉ với UIT-ViSFD sẽ tạo ra một biến thể khác, không phải tái tạo chính xác model hiện tại có feedback adaptation.

### 3.3 Tiền xử lý, TF-IDF và Linear SVM

Script Python và `service/SentimentService.java` cần giữ cách xử lý tương thích:

1. Chuẩn hóa Unicode NFKC, chuyển chữ thường, xử lý URL/HTML và một số emoji.
2. Tokenize, chuẩn hóa các từ viết tắt và chuỗi ký tự lặp.
3. Dùng TF-IDF trên từ đơn và cụm hai từ (`ngram_range=(1,2)`), `min_df=2`, `max_df=0.98`, tối đa 40.000 feature và chuẩn hóa L2.
4. Huấn luyện `LinearSVC` one-vs-rest. `C=2.0` được chọn trên Dev theo Macro F1; feature vocabulary của model đang đóng gói có 29.465 mục.
5. Xuất model để Java tự tính TF-IDF và hàm quyết định khi website chạy; không cần chạy Python/FastAPI ở runtime.

Model được Java nạp ở `src/main/resources/models/sentiment_svm_v1.json.gz`.

### 3.4 Metrics Sentiment SVM đã lưu

`ml/model_metrics.json` ghi nhận kết quả Test của model hiện tại:

| Chỉ số | Giá trị |
|---|---:|
| Accuracy | 90.62% |
| Macro F1 | 73.62% |
| `NEGATIVE` Precision / Recall / F1 | 88.03% / 93.98% / 90.91% |
| `NEUTRAL` Precision / Recall / F1 | 55.32% / 26.80% / 36.11% |
| `POSITIVE` Precision / Recall / F1 | 93.63% / 94.03% / 93.83% |

Accuracy cao một phần vì POSITIVE có nhiều mẫu; NEUTRAL vẫn là lớp khó. Khi báo cáo nên nêu Macro F1 và chỉ số theo lớp, không chỉ nêu Accuracy.

Để huấn luyện biến thể chỉ dùng UIT-ViSFD, không dùng 195 project feedback:

```powershell
python -m pip install -r ml/requirements.txt
python ml/train_sentiment_svm.py --no-project-adaptation
```

Kết quả này có thể khác model Sentiment đang đóng gói. Không cần chạy huấn luyện lại để website sử dụng model có sẵn.

---

## 4. Tìm code nhanh ở đâu?

| File | Vai trò |
|---|---|
| `ml/train_behavior_svm_v4d.py` | Huấn luyện V4D từ các snapshot đã xử lý; tạo feature bổ sung, fit scaler/SVM, Validation metrics và checkpoint |
| `ml/behavior_v4b_data/eligible_prefix_*.csv` | Dữ liệu hành vi đã xử lý; không phải raw Kaggle dataset |
| `ml/behavior_svm_prefix_v4d_metrics.json` | Metrics Validation và confusion matrix V4D |
| `src/main/resources/models/behavior_svm_prefix_v4d.json.gz` | Model Behavior V4D được nạp khi chạy website |
| `src/main/java/dal/BehaviorFeatureDAO.java` | Lấy sự kiện từ SQL Server, tạo 17 feature cơ sở từ tối đa 5 event phù hợp trước mua |
| `src/main/java/model/BehaviorFeatures.java` | Thứ tự 27 feature và 10 phép biến đổi bổ sung |
| `src/main/java/service/BehaviorPredictionService.java` | Nạp model nén, kiểm tra feature order, chuẩn hóa, tính kernel RBF và trả nhãn |
| `src/test/java/model/BehaviorFeaturesTest.java` | Bài kiểm tra feature |
| `src/test/java/service/BehaviorPredictionServiceTest.java` | Bài kiểm tra nạp model/đối chiếu checkpoint Python–Java |
| `ml/train_sentiment_svm.py` | Tải UIT-ViSFD, tạo nhãn tổng thể, TF-IDF, chọn tham số, huấn luyện và xuất model Sentiment |
| `src/main/java/service/SentimentService.java` | Tiền xử lý văn bản, TF-IDF và dự đoán cảm xúc trong Java |
| `src/main/resources/models/` | Các model đã xuất; website nạp model có sẵn thay vì train khi chạy |

Một số comment cũ trong code có thể nhắc V4C vì V4D dùng lại bộ feature của giai đoạn trước. Phiên bản đang nạp cần được xác nhận từ `BehaviorPredictionService.java` và nhãn model trên dashboard: `behavior-svm-prefix-v4d-candidate`.

---

## 5. Cài đặt website trên máy mới

**Yêu cầu:** JDK 21, IntelliJ IDEA, Maven Wrapper trong repo, Tomcat 11/Smart Tomcat và SQL Server.

1. Mở thư mục có `pom.xml` như Maven project; chọn Project SDK và Module SDK là JDK 21.
2. Tạo/chuẩn bị database `Technomous_DB` theo cấu trúc database của nhóm. Không chạy file dump lên database đang có dữ liệu vì có thể ghi đè/thay đổi dữ liệu.
3. Nếu các bảng SVM chưa tồn tại, mở SSMS, chọn `Technomous_DB` rồi chạy `database/behavior_svm_migration.sql` và `database/feedback_sentiment_svm.sql`.
4. Trong Run/Debug Configuration của Tomcat, mục Environment variables, khai báo các biến theo máy chạy:

   | Biến | Giá trị |
   |---|---|
   | `DB_URL` | `jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB;encrypt=false;` (nếu không khai báo thì code dùng giá trị mặc định này) |
   | `DB_USER` | Tên đăng nhập SQL Server |
   | `DB_PASSWORD` | Mật khẩu SQL Server |
   | `MAIL_USERNAME` | Tài khoản email gửi thư (có giá trị mặc định trong code) |
   | `MAIL_APP_PASSWORD` | Gmail App Password; không phải mật khẩu Gmail thường |

   Không đưa mật khẩu, file `.env` có bí mật hoặc cấu hình cá nhân lên GitHub. Nếu thiếu `MAIL_APP_PASSWORD`, các hàm gửi email sẽ bỏ qua việc gửi và ghi thông báo.
5. Cấu hình Smart Tomcat: module `UI_WEB`, Deployment directory `src/main/webapp`, port `8080`, Context path `/UI_WEB`.
6. Chạy website. Trang quản trị Behavior SVM: `http://localhost:8080/UI_WEB/admin/behavior`.

**Ảnh sản phẩm:** gói nguồn này không chứa thư mục ảnh lớn. Khi chép code lên bản clone repository, giữ nguyên `src/main/webapp/images/` hiện có và các đường dẫn ảnh; không thay nó bằng thư mục rỗng.

### Chạy test tự động

Sau khi cấu hình JDK và Maven hoạt động, tại thư mục có `pom.xml`, chạy:

```powershell
.\mvnw.cmd test
```

Chỉ báo các test thành công nếu lệnh thực sự kết thúc với `BUILD SUCCESS` và báo số test đã chạy. Code test và 50 checkpoint đã có trong repo không tự chứng minh test đã chạy thành công ở mọi máy.

---

## 6. Giới hạn hiện tại — đọc trước khi dùng số liệu trong báo cáo

1. **Behavior raw preprocessing chưa tái lập hoàn toàn:** ZIP có snapshot prefix đã xử lý và script huấn luyện V4D, nhưng không có script đầy đủ chuyển `events.csv` thô thành những snapshot đó.
2. **Cửa sổ feature website là 5 event:** sau khi đạt giới hạn này, feature có thể đứng yên; không nên mô tả như thể model luôn được cập nhật bằng mọi event trong phiên. Ngoài ra, `is_returning` offline dựa trên lịch sử visitor trong RetailRocket, còn online dựa trên các phiên cùng `user_id` trong database; người chưa đăng nhập được gán 0. Đây là khác biệt train–serve cần ghi nhớ khi giải thích kết quả online.
3. **V4D chỉ được đánh giá trong script hiện tại bằng Validation:** `eligible_prefix_test.csv` có trong repo nhưng script V4D không đọc file đó; validation không tách theo thời gian và đã dùng để chọn cấu hình.
4. **Dữ liệu website và metrics offline không cùng ý nghĩa:** các phiên tự tạo kiểm tra tracking và tích hợp, không phải tập test đại diện khách hàng tự nhiên. Tỷ lệ khớp trên dashboard không được gọi là Accuracy offline của RetailRocket.
5. **Maven/JUnit:** cần chạy trên máy có JDK/Maven hợp lệ và ghi nhận log trước khi nói toàn bộ test đã pass.
6. **Đóng phiên:** đăng xuất có logic đóng phiên. Quy tắc 30 phút dùng khi xác định/đóng phiên khi có hoạt động tiếp theo; không khẳng định database tự đổi trạng thái đúng thời điểm 30 phút trong lúc không có request, trừ khi có tác vụ nền được thêm và xác minh.

## 7. Quy tắc bàn giao lên GitHub

- README này là tài liệu Markdown chính duy nhất. File báo cáo có thể xem dưới dạng JSON trong `ml/` nếu cần truy xuất số liệu máy đọc được.
- Giữ model hiện tại và các model cũ dùng để đối chiếu; chỉ thay model đang chạy sau khi có so sánh trên cùng một quy trình đánh giá.
- Không commit dataset raw lớn, ảnh dung lượng lớn không cần thiết, `target/`, `out/`, cấu hình IDE cá nhân hoặc bất kỳ thông tin đăng nhập nào.
- Khi merge code vào repository của nhóm, giữ ảnh trong `src/main/webapp/images/`, kiểm tra `pom.xml`, biến môi trường, migration SQL, rồi build và chạy luồng web trước khi merge vào `main`.
