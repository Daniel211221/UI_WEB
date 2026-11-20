# Ứng Dụng Thuật Toán SVM Trong Phân Tích Đánh Giá Sản Phẩm & Dự Đoán Hành Vi Khách Hàng Trên Website Technomous

> **Đề tài NCKH Sinh viên / Đồ án:** Nghiên cứu và triển khai thuật toán Support Vector Machine (SVM) trên nền tảng thương mại điện tử  
> **Mã số đề tài:** DTSV/025-25  
> **Nền tảng ứng dụng:** Website thương mại điện tử thiết bị công nghệ **Technomous**  
> **Nhánh phát triển:** `support/phuoc`  
> **Tài liệu này:** Hướng dẫn toàn diện về kiến trúc hệ thống, cài đặt môi trường, vận hành dịch vụ từ A-Z và đặc tả kỹ thuật dành cho tất cả thành viên trong nhóm cũng như người đọc bên ngoài.

---

## 1. Tổng quan Đề tài & Hai Bài toán SVM Cốt lõi

Hệ thống Technomous tích hợp trí tuệ nhân tạo (AI/Machine Learning) nhằm nâng cao trải nghiệm khách hàng và hỗ trợ quản trị kinh doanh thông qua hai bài toán máy học sử dụng thuật toán **Support Vector Machine (SVM)**:

```
                                  HỆ THỐNG TECHNOMOUS (SVM)
                                             │
               ┌─────────────────────────────┴─────────────────────────────┐
               ▼                                                           ▼
    [BÀI TOÁN 1: SENTIMENT ANALYSIS]                            [BÀI TOÁN 2: BEHAVIOR ANALYTICS]
  Phân tích cảm xúc & Khía cạnh đánh giá                       Dự đoán hành vi phiên người dùng
  ──────────────────────────────────────                       ────────────────────────────────
  • Thuật toán: Linear SVM (C=2.0)                             • Thuật toán: RBF SVM (C=0.5, γ=1/27)
  • Đầu vào: Nội dung đánh giá (Tiếng Việt)                    • Đầu vào: Chuỗi tương tác 27 đặc trưng
  • Đầu ra: POSITIVE / NEUTRAL / NEGATIVE                      • Đầu ra: BROWSING / CART_NO_PURCHASE / PURCHASE
  • 5 Khía cạnh: Giá, Hiệu năng, Pin, Thiết kế, Màn hình       • Ứng dụng: Gợi ý giỏ hàng, cá nhân hóa ưu đãi
```

| Tiêu chí | Bài toán 1: Đánh giá sản phẩm (Sentiment) | Bài toán 2: Hành vi người dùng (Behavior) |
|---|---|---|
| **Mô-đun hệ thống** | `SentimentService` / `SentimentModel` | `BehaviorPredictionService` / `BehaviorModel` |
| **Thuật toán SVM** | **LinearSVC** (One-vs-Rest, $C=2.0$, L2 penalty) | **SVC Kernel RBF** ($C=0.5$, $\gamma = 1/27 \approx 0.037$) |
| **Không gian đặc trưng** | TF-IDF n-gram (1,2), sublinear TF, 29.465 từ vựng | **27 đặc trưng số** (17 đặc trưng cơ sở + 10 dẫn xuất) |
| **Các lớp phân loại (3 lớp)** | `POSITIVE` (Tích cực), `NEUTRAL` (Trung tính), `NEGATIVE` (Tiêu cực) | `BROWSING` (Duyệt dạo), `CART_NO_PURCHASE` (Thêm giỏ chưa mua), `PURCHASE` (Mua hàng) |
| **Tính năng mở rộng** | Trích xuất khía cạnh (Giá cả, Hiệu năng, Pin, Thiết kế, Màn hình) | Nhận diện khách quay lại (`is_returning`), tỷ lệ tương tác giỏ hàng |
| **Giao diện hiển thị** | Thẻ bình luận gắn huy hiệu cảm xúc + Highlight 5 khía cạnh | Dashboard quản trị trực quan hóa phân bổ hành vi, tỷ lệ chuyển đổi |

---

## 2. Kiến trúc Hệ thống Hybrid (Java Web + Python Microservice)

Hệ thống được thiết kế theo kiến trúc **Microservice lai (Hybrid Architecture)**, vừa đảm bảo tốc độ xử lý nghiệp vụ web, vừa cho phép mở rộng và cập nhật các mô hình AI linh hoạt mà không cần biên dịch lại mã nguồn Java:

