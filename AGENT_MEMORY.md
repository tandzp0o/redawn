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
- `memory_revision`: `15`
- `project_version`: `0.7.0-beta` (`0.7.0+12`)
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn`
- `latest_release`: `v0.7.0-beta` (`https://github.com/tandzp0o/redawn/releases/tag/v0.7.0-beta`)
- `last_updated`: `2026-12-24`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`, 10.0s)
  - `flutter test`: **20/20 passed** (`empathy_engine_test.dart`, `theme_config_test.dart`, `comic_bubble_widget_test.dart`, `offline_ai_voice_test.dart`)
  - **15 Pet/Nhân vật tích hợp (124 PNG RGBA, `15.16 MB`):** 100% khung hình **Google Flow** — 14 nhân vật từ video **`Veo 3.1 - Lite` (720p)** + `cream_bunny` giữ nguyên tai cụp đầy đủ từ 2K `Nano Banana 3` (tất cả đủ trọn bộ 8 khóa: `idle`, `talk_small`, `talk_mid`, `talk`, `blink`, `wave`, `wink`, `avatar`).
  - **Google Flow credit còn lại:** tài khoản `/u/2/` (`PRO`, reset `09:58 vào 17 thg 1`) còn **`950 / 1.050 tín dụng`**!
  - 108/108 clip `.m4a` có envelope khẩu hình 30fps trong `assets/audio/voices/lip_sync.json` (`25.9 KB`).

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Sẵn sàng Android & iOS qua `core/adapters/` (`AlarmEngineAdapter`, `CompanionDisplayAdapter`).
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift`), có Export/Import `.json` (schema v3) và Wipe All Data.
3. **Empathy Engine 3 tầng cục bộ:** Lịch trình hằng ngày + Đường cơ sở cá nhân (EMA $\alpha=0.2$) + Trigger 2 chiều + phản hồi 1 chạm (`♡` / `×`).
4. **Hợp nhất Pet/Nhân vật × Giọng nói & Khóa Đồng bộ Tuyệt đối (`Strict Voice Sync`):**
   - `lib/core/services/voice_catalog.dart` (`kVoiceCatalog`): `5` Studio+ONNX, `4` ONNX thuần nhất, `6` mẫu `openbmb/VoxCPM2`.
   - `PetCustomizerSheet` gán giọng, `strictVoiceLock`, kiểu chuyển động và tên riêng cho từng Pet (Drift `schemaVersion = 3`: `UserProfiles.petCustomizationsJson`).
   - Khi `strictVoiceLock == true`: **KHÔNG BAO GIỜ** fallback sang `installedIds.first` hay `FlutterTts` robot; Overlay định tuyến phát lại về Main Isolate (`replay_audio`/`stop_audio`).
5. **60fps Anchored Anime Rig (100% Google Flow Art, KHÔNG nhún):**
   - Thân/vai/vị trí **đứng yên cố định 100%** (không bob/breath/sway/nod).
   - `PetCharacterView` (`IndexedStack` GPU cache, 7 slot: `0` `idle`, `1` `talk_small`, `2` `talk_mid`, `3` `talk`, `4` `blink`, `5` `wave`, `6` `wink`), điều khiển bằng `Ticker` 60/120fps đồng bộ `lip_sync.json` + `computeWavVisemeEnvelope` (WAV `sherpa_onnx`).
   - **15 Pet/Nhân vật built-in (đủ 8 asset khóa khung):**
     - Nhóm đầu (5): `gentle_female` (Linh), `cheerful_female` (Na), `attentive_butler` (Sebastian), `cold_ceo` (Minh Triết), `mochi_cat` (Mèo Mochi).
     - Nhóm 2 (4): `shiba_pup` (Cún Shiba Bơ), `cream_bunny` (Thỏ Kem Bông — 2K full tai cụp), `snow_fox` (Tiểu Hồ Ly Tuyết), `cozy_senior` (Học trưởng Minh Khang — đẩy kính).
     - Nhóm 3 (6 mới): `red_panda` (Gấu Đỏ Hạt Dẻ), `cloud_dragon` (Bé Rồng Mây), `cozy_penguin` (Cánh Cụt Pingu), `tea_maid` (Hầu gái Yến Nhi), `book_girl` (An Nhiên mọt sách), `sunny_junior` (Học đệ Minh Khôi).
   - Hỗ trợ upload Pet `.gif`/`.webp` nguyên bản qua `FilePicker.pickFiles(type: FileType.image)`.
6. **iPhone Liquid Glass Bubble UI:** `LiquidGlassBackdrop`, `GlassBubbleSurface`, `GlassFloatingNavBar`, `ComicSpeechBubble` kiểu bong bóng kính (6 theme built-in, gồm `aurora_glass`).
7. **Logo cố định + Thông báo động theo Pet:** 5 Pet chính có icon thông báo riêng, 10 Pet mở rộng fallback an toàn về `ic_notif_redawn`.

---

