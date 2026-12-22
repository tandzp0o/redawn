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
- `memory_revision`: `12`
- `project_version`: `0.4.0-beta` (`0.4.0+9`)
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn`
- `latest_release`: `v0.4.0-beta` (`https://github.com/tandzp0o/redawn/releases/tag/v0.4.0-beta`)
- `last_updated`: `2026-12-22`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`, 12.1s)
  - `flutter test`: **20/20 passed** (`empathy_engine_test.dart`, `theme_config_test.dart`, `comic_bubble_widget_test.dart`, `offline_ai_voice_test.dart`)
  - 10 pixel-locked zero-halo animation frames (`.png`) verified across all 5 built-in Pets (`talk` / `closed` / `blink`), plus 108 bundled `.m4a` clips (`96` VieNeu Studio + `12` VoxCPM2).

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Sẵn sàng Android & iOS qua `core/adapters/` (`AlarmEngineAdapter`, `CompanionDisplayAdapter`).
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift`), có Export/Import `.json` (schema v3) và Wipe All Data.
3. **Empathy Engine 3 tầng cục bộ:** Lịch trình hằng ngày + Đường cơ sở cá nhân (EMA $\alpha=0.2$) + Trigger 2 chiều + phản hồi 1 chạm (`♡` / `×`).
4. **Hợp nhất Pet/Nhân vật × Giọng nói & Khóa Đồng bộ Tuyệt đối (`Strict Voice Sync`):**
   - Catalog giọng mở rộng duy nhất tại `lib/core/services/voice_catalog.dart` (`kVoiceCatalog`):
     - `5` giọng Studio+ONNX trọn bộ offline: `vn_ngoc_huyen`, `vn_truc_ly`, `vn_my_duyen` (+Meow SFX), `vn_thien_minh`, `vn_duc_tri`.
     - `4` giọng ONNX thuần nhất (1 âm sắc cho cả câu tĩnh & To-do động): `onnx_altotram`, `onnx_vais1000`, `onnx_diemdam`, `onnx_tramvang`.
     - `6` giọng nữ nhỏ nhắn `openbmb/VoxCPM2` (mẫu thử 48 kHz gán được trực tiếp cho Pet).
   - Chạm bất kỳ thẻ Pet nào → mở **`PetCustomizerSheet`** để chọn Giọng (nhóm *Giọng Nữ / Giọng Nam / Dễ thương & Pet*), bật/tắt **Khóa đồng bộ giọng tuyệt đối (`strictVoiceLock`)**, kiểu chuyển động, kịch bản tính cách và tên riêng. Lưu trong `UserProfiles.petCustomizationsJson` (Drift schema v3).
   - Khi `strictVoiceLock == true`: **KHÔNG BAO GIỜ** fallback sang `installedIds.first` hoặc giọng `FlutterTts` của máy; overlay luôn định tuyến phát lại qua Main Isolate (`replay_audio` / `stop_audio`, timeout fallback văn bản `2100ms`).
5. **Hybrid Living Pet Engine (hoạt ảnh thật + nhép miệng theo âm thanh):**
   - Mỗi Pet có frame `idle` / `talk` / `blink` trong suốt tách nền chuẩn pixel không viền xanh (`tools/build_pet_animation_frames.py`).
   - `PetCharacterView` tự thở, nghiêng nhẹ theo `animationStyle` (`gentle`, `bouncy`, `poised`, `cool`, `cat_playful`), chớp mắt ngẫu nhiên, và **nhép miệng theo real-time `AudioAgentService.isSpeakingNotifier`** (đồng bộ qua `{type: 'speaking_state', isSpeaking}` tới Overlay Isolate, đóng miệng ngay khi hết tiếng).
   - Hỗ trợ upload Pet **ảnh động `.gif` / `.webp` / `.png` / `.jpg`** qua `FilePicker.pickFiles(type: FileType.image)` giữ nguyên bytes gốc.
