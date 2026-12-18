# ReDawn — Báo thức · To-do List · Bạn đồng hành Cozy

> **Ứng dụng thuần Flutter (100% Dart, sẵn sàng Android & iOS) · Phi thương mại · 100% Local-First · Zero Telemetry.**

ReDawn kết hợp **báo thức buổi sáng**, **danh sách việc cần làm** và **bạn đồng hành / quản gia AI** với **bong bóng thoại truyện tranh** nổi trên màn hình Android (`Pet Overlay`), bộ phân tích tâm lý 3 tầng chạy hoàn toàn cục bộ (học theo lịch trình & đường cơ sở cá nhân), cùng hệ thống Theme Cozy tùy chỉnh tự do.

---

## Điểm nổi bật (`v0.1.0-alpha`)
- **Bảo mật & Riêng tư tuyệt đối:** 12 bảng SQLite (`drift`) lưu cục bộ trên máy, không tài khoản, không backend, không Firebase/Crashlytics, không gọi font qua mạng. Có **Xuất/Nhập sao lưu `.json`** và **Xóa sạch dữ liệu 1 chạm**.
- **Pet Overlay Bong bóng Truyện tranh:** Nhân vật anime/chibi nhỏ gọn bám mép màn hình, bung thoại truyện tranh trỏ đuôi đúng hướng nhân vật; hỗ trợ 3 chế độ `Chỉ chữ` / `Chỉ âm thanh` / `Cả hai`.
- **4 Cá tính Bạn đồng hành / Quản gia (phối tự do với 5 mẫu Pet hoặc ảnh từ máy):**
  - *Bạn đồng hành Dịu dàng* (Mặc định) · *Bạn thân Nhí nhảnh* · *Quản gia Tận tâm* · *Tổng tài Lạnh lùng*
- **On-Device Empathy Engine:** Kết hợp **Lịch trình hằng ngày** + **Đường cơ sở cá nhân (EMA)** + **12 Trigger 2 chiều** (an ủi lúc mệt & khen thưởng lúc hoàn thành) + vòng học phản hồi 1 chạm (`♡` / `×`).
- **Cozy Theme Engine:** 5 theme cài sẵn (*Kem Sáng Ấm*, *Đêm Mưa Lo-fi*, *Trà Matcha*, *Hoàng Hôn Pastel*, *Truyện Tranh Minimal*) + trình tạo Theme cá nhân.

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
