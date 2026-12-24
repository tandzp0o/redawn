# ReDawn — AGENT MEMORY (Single Source of Truth Snapshot)

> **Cảnh báo cho Agent:** Đây là **bản chụp trạng thái chuẩn duy nhất (SSOT)** của dự án. Không dùng trí nhớ mơ hồ từ phiên chat cũ; chỉ tin vào file thực tế trên đĩa, `git log` và thông tin đã xác minh dưới đây.

---

## 1. [CONTEXT HARD-RESET & ANTI-HALLUCINATION PROTOCOL]

### A. Khi người dùng nói: *"Hãy đọc file memory để tiếp tục"* (sau khi pull từ máy khác)
1. **Xóa sạch ngữ cảnh cũ:** Bỏ qua mọi giả định từ chat trước.
2. **Đồng bộ & Kiểm tra đĩa:** Chạy `git pull origin main`, `git status`, `git log -n 8 --oneline`.
3. **Thứ tự chân lý (Ground Truth Priority):**
   - **(1) Code thực tế trên đĩa & `git HEAD`** → **(2) `AGENT_MEMORY.md` (file này)** → **(3) `docs.md` & `docs/*.md`**.
   - Nếu có sai lệch giữa file này và code trên đĩa, **tin code trên đĩa** và cập nhật lại file này.

### B. Khi người dùng nói: *"Cập nhật memory và push"* (sau khi làm xong việc)
1. Chạy `flutter analyze` (bắt buộc 0 issues) và `flutter test` (bắt buộc pass 100%).
2. **GHI ĐÈ (REPLACE, không append dài dòng)** toàn bộ file này: tăng `memory_revision`, gom việc xong vào `Completed Milestones`, giữ file **dưới 220 dòng**.
3. Chia commit rõ ràng theo Conventional Commits trên **nhánh duy nhất `main`**, rồi `git push origin main`.

### C. Quy tắc Chống Ảo giác (Anti-Hallucination Rules)
- Tuyệt đối không bịa tên file, symbol, kết quả test hay lệnh chưa chạy.
- Đối chiếu API package trong pub cache trước khi viết code.
- **Thành phần CẤM tái đưa vào dự án:** Firebase Analytics/Crashlytics, `edge-tts`, tự viết service báo thức Kotlin thủ công, `google_fonts` tải mạng lúc runtime, thu thập dữ liệu người dùng.

---