```
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                                CLIENT (NGƯỜI DÙNG & ADMIN)                             │
└───────────────────────────────────────────┬────────────────────────────────────────────┘
                                            │ HTTP (Port 8080)
                                            ▼
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                        WEB APPLICATION (JAVA 21 / TOMCAT 11)                           │
│                                                                                        │
│  [Giao diện JSP / Tailwind CSS / Chart.js]                                            │
│    ├── Trang chi tiết sản phẩm: Aspect Highlights (5 khía cạnh) + Badges nguồn suy luận│
│    └── Trang Admin Behavior (/admin/behavior): Biểu đồ phân bổ hành vi, lọc Laptop    │
│                                                                                        │
│  [Tầng Dịch vụ (Service Layer)]                                                        │
│    ├── ReviewService / SentimentService                                                │
│    ├── SessionTracker / BehaviorPredictionService                                      │
│    └── PythonMLServiceClient (HTTP REST Client)                                       │
│                                                                                        │
│  [Cơ chế Phòng vệ Circuit Breaker (3 trạng thái: CLOSED, OPEN, HALF-OPEN)]             │
│    ├── Khi ML_SERVICE_ENABLED=true và FastAPI khỏe: Gọi Python REST API                │
│    └── Khi FastAPI lỗi / timeout / tắt: Tự động Fallback về In-JVM Engine (Zero Downtime)│
│                                                                                        │
│  [Tầng Dữ liệu & Kết nối (Data Access Layer)]                                          │
│    └── HikariCP Connection Pool (DBConnection.java) ──> Đảm bảo 0 rò rỉ kết nối (Zero Leak)
└──────────────────────────┬─────────────────────────────────────────┬───────────────────┘
                           │ JDBC Pool (Port 1433)                   │ REST API (Port 8000)
                           ▼                                         ▼
┌──────────────────────────────────────────────┐  ┌──────────────────────────────────────┐
│        CƠ SỞ DỮ LIỆU SQL SERVER 2022         │  │     PYTHON ML SERVICE (FASTAPI)      │
│               (Technomous_DB)                │  │                                      │
│  • Bảng dữ liệu sản phẩm, đơn hàng, user     │  │  • FastAPI + Pydantic + Uvicorn      │
│  • Bảng UserSessions, SessionEvents          │  │  • Scikit-learn Pipeline (joblib)    │
│  • Bảng FeedbackAnalysis (cột inference_source)│  • sentiment_svm_v1.pkl (~29K features)│
│  • Bảng CustomerBehaviorPrediction           │  │  • behavior_svm_v4d.pkl (27 features)│
│    (cột inference_source: IN_JVM/PYTHON_API) │  │  • Latency cực thấp: ~18ms / request │
└──────────────────────────────────────────────┘  └──────────────────────────────────────┘
```

### Hai Chế độ Vận hành Linh hoạt:
1. **Chế độ Tích hợp AI (Microservice Mode - `ML_SERVICE_ENABLED=true`):**
   - Web Java gửi yêu cầu phân loại cảm xúc hoặc dự đoán hành vi sang Python FastAPI qua HTTP REST.
   - Kết quả được ghi nhận vào CSDL với nhãn nguồn `inference_source = 'PYTHON_API'`.
   - Phù hợp cho môi trường Production, dễ dàng nâng cấp mô hình scikit-learn mới mà không cần chạm vào code Java.
2. **Chế độ Độc lập Dự phòng (Standalone In-JVM / Fallback Mode - `ML_SERVICE_ENABLED=false`):**
   - Toàn bộ tính toán SVM chạy trực tiếp trong bộ nhớ JVM (Java nạp mô hình nén `.json.gz`).
   - Tự động kích hoạt khi Python Service tắt hoặc gặp sự cố nhờ **Circuit Breaker**.
   - Website **không bao giờ bị gián đoạn hay sập trang** khi AI Service bảo trì. Ghi nhận nguồn `inference_source = 'IN_JVM'`.

---

## 3. Phân công Trách nhiệm trong Nhóm Nghiên cứu

Dự án được phân chia thành 2 nhánh nhiệm vụ rõ ràng:

```
┌───────────────────────────────────────────┐      ┌───────────────────────────────────────────┐
│     NHÁNH A: HUẤN LUYỆN & MÔ HÌNH HÓA     │      │   NHÁNH B: KỸ THUẬT HỆ THỐNG & TÍCH HỢP   │
│       (Thành viên phụ trách AI Model)     │      │     (Thành viên phụ trách Kỹ thuật Web)   │
├───────────────────────────────────────────┤      ├───────────────────────────────────────────┤
│ • Nghiên cứu dữ liệu gốc (RetailRocket,   │      │ • Thiết kế kiến trúc Hybrid & Microservice│
│   UIT-ViSFD, bộ dữ liệu dự án)            │      │ • Xây dựng FastAPI Service (3 endpoint)   │
│ • Tiền xử lý, trích xuất 27 đặc trưng     │ ──>  │ • Nâng cấp HikariCP Pool (tải trang <0.5s)│
│ • Huấn luyện mô hình SVM, tối ưu C, γ     │ Bàn  │ • Cài đặt Circuit Breaker chống sập web   │
│ • Đánh giá Offline (Precision, Recall, F1)│ giao │ • Migration CSDL (cột inference_source)   │
│ • Xuất 2 file: sentiment_svm_v1.pkl       │      │ • Giao diện Aspect Highlights & Dashboard │
│   và behavior_svm_v4d.pkl                 │      │ • Viết Test Suite & Đo kiểm E2E Benchmark │
└───────────────────────────────────────────┘      └───────────────────────────────────────────┘
```

> [!NOTE]
> Khi Nhánh A hoàn thành việc huấn luyện mô hình mới, chỉ cần bàn giao 2 file `.pkl`. Nhánh B chỉ việc sao chép vào thư mục `ml_service/models/` theo quy trình ở **Mục 8** mà không cần sửa đổi bất kỳ dòng code nào.

---

## 4. Bảng Lệnh Chạy Dự Án Nhanh (Quick Start Commands)

Dành cho thành viên nhóm hoặc người chạy muốn khởi động ngay lập tức hệ thống bằng dòng lệnh (CLI) hoặc 1-click script:

