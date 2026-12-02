# Trạng thái xác minh và giới hạn

## Đã kiểm tra trên source ZIP người dùng gửi

- Project dùng Java 21.
- `pom.xml` đã có Gson 2.12.1 và JUnit 5.
- `SentimentPrediction` có `label`, `decisionMargin`, `modelVersion`; tương thích API mới.
- `FeedbackSentimentCoordinator` gọi `SentimentService.getInstance().predict(comment)` và lưu model version.
- `FeedbackAnalysisDAO`, model `FeedbackAnalysis` và SQL table đã có `predicted_label`, `decision_margin`, `model_version`.
- Admin servlet/JSP đã hiển thị model version.
- V1 model resource trong project có SHA-256 `2bfd48144d0dc08d69530a086fff6abadeacc17cd5279d88c79e44570fd698e4`, trùng baseline V1 trong kit.

## Java smoke harness

- Java 21 compile: PASS.
- V2 Python/Java parity trên Dev: 687/687.
- Force V1: PASS; version `svm-uit-visfd-1.0.0`.
- Giả lập thiếu V2: fallback V1 PASS.
- Ba sanity example Positive/Negative/Neutral đều trả đúng nhãn kỳ vọng trong Java smoke.

Ghi chú: harness sử dụng Gson replacement test-only để đọc model binary chuyển đổi cho phép kiểm tra thuật toán; production code vẫn dùng Gson 2.12.1 đã khai báo trong pom.xml.

## Chưa xác minh trong môi trường này

- Maven Wrapper không tải được Maven 3.9.6 do `UnknownHostException: repo.maven.apache.org`.
- Do đó chưa chạy `mvnw clean test`, `mvnw package`, production Gson parser qua Maven, Tomcat deployment, SQL Server runtime hoặc end-to-end website regression.
- Chưa có test trên project UI_MOI_NHAT khác nếu source đích khác ZIP đã tải lên.

## Hạn chế mô hình

- Binary exp1 chưa được chấm trên một holdout độc lập mới; UIT Test cũ không được tái sử dụng để chọn candidate.
- Dev có 34 mẫu Neutral; chỉ số Neutral F1 trên Dev không ổn định theo thống kê.
- Chưa có laptop gold set được người gán nhãn xác minh.
- FPTShop data rights vẫn cần làm rõ trước khi phân phối raw data hoặc dùng model/data trong bối cảnh thương mại.

Kết luận: gói sẵn sàng cho bước merge/build test trong project đích; không được tuyên bố full Maven/Tomcat build đã PASS trước khi chạy thành công trên máy tích hợp.