## 2. Sync Metadata
- `memory_revision`: `19`
- `project_version`: `0.8.1-beta` (`0.8.1+15`)
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn` (**PUBLIC** — bật từ v0.8.1 theo yêu cầu user để OTA update không cần token)
- `latest_release`: `v0.8.1-beta` (`https://github.com/tandzp0o/redawn/releases/tag/v0.8.1-beta`)
- `last_updated`: `2026-12-24`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `desktop_toolchain`: Visual Studio Community 2026 (`18.13.2`), Windows Developer Mode ON, đã cài đặt ReDawn sẵn trên máy tại `C:\Users\Ton\AppData\Local\ReDawn\redawn.exe` (+ shortcut Desktop & Start Menu).
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`, 7.6s)
  - `flutter test`: **30/30 passed** (`app_update_service_test.dart`, `comic_bubble_widget_test.dart`, `empathy_engine_test.dart`, `offline_ai_voice_test.dart`, `radio_and_chat_test.dart`, `theme_config_test.dart`)
  - **Android Split APKs (v0.8.1+15):** `app-arm64-v8a-release.apk` (`76.64 MB`), `app-armeabi-v7a-release.apk` (`65.59 MB`).
  - **Windows Desktop Portable x64 (v0.8.1+15):** `ReDawn-v0.8.1-beta-windows-x64.zip` (`51.86 MB`); đã cài đặt tại `%LOCALAPPDATA%\ReDawn\redawn.exe` và smoke-test thành công (`INSTALLED_SMOKE_ALIVE=True`).
  - **VoiceStudio (Option C):** `D:\Downloads\VoiceStudio\VoiceStudio-0.6.2-win-x64.exe` (`168.81 MB`).
  - **Google Flow credit còn lại:** `/u/2/` (`PRO`, reset `09:58 vào 17 thg 1`) còn **`950 / 1.050 tín dụng`**.

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Android, iOS & Windows Desktop qua `core/adapters/` và `DesktopWindowService`.
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift` **schema v4** — thêm `ChatMessages` + cấu hình nhạc nền Radio), Export/Import `.json` (v4) & Wipe All Data.
3. **Cập nhật trực tuyến (Online OTA Self-Updater — mới ở v0.8.1):**
   - Kiểm tra công khai qua GitHub Releases API (`https://api.github.com/repos/tandzp0o/redawn/releases?per_page=12`, đọc cả `-beta` lẫn stable, bỏ qua draft), tự kiểm tra ngầm lúc mở app (im lặng nếu offline) + nút kiểm tra thủ công trong `Giao diện & Cài đặt` (`AppUpdateCard`) + banner gọn trên `HomeScreen` (`AppUpdateBanner`).
   - **Android:** tự truy vấn `Build.SUPPORTED_ABIS` qua `MethodChannel('com.redawn.app/updater')`, tải đúng split APK (`arm64-v8a` / `armeabi-v7a`), mở trình cài đặt Android gốc qua `androidx.core.content.FileProvider` + `REQUEST_INSTALL_PACKAGES` (cập nhật đè giữ nguyên 100% SQLite).
   - **Windows:** tự tải `ReDawn-vX.Y.Z-windows-x64.zip`, giải nén bằng `archive` trong isolate, chạy script PowerShell tách tiến trình đợi `redawn.exe` thoát → ghi đè sạch vào thư mục cài đặt (`%LOCALAPPDATA%\ReDawn\`) → tự khởi động lại bản mới (giữ nguyên 100% dữ liệu người dùng).
4. **Đài phát thanh ReDawn (15–30s) & Phòng Tâm sự nhiều lượt:**
   - 8 chuyên đề Radio + 4 bản BGM stereo offline + chọn nhạc riêng `.mp3`/`.wav`/`.m4a`.
   - Chat nhiều lượt offline SQLite (`ChatMessages`), 9 nhóm cảm xúc tiếng Việt, 4 micro-action 1 chạm (Đài 20s, Thở 4-7-8, Dời 2 việc nhẹ, Tập trung 15p).
5. **Strict Single-Voice Lock, Overlay Tự Phát Audio & 15 Google Flow Pets (60fps):**
   - Khóa thuần 1 engine giọng, `OverlayPetApp` tự phát `.m4a` + `lip_sync.json` 30fps.
   - Fix thanh 4 tab che FAB/item cuối + giao diện Windows Desktop Sidebar & **Pet Mini Always-on-Top**.

---

## 4. Verified Technical Pitfalls & Fixes
- **Đồng bộ version OTA bắt buộc:** Khi nâng phiên bản trong `pubspec.yaml`, PHẢI cập nhật đồng bộ `AppUpdateService.currentVersion`, `currentBuildNumber`, `currentIsPrerelease` (có unit test `app_update_service_test.dart` khóa cứng, không thể quên!).
- **Android OTA APK:** Cần giữ `<uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES" />`, `FileProvider` (`${applicationId}.updater.fileprovider`) trỏ `@xml/update_file_paths`, và `MainActivity.kt` channel `com.redawn.app/updater`.
- **Windows build & install:** Cần Developer Mode + `nuget.exe` trên `PATH` cho `flutter_tts`; `windows/CMakeLists.txt` đã chặn lỗi stale `C:/Program Files`; cài đặt vào `%LOCALAPPDATA%\ReDawn` qua `tools/install_windows.ps1` để tự cập nhật không cần quyền Admin UAC.
- **Flutter 3.50 & Plugins:** Dùng `package:material_ui/material_ui.dart`; `window_manager 0.7.2` (`nativeapi`); `file_picker 13.6.3` trả `List<PlatformFile>`; giữ `keep.xml`, `compileSdk = 37`, tắt `kotlin.incremental` & `lintVital*`.

---

## 5. Current Ground-Truth File Map
- **Assets & Tools:** `assets/branding/`, `assets/pets/` (15 thư mục), `assets/audio/bgm/` (4 stereo `.m4a`), `assets/audio/voices/` (108 clip + `lip_sync.json`), `tools/{generate_cozy_bgm.py,install_windows.ps1,generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb}`.
- **Core:** `lib/core/database/` (v4), `lib/core/theme/liquid_glass.dart`, `lib/core/adapters/`, `lib/core/services/{app_update_service.dart,audio_agent_service.dart,desktop_window_service.dart,media_storage.dart,notification_service.dart,offline_ai_voice_service.dart,voice_catalog.dart,voice_clip_registry.dart}`, `lib/core/providers/app_providers.dart`.
- **Android Updater:** `android/app/src/main/{AndroidManifest.xml,res/xml/update_file_paths.xml,kotlin/com/redawn/redawn/MainActivity.kt}`.
- **Features:** `lib/app.dart`, `lib/features/{home,alarm,companion,radio,chat,routine,empathy,overlay,theme_studio,onboarding,test_lab}/`, `lib/features/theme_studio/widgets/app_update_card.dart`.
- **Tests:** `test/{app_update_service_test.dart,empathy_engine_test.dart,theme_config_test.dart,comic_bubble_widget_test.dart,offline_ai_voice_test.dart,radio_and_chat_test.dart}` (30 tests).

---

## 6. Completed Milestones
- **v0.1.0-alpha – v0.8.0-beta:** Pure Flutter, Drift v4, 15 Google Flow Pets (60fps + `lip_sync.json`), 108 Studio clips, Strict Voice Lock, Overlay tự phát âm thanh, Fix 4-tab overlap, Đài phát thanh 15–30s + 4 BGM stereo + chọn nhạc riêng, Phòng Tâm sự nhiều lượt, Colab Pro 14 giọng Nam/Nữ + Radio, Windows Desktop + Pet Mini Always-on-Top.
- **v0.8.1-beta (`0.8.1+15`):**
  - Chuyển repo `tandzp0o/redawn` sang **Public** theo xác nhận user để cập nhật trực tuyến không cần token.
  - Xây dựng hoàn chỉnh **Online OTA Self-Updater** (`AppUpdateService` + `AppUpdateBanner` + `AppUpdateCard`) cho cả **Android `.apk`** (tự chọn đúng ABI + `FileProvider` installer) lẫn **Windows `.exe`** (tự tải `.zip`, giải nén, ghi đè nguyên vị trí & tự khởi động lại).
  - Tạo [tools/install_windows.ps1](tools/install_windows.ps1) và cài đặt sẵn ReDawn `v0.8.1-beta` lên máy Windows (`%LOCALAPPDATA%\ReDawn\redawn.exe` + shortcut Desktop & Start Menu).

---

## 7. Active Next Tasks
1. **Kiểm thử luồng cập nhật thực tế ở lần release kế tiếp (`v0.8.2-beta` / `v0.9.0`)** từ chính bản `v0.8.1-beta` đang cài sẵn trên điện thoại và máy Windows này.
2. **Tạo thêm giọng Nam & gói Radio 15–30s mới bằng Colab Pro (`ReDawn_VoxCPM2_Colab_Pro.ipynb` Cell 3–5) / VoiceStudio** và nạp vào `assets/audio/voices/`.
3. **Tận dụng `950 tín dụng Google Flow` còn lại** nếu muốn mở rộng nhân vật/biểu cảm.

---

## 8. Cross-Machine Commands
```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
flutter build windows --release
powershell -ExecutionPolicy Bypass -File tools\install_windows.ps1
```
