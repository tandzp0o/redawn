# ReDawn — Tài liệu Đặc tả Tổng thể & Quy trình Phát triển (v2.0)

> **Tầm nhìn dự án:** Ứng dụng **Báo thức · To-do List · Bạn đồng hành AI** mang phong cách **Cozy (ấm áp, nhẹ nhàng, thân thuộc)**, hoạt động **100% cục bộ trên máy người dùng (Local-First)**, **phi thương mại tuyệt đối**, **không thu thập bất kỳ dữ liệu nào (Zero Telemetry)**, xây dựng **100% bằng Flutter** để chạy mượt trên Android và sẵn sàng mở rộng sang iOS.

---

## 1. Sáu Trụ cột Kiến trúc & Sản phẩm (v2.0)

| Trụ cột | Quyết định thiết kế | Ghi chú triển khai |
| --- | --- | --- |
| **1. Thuần Flutter (100% Dart)** | Không tự viết code Kotlin/Swift thủ công cho luồng báo thức hay UI. Toàn bộ nghiệp vụ, UI, DB và điều phối dùng Dart & các package Flutter đa nền tảng. | Tách lớp `CompanionDisplayAdapter` để Android dùng Pet Overlay, còn iOS tự động chuyển sang Pet trong app + Home/Lock Screen Widget + Live Activity mà không cần sửa logic lõi. |
| **2. Phi thương mại & 0 Thu thập dữ liệu** | **Không tài khoản, không backend, không Firebase Analytics, không Crashlytics**, không gọi font Google qua mạng lúc chạy. | Mọi dữ liệu cá nhân (báo thức, To-do, lịch trình, mood, hành vi) chỉ nằm trong SQLite (`drift`) trên máy. Chỉ tải file tĩnh 1 chiều khi người dùng chủ động mở kho gói mở rộng. |
| **3. Động viên đúng lúc cá nhân hóa** | **On-Device Empathy Engine** kết hợp **Lịch trình hằng ngày (Daily Routine)** + **Đường cơ sở cá nhân (Personal Baseline EMA)** + **Tín hiệu 2 chiều** (an ủi lúc mệt & khen ngợi lúc hoàn thành tốt). | So sánh người dùng với *chính thói quen của họ*, có vùng cấm làm phiền (`focus`, `sleep`) và học phản hồi 1 chạm (`♡` / gạt đi). |
| **4. Giọng nói 100% AI Mã nguồn mở & Miễn phí** | Sử dụng hoàn toàn các model AI giọng nói mã nguồn mở miễn phí, ưu tiên **giọng truyền cảm tự nhiên**. | **Lớp 1:** Clip câu thoại cảm xúc tạo sẵn bằng **F5-TTS tiếng Việt** / **XTTS-v2 / CosyVoice / Kokoro** (nén Opus 32–48kbps). **Lớp 2:** **`sherpa_onnx`** chạy Piper VITS / Kokoro trực tiếp offline trên máy để đọc tên & To-do động (fallback `flutter_tts`). |
| **5. Cá tính Bạn đồng hành / Quản gia** | Hệ thống **Persona Pack** tách rời khỏi Theme và hình ảnh Pet để phối tự do (*mình–bạn*, *em–anh*, *tôi–cậu chủ*...). | Có sẵn 4 cá tính khởi đầu: *Bạn đồng hành Dịu dàng* (Nữ ấm — mặc định), *Bạn thân Nhí nhảnh*, *Quản gia Tận tâm*, và *Tổng tài Lạnh lùng* (Nam giọng trầm). |
| **6. UI Cozy mượt 60/120fps & Pet Overlay Truyện tranh** | Giao diện ấm áp, tối ưu tốc độ trên máy tầm trung; Pet nhỏ gọn bám mép màn hình bung **bong bóng thoại truyện tranh** trỏ đuôi về nhân vật. | Hỗ trợ 3 chế độ đầu ra (`Chỉ chữ`, `Chỉ âm thanh`, `Cả hai`) + tự động im lặng thông minh; hệ thống Theme engine đọc từ `theme.json` cho phép tùy chỉnh sâu & tải thêm mẫu miễn phí. |

