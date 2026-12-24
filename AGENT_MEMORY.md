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
- `memory_revision`: `18`
- `project_version`: `0.8.0-beta` (`0.8.0+14`)
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn`
- `latest_release`: `v0.8.0-beta` (`https://github.com/tandzp0o/redawn/releases/tag/v0.8.0-beta`)
- `last_updated`: `2026-12-24`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `desktop_toolchain`: Visual Studio Community 2026 (`18.13.2`), Windows Developer Mode ON, `windows/` runner + `app_icon.ico`.
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`, 26.4s)
  - `flutter test`: **26/26 passed** (`comic_bubble_widget_test.dart`, `empathy_engine_test.dart`, `offline_ai_voice_test.dart`, `radio_and_chat_test.dart`, `theme_config_test.dart`)
  - **Android Split APKs (v0.8.0+14):** `app-arm64-v8a-release.apk` (`76.58 MB`), `app-armeabi-v7a-release.apk` (`65.46 MB`) — attached on GitHub Release `v0.8.0-beta`.
  - **Windows Desktop Portable x64 (v0.8.0+14):** `build\windows\x64\runner\Release\redawn.exe` compiled cleanly (`67.6s`), smoke-tested live (`SMOKE_ALIVE=True`, window title `'ReDawn — Bạn đồng hành & Đài phát thanh'`), packaged into `ReDawn-v0.8.0-beta-windows-x64.zip` (`51.6 MB`) & attached on GitHub Release `v0.8.0-beta`.
  - **VoiceStudio (Option C):** Đã tải bộ cài chính thức `D:\Downloads\VoiceStudio\VoiceStudio-0.6.2-win-x64.exe` (`168.81 MB`).
  - **Google Flow credit còn lại:** `/u/2/` (`PRO`, reset `09:58 vào 17 thg 1`) còn **`950 / 1.050 tín dụng`**.

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Android, iOS & Windows Desktop qua `core/adapters/` và `DesktopWindowService`.
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift` **schema v4** — thêm `ChatMessages` + cấu hình nhạc nền Radio), Export/Import `.json` (v4) & Wipe All Data.
3. **Đài phát thanh ReDawn (15–30s) + Nhạc nền êm dịu:**
   - 8 chuyên đề Radio (`morning_peace`, `midday_breathe`, `afternoon_recharge`, `work_overwhelmed`, `sad_comfort`, `milestone_celebrate`, `late_night_sleep`, `weekend_slow`) cá nhân hóa theo ngày/mùa, số việc còn lại và 5 phong cách nhân vật.
   - 4 bản BGM stereo gốc offline (`morning_piano.m4a`, `sunset_guitar.m4a`, `rain_lofi.m4a`, `night_musicbox.m4a`) + chọn file nhạc riêng từ máy (`.mp3`/`.wav`/`.m4a`, lưu vĩnh viễn qua `persistPickedAudio`) + thanh chỉnh âm lượng BGM.
4. **Phòng Trò chuyện Tâm sự nhiều lượt (`CompanionChatScreen`):**
   - 100% offline SQLite (`ChatMessages`), nhận diện 9 nhóm cảm xúc/tình huống tiếng Việt (`LocalChatEngineService`), trả lời nhiều câu tránh lặp lại, đọc bằng đúng giọng khóa, đính kèm micro-action 1 chạm (`Mở Đài 20s`, `Hít thở 4-7-8`, `Dời 2 việc nhẹ sang mai`, `Tập trung 15p`).
5. **Strict Single-Voice Lock & Overlay Tự Phát Audio (từ v0.7.1):**
   - Giọng Studio (`vn_*`), ONNX thuần (`onnx_*`) và `VoxCPM2` không bao giờ pha trộn lẫn nhau khi `strictVoiceLock == true`.
   - `OverlayPetApp` tự phát `.m4a` bằng `just_audio` + `lip_sync.json` 30fps (`playAudioInOverlay` một chủ phát).
6. **60fps Anchored Anime Rig (15 Google Flow Pets) + Liquid Glass UI:**
   - Fix triệt để thanh 4 tab che FAB/item cuối qua `GlassFloatingNavBar.clearanceFor(context, withFab: ...)` & `fabMarginFor(context)`.
   - Trên Windows Desktop / màn hình rộng (`width >= 860`): tự chuyển sang thanh điều hướng bên trái (Desktop Sidebar) + chế độ **Pet Mini góc màn hình (Always-on-top)** kéo thả tự do (`DesktopWindowService` + `window_manager 0.7.2` + `DragToMoveArea`).

---

## 4. Verified Technical Pitfalls & Fixes
- **Windows build prerequisites (`flutter build windows --release`):**
  1. Cần bật **Windows Developer Mode** (`ms-settings:developers`) để Flutter tạo plugin symlinks.
  2. Plugin `flutter_tts` cần `nuget.exe` trên `PATH` để tải C++/WinRT (`dist.nuget.org/win-x86-commandline/latest/nuget.exe`).
  3. Đã bảo vệ `windows/CMakeLists.txt` với `OR CMAKE_INSTALL_PREFIX MATCHES "^C:/Program Files"` để tránh lỗi `INSTALL.vcxproj` khi CMakeCache từng bị ngắt giữa chừng.