### 4.1 Khởi động Python ML Service (FastAPI cổng 8000)
- **Cách 1 (Chạy qua Script có sẵn — Khuyến nghị):**
  - **Trên Windows PowerShell:** gõ `.\` phía trước tên tệp:
    ```powershell
    .\run_ml_service.ps1
    # hoặc:
    .\run_ml_service.bat
    ```
  - **Trên Command Prompt (CMD):**
    ```cmd
    run_ml_service.bat
    ```
  - **Trên File Explorer:** Nhấp đúp chuột vào `run_ml_service.bat`.
- **Cách 2 (Chạy trực tiếp bằng dòng lệnh PowerShell):**
  ```powershell
  # Tại thư mục UI_WEB:
  .\.venv\Scripts\Activate.ps1
  $env:PYTHONPATH="ml_service"
  python -m uvicorn ml_service.app.main:app --host 0.0.0.0 --port 8000 --reload
  ```
- **Cách 3 (Chạy trực tiếp bằng dòng lệnh CMD):**
  ```cmd
  cd /d d:\ThuatToan\NCKH_THUATTOAN_SVM\UI_WEB
  call .venv\Scripts\activate.bat
  set PYTHONPATH=ml_service
  python -m uvicorn ml_service.app.main:app --host 0.0.0.0 --port 8000 --reload
  ```
- **Kiểm tra trạng thái:** Truy cập `http://localhost:8000/health` (trả về `"status": "healthy"`, 2 model `loaded: true`).

---

### 4.2 Khởi động Ứng dụng Web Java (Tomcat 11 cổng 8080)
- **Cách 1 (Script khởi động nhanh 1-Click — Khuyến nghị):**
  - **Trên Windows PowerShell:**
    ```powershell
    .\run_web.ps1
    # hoặc:
    .\run_web.bat
    ```
  - **Trên Command Prompt (CMD):** `run_web.bat`
  - **Trên File Explorer:** Nhấp đúp chuột vào `run_web.bat`.
- **Cách 2 (IntelliJ IDEA + Smart Tomcat - Tiêu chuẩn phát triển):**
  1. Mở project trong IntelliJ IDEA.
  2. Chọn cấu hình Run **Smart Tomcat** (đã cấu hình sẵn biến môi trường `DB_USER`, `DB_PASSWORD`, `ML_SERVICE_ENABLED=true`).
  3. Nhấn nút **Run** (biểu tượng Play màu xanh).
- **Cách 3 (Dòng lệnh Tomcat độc lập):**
  ```powershell
  # 1. Đặt biến môi trường kết nối CSDL và AI Service
  $env:DB_URL="jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB;encrypt=false;"
  $env:DB_USER="technomous_app"
  $env:DB_PASSWORD="your_password_here"
  $env:ML_SERVICE_ENABLED="true"
  $env:ML_SERVICE_BASE_URL="http://localhost:8000"

  # 2. Build gói ứng dụng WAR
  .\mvnw.cmd clean package -DskipTests

  # 3. Triển khai file WAR vào thư mục webapps của Tomcat (ví dụ Tomcat 11 tại C:\tools\apache-tomcat-11.0.27)
  copy target\UI_WEB-1.0-SNAPSHOT.war C:\tools\apache-tomcat-11.0.27\webapps\UI_WEB.war

  # 4. Khởi động Tomcat
  C:\tools\apache-tomcat-11.0.27\bin\startup.bat
  ```
- **Kiểm tra trạng thái:** Mở trình duyệt truy cập: `http://localhost:8080/UI_WEB/`.

---

### 4.3 Lệnh Kiểm thử & Đo đạc Tự động Toàn diện
- **Chạy kiểm thử đầu cuối & Đo độ trễ thực tế (E2E Integration Benchmark):**
  - **Trên PowerShell:**
    ```powershell
    .\run_e2e_verify.ps1
    # hoặc:
    python ml_service/tests/verify_e2e_integration.py
    ```
  - **Trên CMD hoặc nhấp đúp:** `run_e2e_verify.bat`
  *(Script này tự động kiểm tra CSDL thật, khởi động FastAPI, kiểm tra Smart Tomcat, đo độ trễ request và xác thực zero-leak connection).*
- **Chạy Unit Test Web Java:**
  ```powershell
  .\mvnw.cmd test
  ```
- **Chạy Unit Test Python API:**
  ```powershell
  pytest ml_service/tests/ -v
  ```

---

### 4.4 Bảng Tra cứu Cổng và Đường dẫn Dịch vụ

| Dịch vụ | Địa chỉ truy cập | Mục đích |
|---|---|---|
| **Trang chủ Web Technomous** | `http://localhost:8080/UI_WEB/` | Trải nghiệm mua sắm, xem sản phẩm và đánh giá |
| **Chi tiết sản phẩm & AI Badges** | `http://localhost:8080/UI_WEB/detail?pid=1` | Xem 5 Aspect Highlights & Nguồn suy luận AI |
| **Dashboard Quản trị Hành vi** | `http://localhost:8080/UI_WEB/admin/behavior` | Thống kê phân bổ hành vi SVM, bộ lọc Laptop |
| **Trang Đăng nhập** | `http://localhost:8080/UI_WEB/login.jsp` | Đăng nhập tài khoản Khách hàng hoặc Quản trị viên |
| **Python ML Health Check** | `http://localhost:8000/health` | Kiểm tra tình trạng sống và trạng thái 2 mô hình |
| **Python ML API Docs (Swagger)** | `http://localhost:8000/docs` | Giao diện tương tác thử nghiệm trực tiếp 3 endpoint |

---

### 4.5 Danh Sách Tài Khoản Mẫu Để Đăng Nhập & Kiểm Thử (Test Accounts)

Các tài khoản dưới đây đã được cấu hình sẵn trong cơ sở dữ liệu `Technomous_DB` để phục vụ việc kiểm thử các tính năng AI và quản trị:

