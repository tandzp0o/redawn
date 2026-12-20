# ReDawn — Báo thức · To-do List · Bạn đồng hành Cozy

> **Ứng dụng thuần Flutter (100% Dart, sẵn sàng Android & iOS) · Phi thương mại · 100% Local-First · Zero Telemetry.**

ReDawn kết hợp **báo thức buổi sáng**, **danh sách việc cần làm** và **bạn đồng hành / quản gia AI** với **bong bóng thoại truyện tranh** nổi trên màn hình Android (`Pet Overlay`), bộ phân tích tâm lý 3 tầng chạy hoàn toàn cục bộ (học theo lịch trình & đường cơ sở cá nhân), cùng hệ thống Theme Cozy tùy chỉnh tự do.

---

## Tải xuống APK Android (`v0.3.1-beta`)

- **Tải nhanh cho đa số điện thoại Android (ARM64 — Khuyên dùng):**  
  [redawn-v0.3.1-beta-arm64-v8a.apk](https://github.com/tandzp0o/redawn/releases/latest/download/redawn-v0.3.1-beta-arm64-v8a.apk)
- **Tải bản đầy đủ cho mọi kiến trúc máy (Universal):**  
  [redawn-v0.3.1-beta-universal.apk](https://github.com/tandzp0o/redawn/releases/latest/download/redawn-v0.3.1-beta-universal.apk)
- **Xem tất cả các bản phát hành:** [GitHub Releases (Latest)](https://github.com/tandzp0o/redawn/releases/latest)

---

## Điểm nổi bật (`v0.3.1-beta`)
- **Tích hợp thêm 12 mẫu giọng nữ nhỏ nhắn dịu ngọt mới (`openbmb/VoxCPM2`, Apache-2.0, 48 kHz → AAC-LC `24 kHz`, chỉ ~527 KB):** nghe thử & so sánh trực tiếp trong tab **Giao diện → Chế độ Âm thanh & Hiển thị** để chốt giọng xuất trọn bộ thoại!
- **Hệ thống Giọng nói Lai 2 Lớp cho 5 Nhân vật (100% Mã nguồn mở miễn phí, không ElevenLabs, không cần Google TTS):**
  - **Lớp 1 — Giọng Studio có sẵn Offline ngay khi cài app (`VieNeu-TTS v3 Turbo`, Apache-2.0, 48 kHz → AAC `-16 LUFS`, 96 clip / chỉ 2.27 MB):**
    - *Linh — Dịu dàng:* **Ngọc Huyền** (Nữ · Bắc · ấm áp)
    - *Na — Nhí nhảnh:* **Trúc Ly** (Nữ · Bắc · tươi sáng hoạt bát)
    - *Quản gia Sebastian:* **Thiện Minh** (Nam · Bắc · điềm đạm lịch thiệp, hỗ trợ cả bản *Cậu chủ* & *Cô chủ*)
    - *Tổng tài Minh Triết:* **Đức Trí** (Nam · Nam · trầm sâu khí chất)
    - *Mèo Mochi Hoàng Thượng:* **Mỹ Duyên** (Nữ · Nam · dễ thương tinh nghịch) + **hiệu ứng `cat_meow.wav` / `cat_purr.wav`**
  - **Lớp 2 — Giọng đọc động ONNX đa nhân vật (`sherpa_onnx 2.0.4`):** Tùy chọn tải riêng để đọc tiêu đề To-do, ngày giờ & tên gọi tùy chỉnh bằng đúng giọng Nam/Nữ của từng nhân vật kèm bộ chuẩn hóa phát âm & ngắt nhịp tiếng Việt:
    - `vais1000_int8` (~21 MB, CC BY 4.0 — Nữ sáng cho Na & Mochi)
    - `altotram` (~61 MB, VoxCPM2/Lessac phi thương mại — Nữ trầm ấm cho Linh)
    - `diemdam` (~61 MB, VoxCPM2/Lessac phi thương mại — Nam điềm đạm cho Quản gia Sebastian)
    - `tramvang` (~61 MB, VoxCPM2/Lessac phi thương mại — Nam trầm vang cho Tổng tài Minh Triết)
- **Logo App cố định & Logo Thông báo động theo Pet:** Logo ứng dụng giữ nguyên biểu tượng bình minh ReDawn; icon thanh trạng thái và avatar thông báo đổi động theo từng Pet bạn chọn.
- **Giọng nói tiếng Việt Android & Chẩn đoán nhanh:** Hỗ trợ `TTS_SERVICE` trên Android 11+, chọn giọng nam/nữ tiếng Việt theo Persona, không bị nhạc nền/SFX tranh AudioFocus, kèm nút kiểm tra giọng đọc trong phần Giao diện & Cài đặt.
- **5 Cá tính Bạn đồng hành / Quản gia với Xưng hô theo Giới tính & Tuổi (phối tự do với 5 mẫu Pet hoặc ảnh từ máy):**
  - *Linh — Dịu dàng* · *Na — Nhí nhảnh* · *Quản gia Sebastian* (`Cậu chủ`/`Cô chủ`/`Ngài`/`Phu nhân`) · *Tổng tài Minh Triết* (luôn xưng `anh` – gọi `em`) · *Mèo Mochi Hoàng Thượng* (`Mochi` – `sen`).
- **Pet Overlay Trợ lý mini ngoài màn hình:** Chạm vào Pet mở menu nhanh gồm **Trò chuyện**, **Đọc việc**, **Focus 25p / Nghỉ 5p**, **Tâm trạng**, **Tick nhanh To-do**, **Mở app** và **Ẩn Pet**, vẫn phản hồi kể cả khi app chính ngủ nền.
- **Bảo mật & Riêng tư tuyệt đối:** 12 bảng SQLite (`drift`) lưu cục bộ trên máy, không tài khoản, không backend, không Firebase/Crashlytics, không gọi font qua mạng. Có **Xuất/Nhập sao lưu `.json`** và **Xóa sạch dữ liệu 1 chạm**.
- **On-Device Empathy Engine & Cozy Theme Engine:** 5 theme cài sẵn (*Kem Sáng Ấm*, *Đêm Mưa Lo-fi*, *Trà Matcha*, *Hoàng Hôn Pastel*, *Truyện Tranh Minimal*) + trình tạo Theme cá nhân.

---

## Tài liệu & Bộ nhớ Dành cho AI Agent
- **Điểm bắt đầu cho Coding Agent (trên mọi máy):** [`AGENT_MEMORY.md`](AGENT_MEMORY.md) và [`AGENTS.md`](AGENTS.md)
- **Đặc tả Tổng thể v2.0:** [`docs.md`](docs.md)
  - [`docs/01_architecture_and_data.md`](docs/01_architecture_and_data.md)
  - [`docs/02_empathy_engine_spec.md`](docs/02_empathy_engine_spec.md)
  - [`docs/03_companion_voice_and_overlay_spec.md`](docs/03_companion_voice_and_overlay_spec.md)
  - [`docs/04_ui_ux_and_theme_engine_spec.md`](docs/04_ui_ux_and_theme_engine_spec.md)
  - [`docs/05_development_roadmap_and_apk_plan.md`](docs/05_development_roadmap_and_apk_plan.md)

---

## Lệnh phát triển nhanh
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```
