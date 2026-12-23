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
- `memory_revision`: `13`
- `project_version`: `0.5.0-beta` (`0.5.0+10`)
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn`
- `latest_release`: `v0.5.0-beta` (`https://github.com/tandzp0o/redawn/releases/tag/v0.5.0-beta`)
- `last_updated`: `2026-12-23`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`, 46.6s)
  - `flutter test`: **20/20 passed** (`empathy_engine_test.dart`, `theme_config_test.dart`, `comic_bubble_widget_test.dart`, `offline_ai_voice_test.dart`)
  - 108/108 clip `.m4a` có envelope khẩu hình 30fps trong `assets/audio/voices/lip_sync.json` (`25.9 KB`); cả 5 Pet có trọn bộ 4 khẩu hình (`idle`/`talk_small`/`talk_mid`/`talk`) + `blink` (riêng `gentle_female` có thêm `wave.png` vẫy tay cố định thân).

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Sẵn sàng Android & iOS qua `core/adapters/` (`AlarmEngineAdapter`, `CompanionDisplayAdapter`).
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift`), có Export/Import `.json` (schema v3) và Wipe All Data.
3. **Empathy Engine 3 tầng cục bộ:** Lịch trình hằng ngày + Đường cơ sở cá nhân (EMA $\alpha=0.2$) + Trigger 2 chiều + phản hồi 1 chạm (`♡` / `×`).
4. **Hợp nhất Pet/Nhân vật × Giọng nói & Khóa Đồng bộ Tuyệt đối (`Strict Voice Sync`):**
   - Catalog giọng mở rộng tại `lib/core/services/voice_catalog.dart` (`kVoiceCatalog`): `5` Studio+ONNX, `4` ONNX thuần nhất, `6` mẫu `openbmb/VoxCPM2`.
   - `PetCustomizerSheet` gán giọng, bật/tắt `strictVoiceLock`, kiểu chuyển động, kịch bản và tên riêng cho từng Pet (Drift `schemaVersion = 3`: `UserProfiles.petCustomizationsJson`).
   - Khi `strictVoiceLock == true`: **KHÔNG BAO GIỜ** fallback sang `installedIds.first` hay giọng máy `FlutterTts`; Overlay định tuyến phát lại về Main Isolate (`replay_audio`/`stop_audio`).
5. **60fps Anchored Anime Rig (Pet cố định thân, KHÔNG nhún):**
   - Thân/vai/vị trí **đứng yên tuyệt đối 100%** (bỏ toàn bộ `Transform.translate` bob, `scale` breath, `rotate` sway, `speakPop`, `speakNod`).
   - **4 khẩu hình anime chi tiết** (`0` khép, `1` hé `'e/i'` `talk_small.png`, `2` tròn `'o/u'` `talk_mid.png`, `3` mở rộng `'a'` `talk.png`) vẽ 4× supersampling chống răng cưa (`tools/build_anime_visemes.py`), điều khiển bằng `Ticker` 60/120fps trên `IndexedStack` GPU cache.
   - **Đồng bộ âm thanh thực:** `lip_sync.json` (108 clip `.m4a` trích bằng `ffmpeg`) + `AudioAgentService.computeWavVisemeEnvelope` (cho WAV `sherpa_onnx` động) truyền qua `LipSyncSnapshot` & `{type: 'speaking_state', isSpeaking, envelope, frameMs, startedAtMs}` tới Overlay Isolate.
   - Chớp mắt tự nhiên (`blink.png`) + cử chỉ vẫy tay cố định thân (`wave.png` trên `gentle_female`). `AlarmRingScreen` đặt `isSpeaking: false` khi chỉ đổ chuông.
   - Hỗ trợ upload Pet **`.gif` / `.webp`** nguyên bản qua `FilePicker.pickFiles(type: FileType.image)`.
6. **iPhone Liquid Glass Bubble UI:** `LiquidGlassBackdrop`, `GlassBubbleSurface`, `GlassFloatingNavBar`, `ComicSpeechBubble` kiểu bong bóng kính (giữ viền truyện tranh khi `bubbleBorderWidth >= 2.25`). **6 theme built-in** (gồm `aurora_glass`).
7. **Logo cố định + Thông báo động theo Pet:** Logo ReDawn giữ nguyên (`assets/branding/redawn_logo.png`), icon thông báo đổi theo Pet.

---

## 4. Verified Technical Pitfalls & Fixes (Đọc kỹ để không vấp lại)
- **Không dùng GIF/MP4 nền trong suốt cho Pet Overlay:** GIF bị banding 256 màu/răng cưa alpha 1-bit; MP4 alpha lỗi đen trên Android `TYPE_APPLICATION_OVERLAY` và không ngắt miệng chính xác theo từng câu audio. Dùng `IndexedStack` PNG 24-bit RGBA + real-time RMS envelope đạt 60/120fps sắc nét.
- **Không crossfade / scale cả vùng cằm khi tạo viseme:** Dễ tạo bóng đôi cằm/mí mắt; dùng `tools/build_anime_visemes.py` xóa mảnh đường miệng cũ + vẽ 4× supersampling đúng góc nghiêng mặt (`mouth_grids.png`).
- **Tương thích nâng cấp v0.4 → v0.5 (cùng schema v3):** `resolvePetSpritesSync` tự merge khóa sprite mới từ `builtinPets` + gọi `syncBuiltinPersonasAndPets()` trong `_MainShell.initState`.
- **Flutter 3.50 Material:** Dùng `package:material_ui/material_ui.dart`. `file_picker` v13.6.3: `FilePicker.pickFiles(...)`.
- **Overlay Isolate & `RedawnThemeTokens`:** Truyền `theme: buildRedawnThemeData(...)` vào `OverlayPetApp`; cấm mở Drift SQLite trong Overlay Isolate.
- **R8 & Android Audio:** Giữ `android/app/src/main/res/raw/keep.xml`; `flutter_tts` giữ `awaitSpeakCompletion(false)` + timeout 3s; `sherpa_onnx` 2.0.4 bắt buộc `lexicon-vi.txt`.
- **AGP 9.3.1 + Windows Gradle lock:** Tắt `kotlin.incremental` & `lintVital*`; `compileSdk = 37`.