| Vai trò | Tên đăng nhập (`username`) | Mật khẩu (`password`) | Họ và tên | Mục đích kiểm thử |
|---|---|---|---|---|
| **Quản trị viên (Admin)** | **`admin`** | **`@1234567`** | Quản trị hệ thống | Đăng nhập truy cập Dashboard Phân tích Hành vi (`/admin/behavior`), xem biểu đồ Chart.js, lọc danh mục Laptop, quản lý đánh giá (`/admin/feedback`). |
| **Khách hàng (Customer)** | **`tranvanb`** | **`@1234567`** | Trần Văn Bình | Gửi bình luận đánh giá mới để test mô hình Sentiment SVM thời gian thực; duyệt sản phẩm để tạo phiên Behavior SVM. |
| **Khách hàng (Customer)** | **`phamthic`** | **`@1234567`** | Phạm Thị C | Dùng để thử nghiệm gửi đánh giá từ người dùng khác trên cùng sản phẩm. |
| **Khách hàng (Customer)** | **`khachhang1`** | **`@1234567`** | Khách Hàng 1 | Tài khoản khách hàng mẫu có sẵn lịch sử mua hàng và đánh giá. |

> [!NOTE]
> Hệ thống áp dụng quy định: **Mỗi tài khoản chỉ được gửi đánh giá 1 lần trên mỗi sản phẩm** (nếu gửi lần 2 sẽ thành chỉnh sửa). Nếu muốn gửi đánh giá mới tinh trên cùng sản phẩm, hãy luân chuyển giữa các tài khoản `tranvanb` và `phamthic` hoặc bấm vào các sản phẩm khác (`pid=2`, `pid=3`...).

> [!WARNING]
> **Khuyến cáo bảo mật môi trường thực tế (Production):**
> Các tài khoản mẫu trên đây chỉ phục vụ môi trường phát triển (Development) và kiểm thử cục bộ (Local Testing). Khi triển khai lên môi trường máy chủ hoặc mạng nội bộ/công cộng, người quản trị bắt buộc phải thay đổi toàn bộ mật khẩu mặc định qua giao diện quản trị hoặc lệnh SQL `UPDATE Account SET password = ...`.

---

## 5. Hướng dẫn Cài đặt & Cấu hình Chi tiết cho Máy Mới

Dành cho thành viên lần đầu clone dự án về máy tính cá nhân.

### 5.1 Yêu cầu Tiên quyết (Prerequisites)
- **Hệ điều hành:** Windows 10/11, macOS hoặc Linux.
- **Java Development Kit (JDK):** **JDK 21 LTS** (Khuyến nghị Eclipse Temurin hoặc Oracle JDK 21).
- **Python:** **Python 3.10+** (đã thêm vào `PATH`).
- **Cơ sở dữ liệu:** **Microsoft SQL Server** (2019 hoặc 2022) + SSMS hoặc Azure Data Studio.
- **Web Server:** **Apache Tomcat 11.0.x** (hoặc plugin **Smart Tomcat** trong IntelliJ IDEA).
- **Công cụ dòng lệnh:** Git, Maven 3.9+ (hoặc dùng sẵn `./mvnw` / `mvnw.cmd` trong project).

---

### 5.2 Bước 1: Thiết lập Cơ sở dữ liệu SQL Server

1. Mở SQL Server Management Studio (SSMS) và kết nối vào SQL Server cục bộ (`localhost:1433`).
2. Tạo cơ sở dữ liệu `Technomous_DB` và nạp cấu trúc bảng cùng dữ liệu mẫu ban đầu:
   - Mở file `database/technomous_db.sql` (hoặc script schema chung của dự án) và thực thi (Execute).
