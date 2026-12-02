# Gói ghép Sentiment SVM V2 vào project website

## Mục tiêu

Gói này chỉ thay phần suy luận **Sentiment SVM**: ưu tiên model candidate Binary Word TF-IDF exp1 bằng Java; nếu V2 không nạp được hoặc gặp lỗi suy luận thì dùng lại model V1 có sẵn. Không đưa Python service vào runtime, không mở port mới và không thay đổi Behavior SVM.

Gói được tạo sau khi kiểm tra trực tiếp source ZIP người dùng vừa gửi:

- Archive: `UI_WEB-main_11111111_IMAGES_REMOVED(1).zip`
- SHA-256 archive gốc: `542a3d076c46ba64c9b4339c440bf58288b1bff07bbc1a99d14f9f0c8781b2c8`
- Thư mục Maven bên trong: `UI_WEB-main/`
- Java source/target: 21
- Gson đã khai báo: `com.google.code.gson:gson:2.12.1`
- JUnit 5 đã khai báo.

Tên archive bên ngoài là `UI_WEB...`; nếu nhóm gọi bản project này là `UI_MOI_NHAT`, hãy xác nhận đó đúng là source mới nhất trước khi ghép. Không áp dụng script vào một project khác nhánh mà chưa đối chiếu.

## Bốn đường dẫn trong project cần thay/thêm

| Hành động | Đường dẫn project | Ghi chú |
|---|---|---|
| Thay | `src/main/java/service/SentimentService.java` | V2-first, V1 fallback, config force V1 |
| Thay | `src/main/java/service/SentimentModel.java` | Đọc schema V1 và V2 Binary Word TF-IDF |
| Thêm | `src/main/resources/models/sentiment_svm_v2_candidate.json.gz` | Model V2 candidate |
| Thay | `src/test/java/service/SentimentServiceTest.java` | Test theo chế độ V2 mặc định, vẫn hỗ trợ force V1 |

**Không ghi đè** `src/main/resources/models/sentiment_svm_v1.json.gz`. File V1 trong source bạn gửi đã được so SHA-256 và trùng với baseline V1 gốc của gói.

## Những file không cần sửa

Đã đối chiếu API với source được gửi. Giữ nguyên các file sau:

- `src/main/java/model/SentimentPrediction.java`
- `src/main/java/service/FeedbackSentimentCoordinator.java`
- `src/main/java/dal/FeedbackAnalysisDAO.java`
- `src/main/java/model/FeedbackAnalysis.java`
- `AddFeedbackServlet.java`, `EditFeedbackServlet.java`, `AdminActionFeedbackServlet.java`, `AdminFeedbackServlet.java`
- `src/main/webapp/admin_feedback.jsp`
- `docs/history/legacy-sql/feedback_sentiment_svm.sql (archived; do not run)`
- `pom.xml` — Gson 2.12.1 và JUnit đã có sẵn.
- Toàn bộ `behavior_*`, `BehaviorPredictionService`, session tracking và logic mua hàng.

Coordinator đã lưu `predicted_label`, `decision_margin`, `model_version`; bảng `FeedbackAnalysis` đã có các cột này; trang quản trị đã hiển thị `sentimentModelVersion`. Vì vậy không cần migration database cho patch này.

## Cách ghép nhanh bằng script

1. Giải nén ZIP này.
2. Mở PowerShell.
3. Chạy script với đường dẫn project Maven thực tế:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\APPLY_SENTIMENT_V2.ps1 -ProjectPath "D:\DuAn\UI_WEB-main"
```

Script sẽ:
- kiểm tra các class và resource cần có;
- xác nhận project có Gson dependency;
- kiểm tra V1 model đúng SHA-256 dự kiến (mismatch thì dừng để tránh ghép nhầm baseline);
- backup các file sắp thay vào `.sentiment_v2_merge_backup_<timestamp>`;
- chép đúng bốn đường dẫn nêu trên;
- không sửa các file khác.

Nếu không muốn chạy script, có thể chép thủ công bốn file trong thư mục `payload/` vào đúng đường dẫn tương ứng ở project.

## Build và chạy

Tại thư mục project:

```powershell
.\mvnw.cmd clean test
.\mvnw.cmd -DskipTests package
```

Sau đó chạy bằng cấu hình Tomcat hiện tại (project này dùng Jakarta Servlet 6.1 / Tomcat 11 và Java 21). Không cần chạy Python service.

### Chọn model

- Mặc định: ưu tiên `svm-vietnamese-binary-word-tfidf-exp1-20261119`.
- Buộc chạy V1 để rollback:

```text
-Dsentiment.model.v2.enabled=false
```

Hoặc biến môi trường:

```text
SENTIMENT_MODEL_V2_ENABLED=false
```

Lưu ý: fallback tự động chỉ xử lý lỗi nạp model hoặc lỗi runtime khi suy luận. Nó không tự phát hiện chất lượng dự đoán kém; nếu muốn quay về V1 vì lý do chất lượng, cần tắt V2 bằng cấu hình trên.

## Kiểm tra sau khi ghép

1. Chạy `mvnw.cmd clean test` và `mvnw.cmd -DskipTests package`.
2. Mở trang quản trị Feedback; dòng model phải hiển thị version `svm-vietnamese-binary-word-tfidf-exp1-20261119` khi V2 hoạt động.
3. Thêm một review thử: hệ thống vẫn lưu review và ghi phân tích sentiment.
4. Sửa review: phân tích sentiment được cập nhật lại.
5. Re-analyze từ admin: thao tác chạy được.
6. Trong môi trường test, thử tắt V2 bằng VM option để thấy version V1 `svm-uit-visfd-1.0.0`.
7. Kiểm tra một lần các luồng Behavior SVM và mua hàng vẫn bình thường.

Không thử làm hỏng/mất model trên database hoặc môi trường production thật.

## Phục hồi

- Nhanh nhất: đặt `-Dsentiment.model.v2.enabled=false` để chạy V1.
- Hoàn nguyên source: lấy lại các file đã backup trong `.sentiment_v2_merge_backup_<timestamp>`; xóa `src/main/resources/models/sentiment_svm_v2_candidate.json.gz` nếu cần.

## Trạng thái build

Trong môi trường tạo gói, Java smoke harness đã compile code suy luận và xác nhận parity/fallback. **Full Maven build và Tomcat/SQL Server runtime chưa chạy được ở môi trường tạo gói**, vì Maven Wrapper không tải được Maven distribution từ `repo.maven.apache.org` do lỗi DNS `UnknownHostException`. Người ghép cần chạy hai lệnh Maven trên máy có mạng/dependency cache trước khi xác nhận project đã build thành công.
