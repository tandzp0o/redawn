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
- `memory_revision`: `22`
- `project_version`: `0.9.5-beta` (`0.9.5+17`)
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn` (**PUBLIC** — bật để OTA update không cần token)
- `latest_release`: `v0.9.5-beta` (`https://github.com/tandzp0o/redawn/releases/tag/v0.9.5-beta`)
- `last_updated`: `2026-12-24`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `desktop_toolchain`: Visual Studio Community 2026 (`18.13.2`), Windows Developer Mode ON, đã cài sẵn bản **`v0.9.5-beta`** tại `C:\Users\Ton\AppData\Local\ReDawn\redawn.exe` (+ shortcut Desktop & Start Menu, smoke-test `INSTALLED_SMOKE_ALIVE=True`).
- `voice_tools_local`:
  - **VoiceStudio `0.6.2`** tại `C:\Users\Ton\AppData\Local\Programs\VoiceStudio\VoiceStudio.exe` (`234.9 MB`).
  - **VieNeu-TTS v3 Turbo local venv:** `D:\redawn-voice-lab\venv` (`vieneu 3.9.1`, HF cache `D:\redawn-voice-lab\hf_cache`, 25 giọng preset Nam/Nữ Bắc–Trung–Nam).
  - **Google Colab Pro notebook:** `tools/generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb`.
  - **Google Flow credit còn lại:** `/u/2/` (`PRO`, reset `09:58 vào 17 thg 1`) còn **`950 / 1.050 tín dụng`**.
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`)
  - `flutter test`: **37/37 passed**
  - **Android Split APKs (`v0.9.5+17`):** `app-arm64-v8a-release.apk` (`145.07 MB` / `152,115,534 B`), `app-armeabi-v7a-release.apk` (`134.01 MB` / `140,521,176 B`).
  - **Windows Desktop Portable x64 (`v0.9.5+17`):** `ReDawn-v0.9.5-beta-windows-x64.zip` (`119.10 MB` / `124,887,626 B`, `1,467` files), đã cài đè tại `%LOCALAPPDATA%\ReDawn\redawn.exe`.

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Android, iOS & Windows Desktop qua `core/adapters/` và `DesktopWindowService`.
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift` **schema v4** — `ChatMessages` + Radio BGM + `beforeOpen` đồng bộ lại 9 `builtinPersonas` khi nâng cấp), OTA updater công khai qua GitHub Releases.
3. **Modular 6-Clip Pet Animation + Three-Kingdoms 2.5D ("ảnh 3D / FOS") Engine (`v0.9.5`):**
   - Đã xóa toàn bộ `30` vòng lặp monolithic cũ (`idle_loop.webp`, `talk_loop.webp`).
   - Toàn bộ **15 nhân vật × 6 clip WebP 24fps RGBA tách biệt = `90` file (`18.74 MB`)** trong `assets/pets/<pet_id>/segments/`: `seg_idle_breath.webp` (44f), `seg_blink.webp` (10f), `seg_smile.webp` (24f), `seg_head_tilt.webp` (28f), `seg_hand_action.webp` (36f), `seg_talk_loop.webp` (32f — chỉ miệng/hàm nói chuyện).
   - `PetMotionDirector` giải mã `ui.Codec` trực tiếp vào LRU cache (`max 3 pets`, ref-count an toàn), ghép clip kèm crossfade `110ms`, tự ngậm miệng khi `lipSync` im lặng `>= 165ms`, nhấp nháy & diễn xuất theo `emotionTag`.
   - `PetCharacterView` bọc sân khấu **2.5D Three-Kingdoms** 60fps (`Matrix4` perspective gimbal, nghiêng theo chuột/cảm ứng, bóng chiều sâu counter-parallax, bokeh light motes chỉ bật khi `showAmbientAura: true` trên Home/Radio/Empty Chat — giữ Overlay trong suốt tuyệt đối!).
4. **9 Giọng Studio & 9 Persona Đầy Đủ (396 template đời thường + 570 clip Tâm sự + 144 số Đài):**
   - **9 Studio Personas (`seed_data.dart` + `persona_scripts_expanded.json`):** `gentle_female` (*Ngọc Huyền*), `cheerful_female` (*Trúc Ly*), `attentive_butler` (*Thiện Minh* — đủ `cau_chu`/`co_chu`), `cold_ceo_male` (*Đức Trí*), `mochi_cat` (*Mỹ Duyên*), `cozy_senior` (*Hải Đăng*), `sunny_junior` (*Quang Sơn*), `book_girl` (*Ngọc Trân*), `tea_maid` (*Thục Đoan*).
   - **Phòng Tâm sự (`chat_catalog.json`):** **`10` biến thể giọng × `19` chủ đề × `3` lượt đối thoại tăng tiến = `570` clip `.m4a` khớp 100% từng chữ với bong bóng chat** + 3 tab lọc gợi ý (18 chip) + `emotionTag`.
   - **Đài phát thanh ReDawn (`radio_manifest.json`):** **`9` giọng Studio × `16` chuyên đề = `144` bản thu liên tục (`18.7–42.8s`, TB `28.4s`)**, phụ đề chuẩn ms, live `lipSyncNotifier`, **Đài liên tục (Auto-Next)**, `⏮/⏯/⏭`, lọc 4 kênh, **Hẹn giờ ngủ**.
   - Tổng **`1,201` file `.m4a` (`50.97 MB`)**, **`1,045` entries `manifest.json`**, **`1,201/1,201` (100%) phủ `lip_sync.json` (`389.7 KB`)**.
