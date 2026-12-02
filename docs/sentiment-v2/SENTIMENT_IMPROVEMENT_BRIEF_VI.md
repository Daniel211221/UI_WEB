# Tóm tắt cải thiện Sentiment SVM — dành cho người ghép và báo cáo

## 1. Candidate được tích hợp

- Model version: `svm-vietnamese-binary-word-tfidf-exp1-20261119`
- Thuật toán: LinearSVC one-vs-rest.
- Dữ liệu huấn luyện: 4.853 bình luận UIT-ViSFD, chỉ giữ nhãn `GENERAL` gán trực tiếp.
- Đặc trưng: Binary Word TF-IDF unigram–trigram; `min_df=3`, `max_df=0.98`, `C=0.25`, neutral class-weight multiplier 2.0, offset 0.
- Model được đóng gói sẵn và suy luận bằng Java; không cần chạy Python trong website.

## 2. Bằng chứng phát triển cho đúng Binary exp1 candidate

### Repeated 5-fold CV trên Train

5 seed được xác định trước; cùng các fold cho V2.4.2 và Binary exp1; vocabulary/IDF được fit riêng trong từng fold. Dev và Test không được nạp trong phép CV này.

| Metric | V2.4.2 | Binary exp1 | Chênh lệch |
|---|---:|---:|---:|
| Accuracy | 91,24% | 91,31% | +0,07 điểm % |
| Macro-F1 | 74,90% | 75,82% | +0,92 điểm % |
| Negative F1 | 87,07% | 87,22% | +0,15 điểm % |
| Neutral F1 | 42,46% | 45,05% | +2,59 điểm % |
| Neutral Recall | 31,49% | 34,81% | +3,32 điểm % |
| Positive F1 | 95,15% | 95,18% | +0,03 điểm % |

Macro-F1 và Neutral F1 tăng ở cả 5 seed. Đây là repeated cross-validation nội bộ ở mức dòng; UIT-ViSFD không cung cấp product ID ổn định để chia theo sản phẩm. Năm seed là các lần chia lại nội bộ, không phải năm tập dữ liệu độc lập.

### Xác nhận Dev (687 mẫu)

| Metric | V2.4.2 | Binary exp1 | Chênh lệch |
|---|---:|---:|---:|
| Accuracy | 93,74% | 94,18% | +0,44 điểm % |
| Macro-F1 | 82,00% | 82,45% | +0,44 điểm % |
| Negative F1 | 89,84% | 90,91% | +1,07 điểm % |
| Neutral F1 | 59,65% | 59,65% | Không đổi |
| Positive F1 | 96,51% | 96,80% | +0,29 điểm % |

Neutral support trên Dev chỉ có 34 mẫu. Kết quả Neutral F1 vì vậy còn bất định đáng kể; không nên phóng đại mức cải thiện của riêng lớp Neutral trên Dev.

### Java/Python parity

- Java V2 candidate khớp dự đoán Python trên Dev: 687/687.
- V1 production resource được giữ nguyên, cùng SHA-256 với artifact V1 đã audit.
- Java smoke harness xác nhận chọn V2 mặc định, ép chạy V1 và fallback V1 khi giả lập thiếu V2.

Parity harness dùng Gson replacement chỉ dành cho test vì Maven Central không truy cập được tại môi trường chuẩn bị. Điều này chưa thay thế việc kiểm thử Gson 2.12.1 thật bằng Maven trong project đích.

## 3. Bối cảnh benchmark cũ — không được nhầm candidate

Một phép paired benchmark trước đó giữa **V1 production** và **V2.4.2** trên cùng 1.380 mẫu UIT-ViSFD Test (strict `GENERAL`) ghi nhận:

| Metric | V1 production | V2.4.2 |
|---|---:|---:|
| Accuracy | 90,36% | 91,52% |
| Macro-F1 | 73,95% | 77,22% |
| Neutral F1 | 40,32% | 47,48% |

Paired bootstrap 95% CI vẫn chứa 0; McNemar p=0,0888. Đây là kết quả của **V2.4.2**, không phải Binary exp1 candidate hiện được gói. UIT Test đã được dùng trong benchmark này, nên không được lấy lại để chọn/tune Binary exp1.

## 4. Cách diễn đạt hợp lệ trong báo cáo

Có thể viết:

> Nhóm đã nâng cấp pipeline Sentiment SVM theo hướng Binary Word TF-IDF với LinearSVC, sử dụng tập UIT-ViSFD strict `GENERAL` để huấn luyện. Trên repeated 5-fold cross-validation ở Train, candidate Binary exp1 đạt Macro-F1 trung bình 75,82% và Neutral F1 45,05%, cao hơn cấu hình V2.4.2 tương ứng 74,90% và 42,46%. Trên Dev 687 mẫu, candidate đạt Accuracy 94,18% và Macro-F1 82,45%. Candidate đã có kiểm tra parity Java/Python 687/687 và được tích hợp cơ chế V1 fallback. Tuy nhiên, candidate Binary exp1 chưa được đánh giá trên một holdout độc lập mới hoặc laptop gold set; do đó đây là candidate phục vụ tích hợp/thử nghiệm, chưa phải kết luận nghiệm thu cuối cùng.

Không viết rằng Binary exp1 đã đạt 91,52% Test, Macro-F1 77,22% hay Neutral F1 47,48%; đó là metric của V2.4.2 trong phép benchmark cũ.

## 5. Cải thiện kỹ thuật khi tích hợp

- V2-first bằng Java, không phụ thuộc Python service/HTTP port.
- Tự fallback về V1 khi model V2 không tải được hoặc lỗi runtime.
- Có cấu hình tắt V2 để rollback chủ động.
- Model version tiếp tục được ghi vào `FeedbackAnalysis.model_version`.
- Không cần sửa schema database, DAO, Coordinator, Servlet, JSP hay Behavior SVM trong source đã kiểm tra.