---

## 2. Thay đổi so với Bản Đặc tả v1 (Đã loại bỏ / Thay thế)

Để đảm bảo đúng định hướng mới, các thành phần sau từ bản nháp cũ đã được **loại bỏ hoàn toàn**:
- **Loại bỏ Firebase Analytics & Firebase Crashlytics** → Thay bằng chế độ **Zero Telemetry** (0 gửi dữ liệu ra ngoài) và file sao lưu cục bộ `.redawn.json` do người dùng tự quản lý.
- **Loại bỏ script `edge-tts` (API không chính thức của Microsoft)** → Thay bằng pipeline **100% AI voice mã nguồn mở miễn phí** (**F5-TTS / Kokoro / XTTS-v2 / CosyVoice** + **`sherpa_onnx`** chạy offline trên thiết bị).
- **Loại bỏ lớp Kotlin Native `AlarmScheduler` / `AlarmForegroundService` viết tay** → Thay bằng package Flutter **`alarm`** (hỗ trợ cả Android và iOS) bọc sau interface `AlarmEngineAdapter`.
- **Loại bỏ ngưỡng tâm lý cứng nhắc** (cố định 23:30 hay snooze $\ge 3$ lần cho mọi người) → Thay bằng **Lịch trình hằng ngày + Đường cơ sở cá nhân (EMA)** riêng cho từng người dùng.

---

## 3. Bộ Thư viện Flutter Chuẩn (100% Dart, Sẵn sàng Android & iOS)

| Nhóm chức năng | Package đề xuất | Vai trò | Hỗ trợ Android / iOS |
| --- | --- | --- | --- |
| **State & DI** | `flutter_riverpod` | Quản lý state, reactivity, dễ test và tách lớp sạch | Android & iOS |
| **Database cục bộ** | `drift`, `sqlite3_flutter_libs`, `path_provider` | SQLite type-safe lưu 12 bảng dữ liệu ngay trên máy | Android & iOS |
| **Báo thức** | `alarm` | Đặt/hủy báo thức xuyên Doze Mode, đánh thức màn hình khóa | Android & iOS |
| **Audio & Ducking** | `just_audio`, `audio_session` | Ghép luồng phát + nhạc nền lo-fi ducking 12–15%, xử lý Audio Focus | Android & iOS |
| **On-Device AI TTS** | `sherpa_onnx`, `flutter_tts` | Chạy model Piper VITS / Kokoro offline đọc tên & To-do (fallback TTS máy) | Android & iOS |
| **Pet Overlay** | `flutter_overlay_window` | Cửa sổ overlay trong suốt đè lên các app khác bằng Widget Flutter | Android (iOS dùng Adapter thay thế) |
| **Thông báo & Lập lịch nền** | `flutter_local_notifications`, `workmanager` | Nhắc nhở nhẹ khi tắt overlay & đánh giá Empathy Engine định kỳ | Android & iOS |
| **Tải Pack & Giải nén** | `dio`, `archive` | Tải 1 chiều các gói Theme/Pet/Persona/Voice từ host tĩnh & giải nén | Android & iOS |
| **Kiểm tra phần cứng/âm thanh** | `volume_controller`, `permission_handler`, `file_picker`, `share_plus` | Kiểm tra chế độ im lặng, xin quyền cozy, chọn ảnh nền/Pet, xuất backup | Android & iOS |
| **Đa ngôn ngữ (sau v0.1)** | `flutter_localizations`, `intl` | Hỗ trợ `.arb` cho VI, EN, JA, ZH | Android & iOS |

> **Lưu ý hiệu năng & quyền riêng tư font chữ:** Không dùng package `google_fonts` tải font qua mạng lúc runtime. Toàn bộ font (`Be Vietnam Pro`, `Nunito`, `Patrick Hand`) được đóng gói offline trong `assets/fonts/`.

---