3. Thực thi script cập nhật cột nguồn suy luận (Inference Source Migration):
   - Mở và chạy file [database/add_inference_source.sql](file:///d:/ThuatToan/NCKH_THUATTOAN_SVM/UI_WEB/database/add_inference_source.sql):
   ```sql
   -- File: database/add_inference_source.sql
   -- Thêm cột phân định nguồn dự đoán IN_JVM vs PYTHON_API
   IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('FeedbackAnalysis') AND name = 'inference_source')
       ALTER TABLE FeedbackAnalysis ADD inference_source VARCHAR(20) DEFAULT 'IN_JVM';

   IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('CustomerBehaviorPrediction') AND name = 'inference_source')
       ALTER TABLE CustomerBehaviorPrediction ADD inference_source VARCHAR(20) DEFAULT 'IN_JVM';
   ```
4. Đảm bảo tài khoản SQL Server có quyền đọc/ghi trên `Technomous_DB`:
   - Mặc định ứng dụng sử dụng tài khoản `technomous_app` (hoặc `sa`).
   - Cấp quyền truy cập nếu cần:
     ```sql
     USE Technomous_DB;
     GRANT SELECT, INSERT, UPDATE, DELETE ON FeedbackAnalysis TO technomous_app;
     GRANT SELECT, INSERT, UPDATE, DELETE ON CustomerBehaviorPrediction TO technomous_app;
     ```

---

### 5.3 Bước 2: Cài đặt Môi trường Python ML Service

Tại thư mục gốc dự án (`UI_WEB`):

1. **Tạo và kích hoạt môi trường ảo Python:**
   ```powershell
   # Trên Windows PowerShell:
   python -m venv .venv
   .\.venv\Scripts\Activate.ps1

   # Trên Linux/macOS:
   python3 -m venv .venv
   source .venv/bin/activate
   ```

2. **Cài đặt các gói thư viện phụ thuộc:**
   ```powershell
   python -m pip install --upgrade pip
   pip install -r ml_service/requirements.txt
   ```

3. **Khởi động dịch vụ:** Chạy script `run_ml_service.bat` hoặc lệnh uvicorn ở **Mục 4.1**.

---

### 5.4 Bước 3: Cấu hình Smart Tomcat trong IntelliJ IDEA

1. Mở thư mục `UI_WEB` bằng **IntelliJ IDEA**.
2. Chọn **File > Project Structure**:
   - **Project SDK:** Chọn `JDK 21`.
   - **Project Language level:** Chọn `21 - Pattern matching for switch...`.
3. Cài đặt plugin **Smart Tomcat** từ Marketplace (nếu chưa có).
4. Vào **Run > Edit Configurations...**, nhấn dấu `+` chọn **Smart Tomcat**:
   - **Tomcat Server:** Trỏ đến thư mục cài đặt Tomcat 11 của bạn (ví dụ `C:\tools\apache-tomcat-11.0.27`).
   - **Deployment Directory:** Trỏ đến `src/main/webapp`.
   - **Context Path:** `/UI_WEB`
   - **Server Port:** `8080`
   - **Environment Variables:** Nhấn vào biểu tượng thư mục để thêm các biến môi trường sau:
     ```env
     DB_URL=jdbc:sqlserver://localhost:1433;databaseName=Technomous_DB;encrypt=false;
     DB_USER=technomous_app
     DB_PASSWORD=your_password_here
     ML_SERVICE_ENABLED=true
     ML_SERVICE_BASE_URL=http://localhost:8000
     ```
5. Nhấn **Apply** và nhấn **Run** (biểu tượng Play màu xanh).

---

### 5.5 Bước 4: Trải nghiệm & Kiểm tra các Tính năng trên Trình duyệt

Sau khi khởi động cả 2 dịch vụ, mở trình duyệt:

1. **Trang chủ người dùng:** `http://localhost:8080/UI_WEB/`
   - Xem sản phẩm, bấm vào sản phẩm bất kỳ (ví dụ Laptop, Điện thoại) để xem chi tiết.
   - Thêm sản phẩm vào giỏ hàng để kích hoạt sự kiện tracking hành vi (`ADD_TO_CART`).
2. **Trang chi tiết sản phẩm & Aspect Highlights:**
   - Kéo xuống mục Đánh giá sản phẩm (Reviews).
   - Đăng nhập bằng tài khoản `tranvanb` (mật khẩu `@1234567`) để gửi đánh giá mới (xem bảng tài khoản tại **Mục 4.5**).
   - Quan sát các thẻ phân tích khía cạnh tự động: **Giá cả**, **Hiệu năng**, **Pin**, **Thiết kế**, **Màn hình**.
   - Quan sát huy hiệu nguồn suy luận: Badge màu xanh lá `[PYTHON_API]` (hoặc màu xám `[IN_JVM]` nếu tắt service).
3. **Trang Quản trị Phân tích Hành vi (Admin Behavior Dashboard):**
   - Đăng nhập tài khoản Quản trị viên (`admin` / mật khẩu `@1234567`).
   - Truy cập: `http://localhost:8080/UI_WEB/admin/behavior`
   - Xem 4 thẻ chỉ số tổng quan (Tổng số phiên, Tỷ lệ duyệt, Tỷ lệ bỏ giỏ, Tỷ lệ mua hàng).
   - Xem biểu đồ tròn phân bổ hành vi khách hàng (vẽ bằng Chart.js).
   - Sử dụng bộ lọc danh mục **"Laptop"** để xem phân tích hành vi riêng cho phân khúc laptop.
   - Quan sát bảng chi tiết các phiên gần nhất với cột **Nguồn AI** hiển thị trực quan.

---

## 6. Đặc tả Kỹ thuật Chi tiết 2 Bài toán SVM

### 6.1 Bài toán 1: Phân loại Cảm xúc Đánh giá Sản phẩm (Sentiment Analysis)

- **Dữ liệu huấn luyện:** Bộ dữ liệu UIT-ViSFD (Vietnamese Smartphone Feedback Dataset) kết hợp dữ liệu phản hồi nội bộ Technomous.
- **Tiền xử lý NLP Tiếng Việt:**
  - Chuẩn hóa Unicode dựng sẵn (NFKC), chuyển chữ thường.
  - Xử lý ký tự lặp kéo dài (ví dụ: `đẹpppp` $\rightarrow$ `đẹp`).
  - Chuẩn hóa từ viết tắt/teencode (`k`, `ko` $\rightarrow$ `không`; `sp` $\rightarrow$ `sản phẩm`).
  - Bảo toàn cụm từ mang ý nghĩa phủ định/tăng cường (`rất tốt`, `không thích`).
- **Mô hình hóa:**
  - TF-IDF Vectorizer: `ngram_range=(1,2)`, `min_df=2`, `max_df=0.98`, L2 norm.
  - Thuật toán: `LinearSVC(C=2.0, loss='squared_hinge', random_state=42)`.
- **Trích xuất 5 Khía cạnh (Aspect-Based Sentiment):**
  - Hệ thống sử dụng bộ từ điển từ khóa chuyên biệt trong lĩnh vực công nghệ để nhận diện khía cạnh được nhắc đến trong câu:
    + **Giá cả (`price`):** `giá`, `tiền`, `rẻ`, `đắt`, `sale`, `khuyến mãi`, `giá cả`, `hạt dẻ`...
    + **Hiệu năng (`performance`):** `mượt`, `nhanh`, `lag`, `đơ`, `chip`, `ram`, `cấu hình`, `chơi game`...
    + **Pin (`battery`):** `pin`, `trâu`, `sạc`, `nhanh hết`, `tuột pin`, `thời lượng pin`...
    + **Thiết kế (`design`):** `đẹp`, `xấu`, `sang`, `màu`, `vỏ`, `cầm nắm`, `nhẹ`, `gọn`...
    + **Màn hình (`screen`):** `màn`, `nét`, `sáng`, `oled`, `tần số quét`, `hiển thị`, `viền`...

---

### 6.2 Bài toán 2: Phân tích & Dự đoán Hành vi Phiên (User Behavior Analytics)

- **Mục tiêu:** Dự đoán sớm ý định mua sắm của khách hàng ngay trong phiên truy cập hiện tại để kích hoạt chiến lược khuyến mãi phù hợp.
- **Dữ liệu huấn luyện:** Khai thác từ tập dữ liệu thương mại điện tử RetailRocket kết hợp tracking sự kiện thực tế của website.
- **Cơ chế thu thập tương tác (Sessionization & Prefix Window):**
  - Một phiên kết thúc sau 30 phút không có hoạt động mới hoặc khi người dùng đăng xuất.
  - Lấy chuỗi tương tác (tối đa 5 sự kiện `PRODUCT_VIEW`, `ADD_TO_CART` trước khi diễn ra giao dịch mua).
- **Bộ 27 Đặc trưng Chuẩn hóa (Feature Vector):**

| Nhóm | # | Tên đặc trưng | Ý nghĩa chi tiết |
|---|---:|---|---|
| **Thời gian & Tần suất** | 1 | `duration_sec` | Tổng thời lượng phiên tính từ sự kiện đầu đến sự kiện hiện tại (giây) |
| | 2 | `event_count` | Tổng số sự kiện trong cửa sổ prefix (tối đa 5) |
| | 3 | `view_count` | Số lượt xem chi tiết sản phẩm |
| | 4 | `addtocart_count` | Số lần nhấn nút Thêm vào giỏ hàng |
| **Độ đa dạng sản phẩm** | 5 | `unique_items` | Số lượng sản phẩm khác nhau người dùng đã tương tác |
| | 6 | `unique_view_items` | Số sản phẩm khác nhau được xem |
| | 7 | `unique_cart_items` | Số sản phẩm khác nhau được đưa vào giỏ |
| **Hành vi tương tác giỏ** | 8 | `time_to_first_cart_sec` | Thời gian từ lúc vào web đến lần thêm giỏ đầu tiên |
| | 9 | `views_after_first_cart` | Số lượt xem sản phẩm sau khi đã thêm giỏ |
| | 10 | `time_since_first_cart_sec`| Thời gian từ lúc thêm giỏ đến sự kiện cuối |
| | 11 | `last_event_is_cart` | Cờ nhị phân (1 nếu sự kiện gần nhất là thêm giỏ, ngược lại 0) |
| **Khoảng cách nhịp độ** | 12 | `mean_gap_sec` | Khoảng thời gian trung bình giữa 2 sự kiện liên tiếp |
| | 13 | `max_gap_sec` | Khoảng nghỉ dài nhất giữa 2 sự kiện |
| **Bối cảnh & Lịch sử** | 14 | `weekend` | Cờ cuối tuần (1 nếu truy cập vào Thứ 7/Chủ Nhật) |
| | 15 | `is_returning` | Cờ khách hàng cũ (1 nếu tài khoản đã từng có phiên trước đó trong CSDL) |
| **Tỷ lệ & Tương tác lại** | 16 | `cart_event_ratio` | Tỷ lệ số lần thêm giỏ trên tổng số sự kiện (`addtocart_count / event_count`) |
| | 17 | `cart_repeat_count` | Số lần thêm lặp lại cùng một sản phẩm vào giỏ |
| **Đặc trưng Phi tuyến** | 18 | `log1p_duration_sec` | $\ln(1 + \text{duration\_sec})$: Giảm độ lệch phân phối thời gian |
| | 19 | `log1p_mean_gap_sec` | $\ln(1 + \text{mean\_gap\_sec})$ |
| | 20 | `log1p_max_gap_sec` | $\ln(1 + \text{max\_gap\_sec})$ |
| | 21 | `log1p_time_to_first_cart_sec` | $\ln(1 + \text{time\_to\_first\_cart\_sec})$ |
| | 22 | `log1p_time_since_first_cart_sec` | $\ln(1 + \text{time\_since\_first\_cart\_sec})$ |
| | 23 | `view_repeat_count` | Số lần xem lặp lại cùng một sản phẩm |
| | 24 | `item_repeat_count` | Tổng số lần tương tác lặp lại |
| | 25 | `unique_item_ratio` | Tỷ lệ sản phẩm độc nhất trên tổng số sự kiện |
| | 26 | `views_per_sec` | Tốc độ xem trang trên giây |
| | 27 | `cart_position_ratio` | Vị trí xuất hiện của hành vi thêm giỏ trong chuỗi tương tác |

- **Thông số Mô hình RBF SVM (`behavior-svm-prefix-v4d-candidate`):**
  - Chuẩn hóa: `StandardScaler` (sử dụng `scaler_mean` và `scaler_scale` cố định).
  - Nhân phi tuyến: Gaussian Radial Basis Function (RBF): $K(x, z) = \exp(-\gamma \|x - z\|^2)$.
  - Siêu tham số: $C = 0.5$, $\gamma = 1/27 \approx 0.037037$.
  - Trọng số lớp (Class Weights): `BROWSING = 1.0`, `CART_NO_PURCHASE = 1.25`, `PURCHASE = 1.40`.

---

## 7. Đặc tả REST API của Python ML Service

Dịch vụ chạy tại cổng `8000`, cung cấp 3 endpoint chuẩn hóa theo chuẩn OpenAPI/Swagger:

### 7.1 `GET /health`
Kiểm tra tình trạng sống của service và kiểm tra cả 2 mô hình đã nạp thành công vào bộ nhớ hay chưa.

- **Request:** `GET http://localhost:8000/health`
- **Response (200 OK):**
  ```json
  {
    "status": "healthy",
    "service": "Technomous ML Service",
    "version": "1.0.0",
    "models": {
      "sentiment": { "name": "sentiment_svm_v1", "loaded": true },
      "behavior": { "name": "behavior_svm_v4d", "loaded": true }
    }
  }
  ```

---

### 7.2 `POST /api/classify-review`
Phân tích cảm xúc và trích xuất khía cạnh từ văn bản đánh giá sản phẩm.

- **Request:** `POST http://localhost:8000/api/classify-review`
  ```json
  {
    "review_text": "Laptop dùng rất mượt, pin trâu nhưng giá hơi đắt một chút"
  }
  ```
- **Response (200 OK):**
  ```json
  {
    "sentiment": "POSITIVE",
    "confidence": 0.8254,
    "decision_scores": {
      "NEGATIVE": -0.8521,
      "NEUTRAL": -0.1245,
      "POSITIVE": 0.9766
    },
    "aspects": {
      "performance": "POSITIVE",
      "battery": "POSITIVE",
      "price": "NEGATIVE",
      "design": "NEUTRAL",
      "screen": "NEUTRAL"
    },
    "model_version": "sentiment_svm_v1",
    "inference_source": "PYTHON_API"
  }
  ```

---

### 7.3 `POST /api/predict-behavior`
Dự đoán hành vi của người dùng trong phiên dựa trên vector 27 đặc trưng.

- **Request:** `POST http://localhost:8000/api/predict-behavior`
  ```json
  {
    "features": [
      320.0, 5.0, 3.0, 2.0, 2.0, 2.0, 1.0, 120.0, 1.0, 200.0,
      1.0, 64.0, 120.0, 0.0, 1.0, 0.4, 1.0, 5.77, 4.17, 4.80,
      4.80, 5.30, 1.0, 3.0, 0.4, 0.009, 0.8
    ]
  }
  ```
- **Response (200 OK):**
  ```json
  {
    "predicted_label": "PURCHASE",
    "confidence": 0.7812,
    "decision_values": {
      "BROWSING": -1.245,
      "CART_NO_PURCHASE": 0.156,
      "PURCHASE": 1.089
    },
    "model_version": "behavior_svm_v4d",
    "inference_source": "PYTHON_API"
  }
  ```

---

## 8. Quy trình Bàn giao & Thay thế Mô hình ML (.pkl)

Khi thành viên phụ trách huấn luyện (Nhánh A) hoàn thành việc tinh chỉnh mô hình và xuất ra 2 file `.pkl` mới, quy trình bàn giao và cập nhật diễn ra như sau:

```
[Máy Huấn luyện của Nhánh A]
  ├── Xuất file: sentiment_svm_v1.pkl
  └── Xuất file: behavior_svm_v4d.pkl
           │
           │ (Bàn giao qua Google Drive / Git / Copy trực tiếp)
           ▼
[Thư mục Dự án: UI_WEB/ml_service/models/]
  ├── Dán đè vào: ml_service/models/sentiment_svm_v1.pkl
  └── Dán đè vào: ml_service/models/behavior_svm_v4d.pkl
           │
           ▼
[Khởi động lại FastAPI Service] ──> Tự động nạp model mới, KHÔNG CẦN SỬA CODE JAVA!
```

### Các bước kiểm định sau khi thay model:
1. Mở PowerShell trong thư mục `UI_WEB` và kích hoạt môi trường ảo `.venv`.
2. Chạy bài kiểm tra đơn vị API:
   ```powershell
   pytest ml_service/tests/test_api.py -v
   ```
3. Chạy script kiểm tra đầu cuối tích hợp thực tế:
   ```powershell
   python ml_service/tests/verify_e2e_integration.py
   ```
4. Kiểm tra endpoint `http://localhost:8000/health` để đảm bảo cả 2 mô hình đều báo `"loaded": true`.

---

## 9. Kiểm thử & Đo đạc Hiệu năng Thực tế (Benchmark)

Dự án trang bị hệ thống kiểm thử tự động toàn diện từ tầng Unit Test đến Integration Test trên hệ thống thật.

### 9.1 Các lệnh kiểm thử
- **Kiểm thử Web Java (JUnit 5 + Mockito):**
  ```powershell
  .\mvnw.cmd test
  ```
- **Kiểm thử Python ML Service (Pytest):**
  ```powershell
  pytest ml_service/tests/ -v
  ```
- **Kiểm thử Đầu Cuối & Đo đạc Benchmark Thực tế (E2E Integration Benchmark):**
  ```powershell
  python ml_service/tests/verify_e2e_integration.py
  ```

---

### 9.2 Kết quả Đo kiểm Thực tế trên Hệ thống (Real Production Benchmark)
Số liệu đo đạc thực tế trên môi trường **Tomcat 11 + SQL Server 2022 (Technomous_DB) + Python FastAPI**:

| Thành phần đo kiểm | Độ trễ Thấp nhất (Min) | Độ trễ Trung bình (Avg) | Phân vị 95% (P95) | Đánh giá |
|---|---:|---:|---:|---|
| **FastAPI Review Sentiment** | **2.20 ms** | **18.72 ms** | **33.65 ms** | Cực kỳ nhanh, đáp ứng tải lớn |
| **FastAPI Behavior Prediction** | **3.35 ms** | **19.84 ms** | **35.23 ms** | Độ trễ thời gian thực |
| **Tải trang Java Web (Lần đầu)** | — | 2.42 s | — | Khởi tạo JVM & nạp tài nguyên tĩnh |
| **Tải trang Java Web (10 lần sau)** | **272.00 ms** | **404.55 ms** | **588.77 ms** | **Giảm > 80% thời gian tải nhờ HikariCP** |
| **Rò rỉ Kết nối DB (Connection Leak)**| **0 kết nối** | **0 kết nối** | **0 kết nối** | **Tuyệt đối an toàn (Zero Leak)** |
| **Cơ sở dữ liệu thực tế** | — | — | — | 196 bản ghi `IN_JVM`, 22 bản ghi `PYTHON_API` |

---

## 10. Cấu trúc Thư mục Dự án

```
UI_WEB/
├── pom.xml                                    # Cấu hình Maven, dependencies Java 21, HikariCP, Gson, JSTL
├── mvnw / mvnw.cmd / .mvn/                    # Maven Wrapper chính thức của dự án
├── run_ml_service.bat / .ps1                  # [1-Click / CLI] Script khởi động nhanh Python FastAPI Microservice
├── run_web.bat / .ps1                         # [1-Click / CLI] Script khởi động nhanh Web Java (Tomcat 11)
├── run_e2e_verify.bat / .ps1                  # [1-Click / CLI] Script kiểm thử và đo đạc toàn diện hệ thống
├── database/                                  # Scripts SQL Server
│   ├── add_inference_source.sql               # Migration cột inference_source cho 2 bảng SVM
│   ├── behavior_svm_migration.sql             # Tạo bảng lưu vết hành vi & dự đoán
│   └── feedback_sentiment_svm.sql             # Tạo bảng phân tích cảm xúc đánh giá
├── ml_service/                                # PYTHON MACHINE LEARNING MICROSERVICE
│   ├── requirements.txt                       # Thư viện Python: fastapi, uvicorn, scikit-learn, joblib
│   ├── app/
│   │   ├── main.py                            # FastAPI app, lifespan nạp model, CORS, endpoints
│   │   ├── schemas.py                         # Pydantic schemas (ReviewRequest, BehaviorRequest, ...)
│   │   ├── sentiment_service.py               # Xử lý text tiếng Việt, trích xuất 5 khía cạnh
│   │   └── behavior_service.py                # Chuẩn hóa vector 27 đặc trưng, tính xác suất RBF
│   ├── models/
│   │   ├── sentiment_svm_v1.pkl               # Model scikit-learn Sentiment đang chạy
│   │   └── behavior_svm_v4d.pkl               # Model scikit-learn Behavior V4D đang chạy
│   └── tests/
│       ├── test_api.py                        # Pytest kiểm thử 3 endpoints của FastAPI
│       ├── verify_e2e_integration.py          # Script kiểm thử tích hợp thực tế E2E đo độ trễ
│       └── e2e_integration_benchmark.json     # Kết quả benchmark thực tế lưu trữ tự động
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   ├── dal/                           # Data Access Layer (DBConnection HikariCP, DAO)
│   │   │   │   ├── DBConnection.java          # Quản lý Connection Pool tập trung, tự động đóng kết nối
│   │   │   │   ├── BehaviorFeatureDAO.java    # Trích xuất 17 đặc trưng cơ sở từ chuỗi sự kiện
│   │   │   │   └── FeedbackDAO.java           # Lưu trữ và truy vấn phản hồi & cảm xúc
│   │   │   ├── service/                       # Tầng Dịch vụ Nghiệp vụ
│   │   │   │   ├── PythonMLServiceClient.java # Client HTTP gọi FastAPI + Circuit Breaker phòng vệ
│   │   │   │   ├── BehaviorPredictionService.java # Dịch vụ dự đoán hành vi (In-JVM & Microservice)
│   │   │   │   └── SentimentService.java      # Dịch vụ phân loại cảm xúc (In-JVM & Microservice)
│   │   │   └── controller/                    # Servlet Controllers (AdminBehaviorServlet, ProductDetailServlet...)
│   │   ├── resources/models/                  # Mô hình In-JVM dự phòng (json.gz)
│   │   │   ├── behavior_svm_prefix_v4d.json.gz
│   │   │   └── sentiment_svm_v1.json.gz
│   │   └── webapp/                            # Giao diện người dùng & Admin
│   │       ├── WEB-INF/                       # web.xml, thư viện WEB-INF/lib
│   │       ├── admin_behavior.jsp             # Dashboard Admin biểu đồ hành vi, bộ lọc Laptop
│   │       ├── product_detail.jsp             # Chi tiết sản phẩm, Aspect Highlights & Badges
│   │       └── images/                        # Tài nguyên hình ảnh sản phẩm & thương hiệu
│   └── test/java/                             # Bộ bài kiểm thử JUnit 5 cho Java Web
└── README.md                                  # Tài liệu hướng dẫn chính thống duy nhất của dự án
```

---

## 11. Quy ước Bảo mật & Đóng góp Mã nguồn (Git Guidelines)

1. **Bảo mật thông tin:**
   - Tuyệt đối không commit mật khẩu CSDL, mật khẩu email (`MAIL_APP_PASSWORD`), file `.env` cá nhân hoặc khóa bí mật lên Git.
   - Các file tài liệu nội bộ cá nhân (`01_*.md`, `02_*.md`, `03_*.md`, `04_*.md`) và thư mục `docs/` đã được cấu hình trong `.gitignore` để bảo vệ thông tin nội bộ của nhóm.
2. **Quy tắc làm việc trên Git:**
   - Mỗi thành viên tạo nhánh làm việc riêng theo cú pháp: `feature/<ten-tinh-nang>` hoặc `support/<ten-thanh-vien>`.
   - Trước khi gửi Pull Request (PR) về nhánh `main`:
     - Chạy `.\mvnw.cmd test` đảm bảo `BUILD SUCCESS`.
     - Chạy `pytest ml_service/tests/` đảm bảo toàn bộ test case vượt qua.
     - Kiểm tra không để sót thư mục `target/`, `.idea/`, file `.class` hay file tạm.
3. **Giữ nguyên tài nguyên sản phẩm:**
   - Không được xóa hoặc ghi đè thư mục `src/main/webapp/images/` bằng thư mục rỗng khi đồng bộ mã nguồn.
