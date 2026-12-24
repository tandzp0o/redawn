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
- `memory_revision`: `16`
- `project_version`: `0.7.1-beta` (`0.7.1+13`)
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn`
- `latest_release`: `v0.7.1-beta` (`https://github.com/tandzp0o/redawn/releases/tag/v0.7.1-beta`)
- `last_updated`: `2026-12-24`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`, 9.2s)
  - `flutter test`: **21/21 passed** (`empathy_engine_test.dart`, `theme_config_test.dart`, `comic_bubble_widget_test.dart`, `offline_ai_voice_test.dart`)
  - **15 Pet/Nhân vật (124 PNG RGBA, `15.16 MB`):** 100% Google Flow (`14` từ `Veo 3.1 - Lite` 720p + `cream_bunny` từ 2K `Nano Banana 3` full tai cụp).
  - **Google Flow credit còn lại:** `/u/2/` (`PRO`, reset `09:58 vào 17 thg 1`) còn **`950 / 1.050 tín dụng`**.
  - 108/108 clip `.m4a` có envelope khẩu hình 30fps trong `assets/audio/voices/lip_sync.json` (`25.9 KB`).

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Sẵn sàng Android & iOS qua `core/adapters/` (`AlarmEngineAdapter`, `CompanionDisplayAdapter`).
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift`), có Export/Import `.json` (schema v3) và Wipe All Data.
3. **Empathy Engine 3 tầng cục bộ:** Lịch trình hằng ngày + Đường cơ sở cá nhân (EMA $\alpha=0.2$) + Trigger 2 chiều + phản hồi 1 chạm (`♡` / `×`).
4. **Hợp nhất Pet × Giọng nói & Khóa Thuần 1 Engine (`Strict Voice Lock`, fix triệt để ở v0.7.1):**
   - `VoiceClipRegistry.findClipForVoice()` & `AudioAgentService.speakWithVoice()`:
     - **Giọng Studio (`vn_*`, 15 tình huống offline):** khi `strictVoiceLock == true`, CHỈ phát clip của đúng `studioPersonaId` (đúng `preferredVariant`: `co_chu`/`cau_chu`/`anh_em`/`mochi_sen`/`default`), **TUYỆT ĐỐI KHÔNG** rơi sang `sherpa_onnx` hay `FlutterTts` khác giọng (kể cả trong `MorningBriefing` lẫn nút test giọng `speakDiagnosticSample`).
     - **Giọng ONNX thuần (`onnx_*`):** 100% văn bản động đọc bằng đúng 1 model neural `voice.onnxPackId`.
     - **Giọng mẫu `VoxCPM2`:** khóa cứng đúng `previewAssetPath` khi `strictVoiceLock == true`.
   - **Overlay tự phát âm thanh trực tiếp (`OverlayPetApp`):** có `just_audio` (`AudioPlayer`) + `VoiceClipRegistry` + `lip_sync.json` riêng ngay trong Overlay Isolate. Main Isolate gắn `audioAssetPath` + `playAudioInOverlay: true` (một chủ phát duy nhất, không vọng đôi, vẫn có tiếng + nhép miệng 60fps kể cả khi app chính ở nền/tạm dừng).
5. **60fps Anchored Anime Rig (100% Google Flow Art, KHÔNG nhún):**
   - `PetCharacterView` (`IndexedStack` GPU cache, 7 slot: `idle`, `talk_small`, `talk_mid`, `talk`, `blink`, `wave`, `wink`), 15 Pet built-in (`gentle_female`, `cheerful_female`, `attentive_butler`, `cold_ceo`, `mochi_cat`, `shiba_pup`, `cream_bunny`, `snow_fox`, `cozy_senior`, `red_panda`, `cloud_dragon`, `cozy_penguin`, `tea_maid`, `book_girl`, `sunny_junior`).
   - Hỗ trợ upload Pet `.gif`/`.webp` nguyên bản qua `FilePicker.pickFiles(type: FileType.image)`.
6. **iPhone Liquid Glass Bubble UI:** `LiquidGlassBackdrop`, `GlassBubbleSurface`, `GlassFloatingNavBar`, `ComicSpeechBubble` (6 theme built-in, gồm `aurora_glass`).
7. **Logo cố định + Thông báo động theo Pet:** 5 Pet chính có icon riêng, 10 Pet mở rộng fallback `ic_notif_redawn`.

---