6. **iPhone Liquid Glass Bubble UI:** `LiquidGlassBackdrop`, `GlassBubbleSurface` (`enableBlur: true` cho dock/hero/sheet/overlay menu, `false` cho list items để giữ 60/120fps), `GlassFloatingNavBar`, `ComicSpeechBubble` kiểu bong bóng kính (giữ viền mực truyện tranh khi `bubbleBorderWidth >= 2.25` như `manga_minimal`). **6 theme built-in** (thêm **`aurora_glass` — Bong Bóng Kính**).
7. **Logo cố định + Thông báo động theo Pet:** Logo app ReDawn giữ nguyên (`assets/branding/redawn_logo.png`), icon thông báo thay đổi theo Pet đang chọn.

---

## 4. Verified Technical Pitfalls & Fixes (Đọc kỹ để không vấp lại)
- **Flutter 3.50 Material:** Dùng `package:material_ui/material_ui.dart` (`material_ui: ^1.14.0`), KHÔNG import `package:flutter/material.dart`.
- **`file_picker` v13.6.3:** Dùng `FilePicker.pickFiles(...)`, KHÔNG dùng `FilePicker.platform.pickFiles()`. Chọn `.gif`/`.webp` Pet dùng `FilePicker` (không dùng `image_picker` vì nén mất frame động).
- **Overlay Isolate & `RedawnThemeTokens`:** `OverlayPetApp` có `MaterialApp` riêng — luôn truyền `theme: buildRedawnThemeData(...)` và giữ fallback null-safe trong `GlassBubbleSurface` để không bao giờ crash khi mở menu Pet nổi.
- **Mask khuôn mặt không lem viền xanh:** Trong `tools/build_pet_animation_frames.py`, erode `solid_idle` 3px và lọc `src_green_excess < 18` trước khi hòa trộn mặt → giữ 100% viền ngoài anti-aliased của `idle.png`.
- **`flutter_local_notifications` v23.2.0:** Named parameters + `isCoreLibraryDesugaringEnabled = true` (`desugar_jdk_libs:2.1.4`).
- **R8 resource shrinking & màn hình đen:** Giữ `ic_notif_redawn` + `ic_notif_pet_*` trong `android/app/src/main/res/raw/keep.xml`.
- **`Isolate.run` capture `this`:** Gọi qua top-level `_extractInBackground`.
- **`sherpa_onnx` v2.0.4:** Bắt buộc `lexicon-vi.txt` (>10 KB); cấm `vits-piper-vi_VN-25hours_single-low-int8` (thiếu token `0..9`); `altotram`/`diemdam`/`tramvang` là FP32 60.6 MB đủ token `0..9`.
- **Android 11+ `flutter_tts` v4.2.5 & `just_audio`:** Khai báo `TTS_SERVICE`, giữ `awaitSpeakCompletion(false)` + timeout 3s + `Completer`. `AudioPlayer(handleInterruptions: false, handleAudioSessionActivation: false)`.
- **`flutter_overlay_window` v1.0.2:** `overlayMain()` tại `lib/main.dart`; Overlay Isolate **CẤM mở Drift SQLite**.
- **Drift `schemaVersion = 3`:** `UserProfiles` thêm `petCustomizationsJson` (mặc định `'{}'`), migrate `from < 3` và sync backup JSON v3 + theme `aurora_glass`.
- **AGP 9.3.1 + JDK 17 & Windows Gradle lock:** Tắt `kotlin.incremental` & `lintVital*`. `compileSdk = 37`.

---