---

## 5. Current Ground-Truth File Map
- **Specs:** `docs.md`, `docs/01_architecture_and_data.md` .. `docs/05_development_roadmap_and_apk_plan.md`
- **Assets & Tools:** `assets/branding/`, `assets/pets/*/` (`idle.png`/`closed.png`, `talk_small.png`, `talk_mid.png`, `talk.png`, `blink.png`, `wave.png` [Linh], `avatar.png`), `assets/fonts/`, `assets/audio/voices/{manifest.json,lip_sync.json,...}`, `tools/{process_pet_assets.py,build_pet_animation_frames.py,build_anime_visemes.py,build_lip_sync_envelopes.py,generate_voices/}`
- **Core:** `lib/core/theme/{redawn_theme_tokens.dart,builtin_themes.dart,liquid_glass.dart}`, `lib/core/data/seed_data.dart`, `lib/core/database/`, `lib/core/adapters/companion_display_adapter.dart`, `lib/core/services/{audio_agent_service.dart,voice_catalog.dart,voice_clip_registry.dart,offline_ai_voice_service.dart,notification_service.dart,media_storage.dart}`, `lib/core/providers/app_providers.dart`
- **Features:** `lib/features/{onboarding,home,alarm,companion,routine,empathy,overlay,theme_studio,test_lab}/`, `lib/features/overlay/widgets/{pet_character_view.dart,comic_speech_bubble.dart}`, `lib/features/companion/widgets/pet_customizer_sheet.dart`, `lib/app.dart`, `lib/main.dart`
- **Tests:** `test/{empathy_engine_test.dart,theme_config_test.dart,comic_bubble_widget_test.dart,offline_ai_voice_test.dart}`

---

## 6. Completed Milestones
- **v0.1.0-alpha – v0.2.1-beta:** Spec v2.0, Drift v1→v2, Alarm/Briefing, Overlay menu, R8 `keep.xml`, TTS fix, `sherpa_onnx` 2.0.4 + `lexicon-vi.txt`.
- **v0.3.0-beta – v0.3.1-beta:** 96 clip Studio `VieNeu-TTS-v3-Turbo` + 4 gói ONNX + 12 mẫu `openbmb/VoxCPM2` (108 clip `.m4a`).
- **v0.4.0-beta (`0.4.0+9`):** Hợp nhất Pet × Voice (`PetCustomizerSheet` + `VoiceCatalog` + Drift v3), Strict Voice Sync, iPhone Liquid Glass UI (`aurora_glass`), fix tràn UI.
- **v0.5.0-beta (`0.5.0+10`):**
  - Chuyển `PetCharacterView` sang **60fps Anchored Anime Rig** (`IndexedStack` GPU cache, thân/vai đứng yên cố định 100%, không nhún/nghiêng/phóng to).
  - Thêm **10 frame khẩu hình anime 4× supersampling** (`talk_small.png`, `talk_mid.png` cho cả 5 Pet) + `gentle_female/wave.png` (vẫy tay cố định thân) + làm sạch viền xanh/cyan rìa ngón tay.
  - Trích xuất **`lip_sync.json`** (30fps RMS + ZCR cho 108 clip `.m4a`, 25.9 KB) và bộ phân tích WAV thuần Dart (`computeWavVisemeEnvelope`) đồng bộ real-time sang cả app lẫn Pet Overlay.

---

## 7. Active Next Tasks (Theo thứ tự ưu tiên)
1. **Nhận feedback thực tế từ user trên `v0.5.0-beta`:** độ đứng yên cố định của Pet Overlay, độ tự nhiên của 4 khẩu hình anime theo tiếng nói, và cử chỉ vẫy tay trên Linh.
2. **Bổ sung thêm frame cử chỉ tay/đầu** (`wave.png` / `nod.png`) cho 4 nhân vật còn lại (`Na`, `Sebastian`, `Minh Triết`, `Mèo Mochi`) khi `gemini-nano-banana-3` hết quá tải 503 (hoặc nhập frame Google Flow xuất nền xanh qua `tools/build_pet_animation_frames.py`).
3. **Khi user chốt mẫu `VoxCPM2`:** chạy Cell 4 `tools/generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb` để nâng cấp thành trọn bộ thoại Studio + chạy lại `tools/build_lip_sync_envelopes.py`.
4. **Kiểm chứng model ONNX mở rộng** trên máy có Python `sherpa-onnx` trước khi thêm URL vào `kOfflineVoicePacks`.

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
