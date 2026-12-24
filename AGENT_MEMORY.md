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
- `memory_revision`: `20`
- `project_version`: `0.9.0-beta` (`0.9.0+16`)
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn` (**PUBLIC** — bật để OTA update không cần token)
- `latest_release`: `v0.9.0-beta` (`https://github.com/tandzp0o/redawn/releases/tag/v0.9.0-beta`)
- `last_updated`: `2026-12-24`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `desktop_toolchain`: Visual Studio Community 2026 (`18.13.2`), Windows Developer Mode ON, đã cài sẵn ReDawn `v0.9.0-beta` tại `C:\Users\Ton\AppData\Local\ReDawn\redawn.exe` (+ shortcut Desktop & Start Menu).
- `voice_tools_local`:
  - **VoiceStudio `0.6.2`** đã cài đặt tại `C:\Users\Ton\AppData\Local\Programs\VoiceStudio\VoiceStudio.exe` (`234.9 MB`).
  - **VieNeu-TTS v3 Turbo local venv:** `D:\redawn-voice-lab\venv` (`vieneu 3.9.1`, RTF ≈ `0.34x` trên CPU, 25 giọng preset Nam/Nữ Bắc-Trung-Nam).
  - **Google Colab Pro notebook:** `tools/generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb` (đã sẵn sàng 6 Nam + 8 Nữ/Cute + Cell 5 Radio; trình duyệt Colab cần user đăng nhập/upload trực tiếp trong browser pane nếu muốn tạo thêm mẫu `VoxCPM2` 48 kHz).
  - **Google Flow credit còn lại:** `/u/2/` (`PRO`, reset `09:58 vào 17 thg 1`) còn **`950 / 1.050 tín dụng`**.
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`, 10.0s)
  - `flutter test`: **33/33 passed** (`app_update_service_test.dart`, `comic_bubble_widget_test.dart`, `empathy_engine_test.dart`, `offline_ai_voice_test.dart`, `radio_and_chat_test.dart`, `theme_config_test.dart`)
  - **Android Split APKs (v0.9.0+16):** `app-arm64-v8a-release.apk` (`104.64 MB`), `app-armeabi-v7a-release.apk` (`93.55 MB`).
  - **Windows Desktop Portable x64 (v0.9.0+16):** `ReDawn-v0.9.0-beta-windows-x64.zip` (`79.57 MB`), cài sẵn tại `%LOCALAPPDATA%\ReDawn\redawn.exe` (`INSTALLED_SMOKE_ALIVE=True`).

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Android, iOS & Windows Desktop qua `core/adapters/` và `DesktopWindowService`.
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift` **schema v4** — `ChatMessages` + cấu hình Radio BGM), OTA updater công khai qua GitHub Releases (giữ nguyên 100% dữ liệu khi nâng cấp đè).
3. **24fps Smooth Boomerang RGBA WebP Loops (15 Pets):**
   - Toàn bộ 15 nhân vật đã có `idle_loop.webp` & `talk_loop.webp` (`30` file, `13.75 MB`, `h=304, q=68`, 1.0× 24fps boomerang `seg + seg[-2:0:-1]`, sạch nền xanh & watermark Veo, `cream_bunny` nguyên tai 2K).
   - `PetCharacterView` ưu tiên phát thẳng 2 vòng lặp WebP trong `IndexedStack` + `RepaintBoundary` (tự fallback PNG khi thiếu file).
4. **Windows Transparent Pet + Manga `ComicSpeechBubble` Overlay:**
   - `DesktopOverlayPetShell` nền trong suốt 100% (`setFrameless(true)` + `hasShadow = false` + `backgroundColor = 0x00000000`), KHÔNG còn hộp chữ nhật; neo góc cố định khi bung **`ComicSpeechBubble`** và menu chuột phải `Tiện ích / Việc`.
5. **Đài phát thanh ReDawn (Cinema Editorial, 0 giật lag):**
   - **72 bản thu Radio liên tục 19–31s** (`9` giọng Studio × `8` chuyên đề, `8.37 MB`) kèm mốc phụ đề chính xác từng ms trong `assets/audio/voices/radio/radio_manifest.json`.
   - `AudioAgentService.playRadioEpisode` đồng bộ trực tiếp theo `_voicePlayer.positionStream` vào `ValueNotifier`; `RadioPlayerScreen` dựng lại đúng phong cách điện ảnh *Morning Radio* (`Download.mp4`) bằng `RepaintBoundary` + `ValueListenableBuilder`.
   - **4 bản BGM stereo mới** (`33–35s`, 128kbps AAC, circular reverb, felt-hammer piano/nylon guitar/rain Lo-Fi/celesta, `2.09 MB`) + chọn nhạc riêng từ máy.
6. **9 Giọng Studio Bắc–Trung–Nam (Nam & Nữ) + 81 Clip Tâm sự + ONNX Desktop Fix:**
   - 5 giọng gốc: `Ngọc Huyền` (`gentle_female`), `Trúc Ly` (`cheerful_female`), `Thiện Minh` (`attentive_butler`), `Đức Trí` (`cold_ceo_male`), `Mỹ Duyên` (`mochi_cat`).
   - 4 giọng mới (`v0.9.0`): **`Hải Đăng`** (`cozy_senior`, Nam·Bắc), **`Quang Sơn`** (`sunny_junior`, Nam·Trung), **`Ngọc Trân`** (`book_girl`, Nữ·Trung), **`Thục Đoan`** (`tea_maid`, Nữ·Nam).
   - Tổng **`340` file `.m4a` (`16.05 MB`)**, **`256` entries `manifest.json`**, **`72` Radio episodes**, **`81` clip `chat_*`**, **`340/340` envelopes trong `lip_sync.json` (`118.7 KB`)**.
   - `OfflineAiVoiceService.isSupported` đã mở cho **Windows / macOS / Linux** kèm bộ giải nén `.tar.bz2` chuẩn hóa đường dẫn Windows (`BZip2Decoder` + `TarDecoder`).