## 5. Current Ground-Truth File Map
- **Specs:** `docs.md`, `docs/01_architecture_and_data.md` .. `docs/05_development_roadmap_and_apk_plan.md`
- **Assets & Tools:** `assets/branding/redawn_logo.png`, `assets/pets/*/` (`idle.png`, `talk.png`/`closed.png`, `blink.png`, `avatar.png`), `assets/fonts/`, `assets/audio/{rings,bgm,sfx}/`, `assets/audio/voices/{manifest.json,gentle_female/,cheerful_female/,attentive_butler/,cold_ceo_male/,mochi_cat/,voxcpm2_samples/}`, `tools/{process_pet_assets.py,build_pet_animation_frames.py,generate_starter_audio.py,generate_brand_icons.py,generate_voices/}`
- **Core:** `lib/core/theme/{redawn_theme_tokens.dart,builtin_themes.dart,liquid_glass.dart}`, `lib/core/data/seed_data.dart`, `lib/core/database/{tables.dart,app_database.dart,app_database.g.dart}`, `lib/core/adapters/`, `lib/core/services/{audio_agent_service.dart,voice_catalog.dart,voice_clip_registry.dart,offline_ai_voice_service.dart,notification_service.dart,media_storage.dart}`, `lib/core/providers/app_providers.dart`
- **Features:** `lib/features/{onboarding,home,alarm,companion,routine,empathy,overlay,theme_studio,test_lab}/`, `lib/features/companion/widgets/pet_customizer_sheet.dart`, `lib/features/overlay/widgets/{pet_character_view.dart,comic_speech_bubble.dart}`, `lib/features/theme_studio/widgets/offline_voice_card.dart`, `lib/app.dart`, `lib/main.dart`
- **Tests:** `test/{empathy_engine_test.dart,theme_config_test.dart,comic_bubble_widget_test.dart,offline_ai_voice_test.dart}`

---

## 6. Completed Milestones
- **v0.1.0-alpha – v0.1.3-alpha:** Spec v2.0, Drift DB v1→v2, 5 Theme/Persona/Pet, Alarm + Briefing, Overlay menu, R8 `keep.xml`, TTS timeout fix.
- **v0.2.0-beta – v0.2.1-beta:** Audit fixes + `sherpa_onnx` 2.0.4 + `lexicon-vi.txt` + `Isolate.run` top-level fix.
- **v0.3.0-beta – v0.3.1-beta:** 96 clip Studio `VieNeu-TTS-v3-Turbo` + 4 gói ONNX + 12 mẫu `openbmb/VoxCPM2` (108 clip `.m4a`).
- **v0.4.0-beta (`0.4.0+9`):**
  - Hợp nhất **Pet/Nhân vật × Giọng nói** qua `VoiceCatalog` + `PetCustomizerSheet` + Drift schema v3 (`petCustomizationsJson`).
  - **Strict Voice Sync**: khóa đồng bộ tuyệt đối giọng đã chọn cho mọi greeting, nhắc nhở, Morning Briefing, Overlay bubble (`replay_audio`/`stop_audio`).
  - **Living Animated Pet Engine**: 10 frame biểu cảm pixel-locked zero-halo cho 5 Pet (`talk`/`closed`/`blink`) + thở/nghiêng/chớp mắt/nhép miệng real-time đồng bộ `isSpeakingNotifier` + upload `.gif`/`.webp` qua `FilePicker`.
  - **iPhone Liquid Glass UI**: `LiquidGlassBackdrop`, `GlassBubbleSurface`, `GlassFloatingNavBar`, `ComicSpeechBubble` kiểu bong bóng kính, theme thứ 6 `aurora_glass` (*Bong Bóng Kính*), sửa các lỗi `Row` overflow (`CompanionScreen`, `TestLabSection`, `AlarmScreen`, `OnboardingScreen`, `CustomThemeEditorScreen`) và nhãn cũ `Test Lab v0.1`.

---

## 7. Active Next Tasks (Theo thứ tự ưu tiên)
1. **Nhận feedback thực tế từ user trên bản `v0.4.0-beta`:** kiểm tra độ mượt Liquid Glass, độ khớp nhép miệng của 5 Pet (cả trong app lẫn Pet Overlay nổi) và khóa đồng bộ giọng nói.
2. **Khi user chốt mẫu `VoxCPM2` yêu thích nhất:** chạy Cell 4 trong `tools/generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb` (Ultimate Cloning) để nâng cấp mẫu đó thành trọn bộ clip Studio đầy đủ (có thể thêm Pet/nhân vật mới!).
3. **Kiểm chứng model ONNX mở rộng** (ví dụ `CakeByVPBank/piper-pgl-v4-vi_VN-version39_epoch39` 5 giọng hoặc `BrianSG26/scut-kokoro-vi` 14 giọng) trên máy có Python `sherpa-onnx` trước khi thêm URL vào `kOfflineVoicePacks`.
4. **Mở rộng kho nhân vật/Pet & gói Lottie/GIF mẫu.**

---

## 8. Cross-Machine Commands
```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```