## 4. Danh mục Tài liệu Đặc tả Chi tiết (`docs/`)

Toàn bộ đặc tả kỹ thuật được chia thành 5 tài liệu chuyên sâu dưới thư mục `docs/`:

| STT | Tài liệu | Nội dung cốt lõi |
| --- | --- | --- |
| 01 | [Kiến trúc Hệ thống & Cơ sở dữ liệu](docs/01_architecture_and_data.md) | Cấu trúc thư mục Feature-First, các Adapter đa nền tảng (`CompanionDisplayAdapter`, `VoiceEngineAdapter`, `AlarmEngineAdapter`), thiết kế đầy đủ **12 bảng Drift/SQLite**, an toàn Isolate cho Overlay và cơ chế Sao lưu / Xóa sạch dữ liệu. |
| 02 | [Đặc tả Bộ phân tích Tâm lý & Động viên Đúng lúc](docs/02_empathy_engine_spec.md) | Cơ chế 3 tầng: **Lịch trình hằng ngày (Daily Routine)** + **Đường cơ sở cá nhân (EMA)** + **12 Trigger 2 chiều (An ủi & Khen ngợi)** + Vòng học phản hồi 1 chạm + Hàng rào chống làm phiền & Bảng minh bạch. |
| 03 | [Đặc tả Cá tính Bạn đồng hành, Giọng AI & Pet Overlay](docs/03_companion_voice_and_overlay_spec.md) | Kiến trúc `Persona Pack`, kịch bản 4 cá tính mẫu (*Dịu dàng, Nhí nhảnh, Quản gia, Tổng tài*), pipeline giọng AI mã nguồn mở (**F5-TTS** + **`sherpa_onnx`**), kỹ thuật ghép Audio Ducking và thiết kế **Bong bóng thoại Truyện tranh** 3 chế độ. |
| 04 | [Thiết kế Giao diện Cozy & Hệ thống Theme Engine](docs/04_ui_ux_and_theme_engine_spec.md) | Nguyên tắc UI Cozy mượt 60/120fps, sơ đồ màn hình (Onboarding + 4 Tab chính + Test Lab), cấu trúc `theme.json` (`ThemeExtension`), 5 theme mặc định, trình tự tùy chỉnh theme & định dạng Kho gói tĩnh (`catalog.json`). |
| 05 | [Quy trình Hoàn thiện App & Kế hoạch APK Dùng thử](docs/05_development_roadmap_and_apk_plan.md) | Quy trình kỹ thuật từ **Phase 0 → Phase 4**, phạm vi chi tiết bản **APK Dùng thử đầu tiên (`v0.1.0-alpha`)**, kịch bản test nhanh trong **Phòng thử nghiệm (Test Lab)** và checklist nghiệm thu thực tế trên điện thoại. |

---

## 5. Quy trình Lặp Hoàn thiện Ứng dụng (Iterative Development Workflow)

Ứng dụng sẽ đi theo chu trình **làm gọn – chạy thật trên máy – nhận góp ý – nâng cấp** để đảm bảo trải nghiệm thực tế (độ mượt, cảm xúc của bong bóng Pet, chất lượng giọng nói, độ tin cậy báo thức) được kiểm chứng sớm nhất:

```mermaid
flowchart LR
    P0["Phase 0: Cài môi trường & Khung Flutter + Drift"] --> P1["Phase 1: Build APK Dùng thử v0.1.0-alpha"]
    P1 --> TEST["Bạn cài APK lên điện thoại & Dùng thử thực tế"]
    TEST --> FB["Ghi nhận góp ý: UI, Overlay, Cá tính, Báo thức"]
    FB --> P2["Phase 2: Sửa theo góp ý & Render full Giọng AI F5-TTS + sherpa_onnx"]
    P2 --> P3["Phase 3: Kho tải Theme/Pet/Voice tĩnh, Backup & Đa ngôn ngữ"]
    P3 --> P4["Phase 4: Tối ưu pin/Doze & Mở rộng iOS"]
```