---

## 4. Verified Technical Pitfalls & Fixes
- **Đồng bộ version OTA bắt buộc:** Mỗi khi sửa `pubspec.yaml`, cập nhật `AppUpdateService.{currentVersion,currentBuildNumber,currentIsPrerelease}` (được khóa bởi `app_update_service_test.dart`).
- **Windows ONNX & transparent window:** `sherpa_onnx 2.0.4` hỗ trợ `sherpa-onnx-c-api.dll` trên Windows; `OfflineAiVoiceService` chuẩn hóa `/` và `\` khi giải nén `.tar.bz2`. Trong `DesktopOverlayPetShell`, không bọc `LiquidGlassBackdrop` để giữ DWM pass-through transparency sạch sẽ.
- **Asset folders Flutter:** Mọi thư mục con dưới `assets/audio/voices/` (gồm cả `radio/<persona_id>/`) đều đã khai báo tường minh trong `pubspec.yaml`.
- **Android ổn định:** Giữ `keep.xml`, `compileSdk = 37`, `REQUEST_INSTALL_PACKAGES` + `FileProvider`, tắt `kotlin.incremental` & `lintVital*`.

---

## 5. Current Ground-Truth File Map
- **Assets & Tools:** `assets/pets/<15>/{*.png,idle_loop.webp,talk_loop.webp}`, `assets/audio/bgm/*.m4a`, `assets/audio/voices/{manifest.json,lip_sync.json,<9_personas>/,radio/radio_manifest.json,radio/<9_personas>/,voxcpm2_samples/}`, `tools/{build_smooth_pet_loops.py,generate_cozy_bgm.py,build_lip_sync_envelopes.py,install_windows.ps1,generate_voices/generate_v090_audio_pack.py,generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb}`.
- **Core:** `lib/core/services/{app_update_service.dart,audio_agent_service.dart,desktop_window_service.dart,offline_ai_voice_service.dart,voice_catalog.dart,voice_clip_registry.dart}`, `lib/core/providers/app_providers.dart`.
- **Features:** `lib/app.dart`, `lib/features/overlay/{desktop_overlay_pet_shell.dart,overlay_app.dart,widgets/pet_character_view.dart,widgets/comic_speech_bubble.dart}`, `lib/features/radio/{radio_audio_registry.dart,radio_catalog.dart,radio_player_screen.dart}`, `lib/features/chat/{chat_engine_service.dart,companion_chat_screen.dart}`.
- **Tests:** `test/{app_update_service_test.dart,comic_bubble_widget_test.dart,empathy_engine_test.dart,offline_ai_voice_test.dart,radio_and_chat_test.dart,theme_config_test.dart}` (33 tests).

---

## 6. Completed Milestones
- **v0.1.0-alpha – v0.8.1-beta:** Pure Flutter, Drift v4, 15 Google Flow Pets, Liquid Glass UI, Overlay tự phát âm thanh & Strict Voice Lock, Fix 4-tab overlap, Online OTA Auto-Updater (Android APK + Windows EXE) trên repo Public.
- **v0.9.0-beta (`0.9.0+16`):**
  - 30 vòng lặp **WebP động 24fps RGBA** mượt tự nhiên (`13.75 MB`) thay thế chuyển PNG giật/tua nhanh.
  - Sửa lỗi **tải gói ONNX trên Windows Desktop** (mở `isSupported` desktop + bộ giải nén `.tar.bz2` chuẩn Windows).
  - **Windows Transparent Pet + Manga `ComicSpeechBubble` Overlay** giống hệt Android APK (bỏ hoàn toàn hộp chữ nhật).
  - **Đài phát thanh ReDawn cinema editorial** (`Download.mp4` style, 0 giật UI) với **72 bản thu liên tục 19–31s** + phụ đề chuẩn từng ms + **4 bản BGM stereo mới** (`2.09 MB`).
  - **Cài sẵn VoiceStudio `0.6.2`**, dựng **`D:\redawn-voice-lab\venv` (`vieneu 3.9.1`)**, thêm **4 giọng Studio mới Bắc–Trung–Nam** (tổng **9 giọng Studio, 340 clip `.m4a`, 81 clip `chat_*`**, 100% phủ `lip_sync.json`).

---

## 7. Active Next Tasks
1. **Nhận feedback thực tế từ user** sau khi test `v0.9.0-beta` (chuyển động 24fps WebP, Windows Pet trong suốt, Đài phát thanh cinema 20–31s, tải gói ONNX trên Windows và OTA update từ `v0.8.1-beta` lên `v0.9.0-beta`).
2. **Nếu user muốn thêm 6 mẫu giọng Nam `VoxCPM2` 48 kHz từ Colab Pro:** đăng nhập & tải notebook `tools/generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb` lên Colab để chạy Cell 3, rồi nạp vào `voxcpm2_samples/`.
3. **Tùy chọn mở rộng `VoiceStudio 0.6.2` hoặc `950 tín dụng Google Flow` còn lại** cho hiệu ứng biểu cảm phụ / nhân vật mới.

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
