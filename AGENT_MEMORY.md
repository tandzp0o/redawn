# ReDawn — AGENT MEMORY (Single Source of Truth Snapshot)

> **Cảnh báo cho Agent:** Đây là **bản chụp trạng thái chuẩn duy nhất (SSOT)** của dự án. Không dùng trí nhớ mơ hồ từ phiên chat cũ; chỉ tin vào file thực tế trên đĩa, `git log` và thông tin đã xác minh dưới đây.

---

## 1. [CONTEXT HARD-RESET & ANTI-HALLUCINATION PROTOCOL]

### A. Khi người dùng nói: *"Hãy đọc file memory để tiếp tục"* (sau khi pull từ máy khác)
1. **Xóa sạch ngữ cảnh cũ:** Bỏ qua mọi giả định từ chat trước.
2. **Đồng bộ & Kiểm tra đĩa:** Chạy `git pull origin main` (nếu có remote), `git status`, `git log -n 8 --oneline`.
3. **Thứ tự chân lý (Ground Truth Priority):**
   - **(1) Code thực tế trên đĩa & `git HEAD`** → **(2) `AGENT_MEMORY.md` (file này)** → **(3) `docs.md` & `docs/*.md`**.
   - Nếu có sai lệch giữa file này và code trên đĩa, **tin code trên đĩa** và cập nhật lại file này.

### B. Khi người dùng nói: *"Cập nhật memory và push"* (sau khi làm xong việc)
1. Chạy `flutter analyze` (bắt buộc 0 issues) và `flutter test` (bắt buộc pass 100%).
2. **GHI ĐÈ (REPLACE, không append dài dòng)** toàn bộ các mục dưới đây theo trạng thái mới nhất:
   - Tăng `memory_revision`, cập nhật `last_updated`, `last_verified`.
   - Gom việc đã xong vào `Completed Milestones`, cập nhật `Active Next Tasks` và `Current Ground-Truth File Map`.
   - Giữ tổng dung lượng `AGENT_MEMORY.md` **dưới 220 dòng** để nạp ngữ cảnh nhanh, không gây nhiễu/ảo giác.
3. Chia commit theo từng feature trên **nhánh duy nhất `main`**, mô tả rõ từng commit, rồi `git push origin main`.

### C. Quy tắc Chống Ảo giác (Anti-Hallucination Rules)
- Tuyệt đối không bịa tên file, symbol, kết quả test hay lệnh chưa chạy.
- Trước khi dùng API của package bên thứ 3, đối chiếu phiên bản trong `pubspec.lock` / pub cache.
- **Thành phần CẤM tái đưa vào dự án:** Firebase Analytics/Crashlytics, `edge-tts`, tự viết service báo thức Kotlin thủ công, `google_fonts` tải mạng lúc runtime, thu thập dữ liệu người dùng.

---

## 2. Sync Metadata
- `memory_revision`: `2`
- `project_version`: `0.1.0-alpha`
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn`
- `latest_release`: `v0.1.0-alpha` (`https://github.com/tandzp0o/redawn/releases/tag/v0.1.0-alpha`)
- `last_updated`: `2026-12-18`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`)
  - `flutter test`: **7/7 passed** (`empathy_engine_test.dart`, `theme_config_test.dart`, `comic_bubble_widget_test.dart`)
  - Release APKs built: `app-arm64-v8a-release.apk` (25.89 MB), `app-release.apk` (65.41 MB)

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Sẵn sàng Android & iOS qua `core/adapters/` (`AlarmEngineAdapter`, `CompanionDisplayAdapter`).
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift`), có Export/Import `.json` và Wipe All Data.
3. **Empathy Engine 3 tầng cục bộ:** Lịch trình hằng ngày + Đường cơ sở cá nhân (EMA $\alpha=0.2$) + 12 Trigger 2 chiều + phản hồi 1 chạm (`♡` / `×`).
4. **Giọng nói 100% AI Mã nguồn mở miễn phí:** Phase 1 dùng `flutter_tts` + nhạc nền lo-fi ducking 14%; Phase 2 chạy **F5-TTS tiếng Việt** (clip Opus) + **`sherpa_onnx`** (Piper VITS offline).
5. **Hệ thống Cá tính Bạn đồng hành / Quản gia:** Tách rời `Theme × Persona × Pet` (4 Persona khởi đầu + 5 Pet Nano Banana + tự chọn ảnh máy).
6. **UI Cozy 60/120fps & Comic Pet Overlay:** Font offline (`BeVietnamPro`, `Nunito`, `PatrickHand`), không `BackdropFilter` nặng; Overlay 3 chế độ (`text_only`, `sound_only`, `both`).