## 4. Verified Technical Pitfalls & Fixes (Đọc kỹ để không vấp lại)
- **Bug watermark `Veo` góc dưới phải (`extract_flow_video_assets.py`):** Mask cũ lẹm vào rìa tay áo/lông nhân vật. Đã sửa chỉ xóa `wm & near_bg & (green_excess > 10.0)` — KHÔNG đục góc nhân vật; với đốm sparkle tách rời (`tea_maid`), dùng lọc connected-component `< 400 px`.
- **Không tự vẽ miệng bằng Python:** Khẩu hình tự vẽ gây lệch nét vẽ so với AI frame. Dùng **Google Flow**: `Veo 3.1 - Lite` (set cùng ảnh cho `Bắt đầu` & `Kết thúc`, khóa tripod tĩnh) + `Nano Banana 3` (`0 tín dụng`!).
- **VoiceStudio (`debpalash/VoiceStudio`, `v0.6.2`, AGPL-3.0):** Chạy ngoài APK (PC này không có GPU NVIDIA — CPU `Ultra 7 265`, `32 GB RAM`, `C:` trống `40 GB`, `D:` trống `1.44 TB`). Không nhúng vào APK.
- **Flutter 3.50 Material & Plugins:** Dùng `package:material_ui/material_ui.dart`; `file_picker` v13.6.3 (`FilePicker.pickFiles`); giữ `android/app/src/main/res/raw/keep.xml`; cấm mở Drift SQLite trong Overlay Isolate; tắt `kotlin.incremental` & `lintVital*`; `compileSdk = 37`.

---

## 5. Current Ground-Truth File Map
- **Specs:** `docs.md`, `docs/01_architecture_and_data.md` .. `docs/05_development_roadmap_and_apk_plan.md`
- **Assets & Tools:** `assets/branding/`, `assets/pets/` (15 thư mục), `assets/fonts/`, `assets/audio/voices/{manifest.json,lip_sync.json,...}`, `tools/{extract_flow_video_assets.py,process_flow_new_pet.py,build_lip_sync_envelopes.py,generate_voices/}`
- **Core:** `lib/core/theme/`, `lib/core/data/seed_data.dart`, `lib/core/database/`, `lib/core/adapters/companion_display_adapter.dart`, `lib/core/services/{audio_agent_service.dart,voice_catalog.dart,voice_clip_registry.dart,offline_ai_voice_service.dart,notification_service.dart,media_storage.dart}`, `lib/core/providers/app_providers.dart`
- **Features:** `lib/features/{onboarding,home,alarm,companion,routine,empathy,overlay,theme_studio,test_lab}/`, `lib/features/overlay/widgets/{pet_character_view.dart,comic_speech_bubble.dart}`, `lib/features/companion/widgets/pet_customizer_sheet.dart`, `lib/features/empathy/persona_addressing.dart`
- **Tests:** `test/{empathy_engine_test.dart,theme_config_test.dart,comic_bubble_widget_test.dart,offline_ai_voice_test.dart}`

---

## 6. Completed Milestones
- **v0.1.0-alpha – v0.4.0-beta:** Spec v2.0, Drift v3, Alarm/Briefing, Overlay menu, R8 `keep.xml`, TTS fix, `sherpa_onnx` 2.0.4, 108 clip Studio + 12 mẫu `VoxCPM2`, Strict Voice Sync, iPhone Liquid Glass UI (`aurora_glass`).
- **v0.5.0-beta (`0.5.0+10`):** 60fps Anchored Anime Rig (`IndexedStack`), `lip_sync.json` (108/108 clip 30fps RMS+ZCR), `computeWavVisemeEnvelope`, broadcast Overlay.
- **v0.6.0-beta (`0.6.0+11`):** 5 nhân vật chính chuyển 100% Google Flow `Veo 3.1 - Lite` + 4 Pet 2K `Nano Banana 3` (`0 tín dụng`) + slot `wink` (slot `6`).
- **v0.7.0-beta (`0.7.0+12`):**
  - Nâng cấp 3/4 Pet nhóm 2 (`shiba_pup`, `snow_fox`, `cozy_senior`) lên video **`Veo 3.1 - Lite` (720p)** với cử chỉ tay/đẩy kính/vẫy chân (`cream_bunny` giữ trọn tai cụp từ 2K `Nano Banana 3`).
  - Tạo & tích hợp thêm **6 nhân vật/Pet mới 100% `Veo 3.1 - Lite`** (`red_panda`, `cloud_dragon`, `cozy_penguin`, `tea_maid`, `book_girl`, `sunny_junior`) — tổng **`15` Pet/Nhân vật** (124 PNG RGBA, `15.16 MB`).
  - Sửa bug mask xóa watermark `Veo` cắt góc tay áo/lông trong `tools/extract_flow_video_assets.py`.

---

## 7. Active Next Tasks (Theo thứ tự ưu tiên)
1. **Nhận feedback thực tế từ user trên `v0.7.0-beta`** (dàn 15 nhân vật Google Flow, tốc độ mở danh sách & mượt mà trên điện thoại).
2. **Tạo bộ thoại Studio riêng cho 10 Pet mở rộng** (ưu tiên nếu user muốn tải `VoiceStudio` về `D:\` tạo giọng mẫu rồi chạy `ReDawn_VoxCPM2_Colab_Pro.ipynb` + `tools/build_lip_sync_envelopes.py`).
3. **Tùy chọn tận dụng `950 tín dụng Google Flow` còn lại** cho video biểu cảm phụ (sleepy/chúc ngủ ngon, ăn mừng khi xong hết việc) hoặc tạo thêm nhân vật theo yêu cầu.

---

## 8. Cross-Machine Commands
```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
python tools\build_lip_sync_envelopes.py
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```