5. **Windows Transparent Pet + Comic Bubble Overlay & ONNX Desktop Fix:** Giữ nguyên từ `v0.9.0`.

---

## 4. Verified Technical Pitfalls & Fixes
- **Đồng bộ version OTA bắt buộc:** `pubspec.yaml` (`0.9.5+17`) ↔ `AppUpdateService` (`currentVersion = '0.9.5'`, `currentBuildNumber = 17`, `currentIsPrerelease = true`).
- **Build Windows cần `nuget.exe`:** Prepended từ thư mục scratch `win_tools` trước khi gọi `flutter build windows --release`.
- **Flutter `ImageCache` & one-shot WebP:** Luôn dùng `PetSegmentCache` (`rootBundle` + `ui.instantiateImageCodec`) cho 6 clip tách rời.
- **Tách biến thể `attentive_butler` trong `chat_catalog.json`:** 7 câu `turn 1` trung tính giới tính giống hệt văn bản giữa `cau_chu`/`co_chu`; `sendHeartToHeartMessage` phát thẳng `reply.audioAssetPath` nên luôn khớp 100%.

---

## 5. Current Ground-Truth File Map
- **Assets & Tools:** `assets/pets/<15>/{*.png,segments/seg_*.webp}`, `assets/audio/bgm/*.m4a`, `assets/audio/voices/{manifest.json,lip_sync.json,chat_catalog.json,persona_scripts_expanded.json,<9_personas>/,radio/radio_manifest.json,radio/<9_personas>/,voxcpm2_samples/}`, `tools/{build_modular_pet_segments.py,build_smooth_pet_loops.py,generate_cozy_bgm.py,build_lip_sync_envelopes.py,install_windows.ps1,generate_voices/build_v095_rich_voice_bank.py}`.
- **Core:** `lib/core/data/seed_data.dart`, `lib/core/database/app_database.dart`, `lib/core/services/{app_update_service.dart,audio_agent_service.dart,desktop_window_service.dart,offline_ai_voice_service.dart,voice_catalog.dart,voice_clip_registry.dart}`, `lib/core/providers/app_providers.dart`.
- **Features:** `lib/features/overlay/widgets/{pet_motion_director.dart,pet_character_view.dart,comic_speech_bubble.dart}`, `lib/features/empathy/{empathy_engine_service.dart,persona_addressing.dart}`, `lib/features/radio/{radio_audio_registry.dart,radio_catalog.dart,radio_player_screen.dart}`, `lib/features/chat/{chat_engine_service.dart,companion_chat_screen.dart}`, `lib/features/home/home_screen.dart`.
- **Tests (37):** `test/{app_update_service_test.dart,comic_bubble_widget_test.dart,empathy_engine_test.dart,modular_animation_test.dart,offline_ai_voice_test.dart,radio_and_chat_test.dart,theme_config_test.dart}`.

---

## 6. Completed Milestones
- **v0.1.0-alpha – v0.9.0-beta:** Pure Flutter, Drift v4, 15 Google Flow Pets, Liquid Glass UI, Overlay tự phát âm thanh & Strict Voice Lock, Online OTA (Android APK + Windows EXE), VoiceStudio `0.6.2`, `vieneu 3.9.1`, Windows transparent Pet + Comic Bubble, ONNX Desktop fix.
- **v0.9.5-beta (`0.9.5+17`, Released on GitHub + Installed Locally):**
  - 90 clip WebP 24fps RGBA tách biệt (`18.74 MB`) + **Three-Kingdoms 2.5D depth parallax rig** (`PetMotionDirector` + `PetCharacterView`), xóa 30 loop cũ.
  - 9 Studio personas đầy đủ (`396` template), anti-repeat rotation, DB `beforeOpen` sync.
  - **Phòng Tâm sự** `19` chủ đề × `3` lượt (`570` clip `.m4a` khớp 100% văn bản == âm thanh) + 3 tab lọc chip + biểu cảm `emotionTag`.
  - **Đài phát thanh ReDawn** `16` chuyên đề × `9` giọng = `144` bản thu liên tục (`18.7–42.8s`), Auto-Next, `⏮/⏯/⏭`, lọc 4 kênh, Hẹn giờ ngủ & live `lipSyncNotifier`.
  - Phủ `1,201/1,201` (100%) `lip_sync.json`; pass `flutter analyze` (0 issues) & `flutter test` (`37/37`); đã build, cài đè local Windows & phát hành GitHub Release `v0.9.5-beta`.

---

## 7. Active Next Tasks
1. **Nhận feedback thực tế từ user** sau khi tải & trải nghiệm `v0.9.5-beta` trên Android và Windows (chuyển động 6 clip tách biệt + 2.5D parallax, Phòng Tâm sự 570 clip khớp chữ, Đài phát thanh 144 số liên tục, OTA từ `v0.9.0-beta` lên `v0.9.5-beta`).
2. **Tinh chỉnh theo góp ý** (tốc độ cử chỉ/góc nghiêng 2.5D, nội dung thoại từng nhân vật, hoặc bổ sung nhân vật mới bằng `950` tín dụng Google Flow còn lại).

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
