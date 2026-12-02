# Ghi chú tích hợp Behavior SVM

## Thay đổi trong source

- `BehaviorPredictionService` được thay bằng evaluator Java thuần cho OVO RBF SVM, Platt calibration và Wu–Lin–Weng coupling.
- Model resource mới: `models/behavior_svm_k5_rbf_59.bin.gz`.
- `BehaviorFeatures`, `VisitorHistoryFeatures` và DAO feature builder 59 feature được giữ nguyên vì K5 SVM dùng đúng contract đó.
- `BehaviorPredictionDAO` lưu `probabilities` thay cho cách gọi cũ `softmax_scores`; trang admin đọc key mới và vẫn có fallback khi xem snapshot cũ.
- Trang admin đổi nhãn từ CatBoost sang SVM.
- CatBoost D5 JSON + parity fixture cũ vẫn được giữ trong source làm tài liệu/rollback reference, nhưng không còn được load bởi `BehaviorPredictionService`.
- Sentiment SVM và các luồng API/UI/DB ngoài phần mô tả Behavior không được chỉnh có chủ đích.

## An toàn dữ liệu lịch sử visitor

Nếu truy vấn lịch sử visitor lỗi SQL, DAO nay bỏ qua prediction của phiên đó thay vì giả lập history rỗng. Một visitor thật sự không có lịch sử vẫn nhận vector cold-start hợp lệ từ truy vấn thành công trả về 0 dòng.

## Trước khi deploy

Maven/JUnit và SQL Server/Tomcat E2E vẫn cần chạy trên máy Windows/TEST. Không xem gói này là đã xác nhận production-ready chỉ vì parity evaluator đã đạt.

## Kết quả kiểm tra ở môi trường tạo gói

- JDK 21 biên dịch độc lập các class `BehaviorFeatures`, `VisitorHistoryFeatures`, `BehaviorPrediction` và `BehaviorPredictionService`: PASS.
- Java đọc resource nén và chạy 200 Python golden cases: 200/200 nhãn khớp; max absolute probability error `2.36e-10`.
- Microbenchmark local, sau warm-up, 250 lần `predict`: trung bình khoảng 0.95 ms/lần trên môi trường hiện tại. Đây không phải benchmark tải Tomcat.
- `mvnw clean test`: BLOCKED vì Maven Wrapper không resolve được `repo.maven.apache.org` (`UnknownHostException`). Chưa có kết quả Maven/JUnit toàn dự án.
- SQL Server migration và Tomcat E2E: chưa chạy trong container; cần test trên máy Windows/TEST của nhóm.