## 4. Verified Technical Pitfalls & Fixes (Đọc kỹ để không vấp lại)
- **Không định tuyến audio Studio qua Main Isolate khi Overlay đang mở:** Android tạm dừng Main Isolate lúc chạy nền → Overlay im lặng nếu chỉ gửi `replay_audio`. Giải pháp v0.7.1: phát `.m4a` trực tiếp bằng `just_audio` ngay trong `OverlayPetApp` với cờ `playAudioInOverlay` một chủ phát.
- **Không pha Studio + ONNX dưới 1 `VoiceProfile` khi bật `strictVoiceLock`:** Nếu câu động miss `manifest.json` rồi fallback sang `sherpa_onnx` (`Altotram`/`VAIS`/`Điềm Đạm`/`Trầm Vang`), cùng 1 nhân vật sẽ nói 2 chất giọng khác hẳn nhau. Giải pháp v0.7.1: khóa thuần 1 engine + chặn fallback ở đoạn To-do trong `MorningBriefing` (`allowTriggerFallback: false`).
- **Watermark `Veo` góc dưới phải (`extract_flow_video_assets.py`):** Chỉ xóa `wm & near_bg & (green_excess > 10.0)`; đốm sparkle tách rời lọc bằng connected-component `< 400 px`.
- **VoiceStudio (`debpalash/VoiceStudio`, `v0.6.2`, AGPL-3.0):** Chỉ dùng ngoài APK (máy này CPU `Ultra 7 265`, `32 GB RAM`, không NVIDIA GPU).
- **Flutter 3.50 Material & Plugins:** `package:material_ui/material_ui.dart`; `file_picker` v13.6.3; giữ `keep.xml`; cấm mở Drift trong Overlay Isolate; tắt `kotlin.incremental` & `lintVital*`; `compileSdk = 37`.

---

## 5. Current Ground-Truth File Map
- **Specs:** `docs.md`, `docs/01_architecture_and_data.md` .. `docs/05_development_roadmap_and_apk_plan.md`
- **Assets & Tools:** `assets/branding/`, `assets/pets/` (15 thư mục), `assets/fonts/`, `assets/audio/voices/{manifest.json,lip_sync.json,...}`, `tools/{extract_flow_video_assets.py,process_flow_new_pet.py,build_lip_sync_envelopes.py,generate_voices/}`
- **Core:** `lib/core/theme/`, `lib/core/data/seed_data.dart`, `lib/core/database/`, `lib/core/adapters/companion_display_adapter.dart`, `lib/core/services/{audio_agent_service.dart,voice_catalog.dart,voice_clip_registry.dart,offline_ai_voice_service.dart,notification_service.dart,media_storage.dart}`, `lib/core/providers/app_providers.dart`
- **Features:** `lib/features/{onboarding,home,alarm,companion,routine,empathy,overlay,theme_studio,test_lab}/`, `lib/features/overlay/overlay_app.dart`, `lib/features/overlay/widgets/{pet_character_view.dart,comic_speech_bubble.dart}`
- **Tests:** `test/{empathy_engine_test.dart,theme_config_test.dart,comic_bubble_widget_test.dart,offline_ai_voice_test.dart}`

---

## 6. Completed Milestones
- **v0.1.0-alpha – v0.4.0-beta:** Spec v2.0, Drift v3, Alarm/Briefing, Overlay menu, R8 `keep.xml`, TTS fix, `sherpa_onnx` 2.0.4, 108 clip Studio + 12 mẫu `VoxCPM2`, Strict Voice Sync, iPhone Liquid Glass UI (`aurora_glass`).
- **v0.5.0-beta (`0.5.0+10`):** 60fps Anchored Anime Rig (`IndexedStack`), `lip_sync.json` (108/108 clip 30fps), `computeWavVisemeEnvelope`.
- **v0.6.0-beta (`0.6.0+11`):** 5 nhân vật chính chuyển 100% Google Flow `Veo 3.1 - Lite` + 4 Pet 2K `Nano Banana 3` + slot `wink`.
- **v0.7.0-beta (`0.7.0+12`):** Mở rộng lên **15 Pet/Nhân vật** (14 `Veo 3.1 - Lite` + `cream_bunny` 2K full tai), sửa mask watermark `Veo`.
- **v0.7.1-beta (`0.7.1+13`):**
  - Sửa lỗi **Pet Overlay không có tiếng** bằng cách phát trực tiếp `.m4a` bằng `just_audio` + `VoiceClipRegistry` + `lip_sync.json` ngay trong `OverlayPetApp` (cờ `playAudioInOverlay` một chủ phát, chống vọng đôi & hoạt động cả khi app chính chạy nền).
  - Sửa lỗi **cùng 1 nhân vật nói nhiều giọng khác nhau**: khóa thuần 1 engine trong `speakWithVoice()`, chặn trộn Studio + ONNX/FlutterTts khi `strictVoiceLock == true`, chuyển `speakDiagnosticSample()` sang `speakWithVoice()`, khớp đúng `preferredVariant` (`co_chu`/`cau_chu`).

---

## 7. Active Next Tasks (Theo thứ tự ưu tiên)
1. **Nhận feedback thực tế từ user trên `v0.7.1-beta`** (xác nhận Pet Overlay phát tiếng rõ ràng cả khi thoát app chính và giọng đồng nhất 1 âm sắc duy nhất).
2. **Tạo bộ thoại Studio riêng khớp nội dung từng câu cho 10 Pet mở rộng** (dùng `VoiceStudio` / `ReDawn_VoxCPM2_Colab_Pro.ipynb` + `tools/build_lip_sync_envelopes.py`).
3. **Tận dụng `950 tín dụng Google Flow` còn lại** nếu user muốn thêm biểu cảm phụ hoặc nhân vật mới.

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