---

## 4. Verified Technical Pitfalls & Fixes (Đọc kỹ để không vấp lại)
- **Flutter 3.50 Material:** Dùng `package:material_ui/material_ui.dart` (`material_ui: ^1.14.0` trong `pubspec.yaml`), KHÔNG import `package:flutter/material.dart` (bị deprecated info).
- **`file_picker` v13.6.3:** Dùng `FilePicker.pickFiles(...)` (static method trả `Future<List<PlatformFile>>`), KHÔNG dùng `FilePicker.platform.pickFiles()`.
- **`flutter_local_notifications` v23.2.0:** `initialize(settings: ...)` và `show(id: ..., ...)` dùng **named parameters**. Cần `isCoreLibraryDesugaringEnabled = true` (`desugar_jdk_libs:2.1.4`).
- **`alarm` v5.15.0:** `AlarmSet` import từ `package:alarm/utils/alarm_set.dart`. `VolumeSettings.fade(...)` KHÔNG đặt `const`.
- **`flutter_overlay_window` v1.0.2:**
  - `@pragma('vm:entry-point') void overlayMain()` phải đặt tại `lib/main.dart`.
  - Overlay Isolate (`overlay_app.dart`) **CẤM mở Drift SQLite**; nhận payload JSON qua `shareData` / `overlayListener`. Kích thước `showOverlay`/`resizeOverlay` tính bằng **dp**.
- **Windows Kotlin Gradle lock:** `android/gradle.properties` đã bật `kotlin.incremental=false` và `kotlin.incremental.useClasspathSnapshot=false` để tránh lỗi khóa `.tab`. `compileSdk = 37`.

---

## 5. Current Ground-Truth File Map
- **Specs:** `docs.md`, `docs/01_architecture_and_data.md` .. `docs/05_development_roadmap_and_apk_plan.md`
- **Assets & Tools:** `assets/pets/{gentle_female,cheerful_female,attentive_butler,cold_ceo,mochi_cat}/`, `assets/fonts/` (`BeVietnamPro`, `Nunito-Variable`, `PatrickHand`), `assets/audio/{rings,bgm,sfx}/`, `tools/process_pet_assets.py`, `tools/generate_starter_audio.py`
- **Core:** `lib/core/theme/` (`redawn_theme_tokens.dart`, `builtin_themes.dart`), `lib/core/data/seed_data.dart`, `lib/core/database/` (`tables.dart`, `app_database.dart`, `app_database.g.dart`), `lib/core/adapters/` (`alarm_engine_adapter.dart`, `companion_display_adapter.dart`), `lib/core/services/audio_agent_service.dart`, `lib/core/providers/app_providers.dart`
- **Features:** `lib/features/{onboarding,home,alarm,companion,routine,empathy,overlay,theme_studio,test_lab}/`, `lib/app.dart`, `lib/main.dart`
- **Tests:** `test/empathy_engine_test.dart`, `test/theme_config_test.dart`, `test/comic_bubble_widget_test.dart`

---

## 6. Completed Milestones
- **Phase 0 & Phase 1 (`v0.1.0-alpha`):** Hoàn tất bộ spec v2.0, cài đặt môi trường Flutter 3.50.3 + Android SDK, tạo 6 ảnh Pet anime Nano Banana tách nền, font & audio cozy offline, Drift DB 12 bảng, Theme Engine 5 theme + Custom Editor, Empathy Engine 3 tầng, Alarm + Morning Briefing, Android Comic Pet Overlay, Test Lab, 7/7 tests pass, build thành công APK release đầu tiên.

---

## 7. Active Next Tasks (Theo thứ tự ưu tiên)
1. **Nhận feedback bản APK `v0.1.0-alpha`** từ quá trình dùng thử thực tế của user trên điện thoại Android (UI/UX, kích thước & độ mượt Pet Overlay, chuông báo thức, lời thoại 4 Persona).
2. **Phase 2 (`v0.2.0-beta`):**
   - Tinh chỉnh UI/Overlay/Báo thức theo góp ý thực tế từ v0.1.
   - Xây script `tools/generate_voices/` dùng **F5-TTS tiếng Việt** sinh full 100–150 clip truyền cảm mỗi Persona (nén Opus 32–48kbps, `-16 LUFS`).
   - Tích hợp **`sherpa_onnx`** (Piper VITS offline) đọc động tên & To-do trong Morning Briefing.
3. **Phase 3 (`v0.3.0-rc`):** Kho tải gói tĩnh 1 chiều (`catalog.json` trên GitHub Releases / R2) & i18n (`vi`, `en`, `ja`, `zh`).

---

## 8. Cross-Machine Commands
```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```