- **`window_manager 0.7.2` (`nativeapi`):** Import `package:window_manager/window_manager.dart` (`WindowManager.instance.getCurrent()`, `win.isAlwaysOnTop`, `win.setSize(size.toNative(), false)`, `DragToMoveArea`). Dùng `package:material_ui/material_ui.dart`.
- **`file_picker 13.6.3`:** `FilePicker.pickFiles(type: FileType.audio)` trả trực tiếp `List<PlatformFile>`.
- **Desktop Guards:** `alarm` chỉ chạy native trên Android/iOS → dùng Dart `Timer` checker trên Windows; `flutter_local_notifications` chỉ init trên Android/iOS; `just_audio_media_kit` chỉ bật `windows: true` nên không phình APK Android.
- **Giữ nguyên cấu hình Android ổn định:** `keep.xml`, `compileSdk = 37`, tắt `kotlin.incremental` & `lintVital*`, không mở Drift trong Overlay Isolate.

---

## 5. Current Ground-Truth File Map
- **Assets & Tools:** `assets/branding/`, `assets/pets/` (15 thư mục, 124 PNG), `assets/audio/bgm/` (4 stereo `.m4a` + `cozy_lofi_pad.wav`), `assets/audio/voices/` (108 clip + `lip_sync.json`), `tools/generate_cozy_bgm.py`, `tools/generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb` (14 giọng Nam/Nữ/Cute + Cell 5 Radio 15–30s).
- **Core:** `lib/core/database/{tables.dart,app_database.dart,app_database.g.dart}` (schema v4), `lib/core/theme/liquid_glass.dart`, `lib/core/adapters/{alarm_engine_adapter.dart,companion_display_adapter.dart}`, `lib/core/services/{audio_agent_service.dart,desktop_window_service.dart,media_storage.dart,notification_service.dart,offline_ai_voice_service.dart,voice_catalog.dart,voice_clip_registry.dart}`, `lib/core/providers/app_providers.dart`.
- **Features:** `lib/app.dart` (Mobile + Desktop Sidebar + `_DesktopMiniPetShell`), `lib/features/{home,alarm,companion,radio,chat,routine,empathy,overlay,theme_studio,onboarding,test_lab}/`.
- **Windows Runner:** `windows/` (`CMakeLists.txt`, `runner/main.cpp`, `runner/Runner.rc`, `runner/resources/app_icon.ico`).
- **Tests:** `test/{empathy_engine_test.dart,theme_config_test.dart,comic_bubble_widget_test.dart,offline_ai_voice_test.dart,radio_and_chat_test.dart}` (26 tests).

---

## 6. Completed Milestones
- **v0.1.0-alpha – v0.7.1-beta:** Pure Flutter, Drift v3, 15 Google Flow Pets (60fps Anchored Rig + `lip_sync.json`), 108 Studio clips + 12 VoxCPM2 samples, Liquid Glass UI, Overlay tự phát âm thanh & Strict Single-Voice Lock.
- **v0.8.0-beta (`0.8.0+14`):**
  - Fix triệt để thanh 4 tab che FAB (`Thêm việc`/`Thêm báo thức`) và mục cuộn cuối trên cả 4 tab.
  - Thêm **Đài phát thanh ReDawn (15–30s)** với 8 chuyên đề + 4 bản nhạc nền stereo offline + chọn nhạc riêng từ máy (`.mp3`/`.wav`/`.m4a`) + thanh chỉnh âm lượng BGM.
  - Thêm **Phòng Trò chuyện Tâm sự nhiều lượt** lưu 100% cục bộ (`Drift v4` `ChatMessages`) kèm 7 chip cảm xúc, 4 micro-action (Đài 20s, Thở 4-7-8, Dời 2 việc nhẹ, Tập trung 15p) và mở rộng kho thoại `seed_data.dart`.
  - Nâng cấp `ReDawn_VoxCPM2_Colab_Pro.ipynb` lên **14 mẫu giọng Nam + Nữ + Cute** + **Cell 5 xuất trọn bộ Đài phát thanh 15–30s** + tải sẵn bộ cài `VoiceStudio-0.6.2-win-x64.exe` (Hướng C).
  - Biên dịch, smoke-test & phát hành thành công bản **Windows Desktop Portable x64 (`ReDawn-v0.8.0-beta-windows-x64.zip`, `51.6 MB`)** có Desktop Sidebar + Pet Mini Always-on-top kéo thả góc màn hình song song với Android Split APKs.

---

## 7. Active Next Tasks
1. **Nhận feedback thực tế từ user trên cả Android APK và Windows `.exe` (`v0.8.0-beta`).**
2. **Tạo thêm giọng Nam & gói Radio 15–30s mới bằng Colab Pro (`ReDawn_VoxCPM2_Colab_Pro.ipynb` Cell 3–5) / VoiceStudio** và nạp vào `assets/audio/voices/`.
3. **Tận dụng `950 tín dụng Google Flow` còn lại** khi user muốn thêm nhân vật hoặc biểu cảm mới.

---

## 8. Cross-Machine Commands
```powershell
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter build apk --release --split-per-abi
flutter build windows --release
```
