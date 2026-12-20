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
- `memory_revision`: `10`
- `project_version`: `0.3.0-beta` (`0.3.0+7`)
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn`
- `latest_release`: `v0.3.0-beta` (`https://github.com/tandzp0o/redawn/releases/tag/v0.3.0-beta`)
- `last_updated`: `2026-12-20`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`, 64.4s)
  - `flutter test`: **17/17 passed** (`empathy_engine_test.dart`, `theme_config_test.dart`, `comic_bubble_widget_test.dart`, `offline_ai_voice_test.dart`)
  - 96 studio voice clips (`2.27 MB`, 483.6s) bundled via `VieNeu-TTS-v3-Turbo` (Apache-2.0, AAC-LC 24 kHz 36 kbps `-16 LUFS`).
  - Colab Pro (`NVIDIA L4`, 23 GB VRAM, `openbmb/VoxCPM2` 48 kHz): đã xuất 12 mẫu thử `candidates/01..06_take{1,2}.wav` (8.32s–12.48s) chờ user nghe & chọn.

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Sẵn sàng Android & iOS qua `core/adapters/` (`AlarmEngineAdapter`, `CompanionDisplayAdapter`).
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift`), có Export/Import `.json` và Wipe All Data.
3. **Empathy Engine 3 tầng cục bộ:** Lịch trình hằng ngày + Đường cơ sở cá nhân (EMA $\alpha=0.2$) + Trigger 2 chiều + phản hồi 1 chạm (`♡` / `×`).
4. **Hệ thống Giọng nói Lai 2 Lớp (100% Free Open-Source, 0 ElevenLabs, 0 Google TTS, không clone người thật trái phép):**
   - **Lớp 1 (Có sẵn Offline trong APK, 2.27 MB):** 96 clip `.m4a` từ **`VieNeu-TTS-v3-Turbo` (Apache-2.0)** cho 5 nhân vật: *Linh* (`Ngọc Huyền` 211 Hz), *Na* (`Trúc Ly` 268 Hz), *Quản gia Sebastian* (`Thiện Minh` 109 Hz, cả bản `Cậu chủ` & `Cô chủ`), *Tổng tài Minh Triết* (`Đức Trí` 100 Hz), *Mèo Mochi* (`Mỹ Duyên` 245 Hz + `cat_meow.wav`/`cat_purr.wav`). Đang chuẩn bị giọng nữ nhỏ nhắn dịu ngọt giàu cảm thấu mới bằng **`openbmb/VoxCPM2` Voice Design** (Apache-2.0, không cần train).
   - **Lớp 2 (Đọc động `sherpa_onnx` 2.0.4, tải riêng tùy chọn):** 4 gói đủ token `0..9`: `vais1000_int8` (~21 MB, 232 Hz, Na/Mochi), `altotram` (~61 MB, 188 Hz, Linh), `diemdam` (~61 MB, 121 Hz, Sebastian), `tramvang` (~61 MB, 103 Hz, Minh Triết) + bộ chuẩn hóa phát âm & tách câu ngắt nhịp tiếng Việt. Fallback cuối: `flutter_tts`.
5. **Hệ thống Cá tính & Xưng hô động:** Tách rời `Theme × Persona × Pet` (5 Persona × 5 Pet Nano Banana + tự chọn ảnh máy), xưng hô động theo giới tính & tuổi (`persona_addressing.dart`).
6. **Logo cố định + Thông báo động theo Pet:** Logo app ReDawn giữ nguyên (`assets/branding/redawn_logo.png`), icon/avatar thông báo thay đổi theo Pet đang chọn.
7. **UI Cozy 60/120fps & Comic Pet Overlay:** Font offline (`BeVietnamPro`, `Nunito`, `PatrickHand`), không `BackdropFilter` nặng; Overlay 3 chế độ (`idle`, `bubble`, `menu`) có To-do, Mood, Focus timer và fallback offline.

---

## 4. Verified Technical Pitfalls & Fixes (Đọc kỹ để không vấp lại)
- **Flutter 3.50 Material:** Dùng `package:material_ui/material_ui.dart` (`material_ui: ^1.14.0` trong `pubspec.yaml`), KHÔNG import `package:flutter/material.dart`.
- **`file_picker` v13.6.3:** Dùng `FilePicker.pickFiles(...)`, KHÔNG dùng `FilePicker.platform.pickFiles()`.
- **`flutter_local_notifications` v23.2.0:** `initialize(settings: ...)` và `show(id: ..., ...)` dùng **named parameters**. Cần `isCoreLibraryDesugaringEnabled = true` (`desugar_jdk_libs:2.1.4`).
- **R8 resource shrinking & màn hình đen khi khởi động:** Mọi icon thông báo động (`ic_notif_redawn`, `ic_notif_pet_*`) **PHẢI** khai báo trong `android/app/src/main/res/raw/keep.xml`. Luôn bọc `try/catch` kèm fallback `@mipmap/ic_launcher` trong `lib/main.dart`.
- **`Isolate.run` capture `this` (Dart closure Context):** Luôn gọi qua hàm top-level `_extractInBackground` / static `extractArchiveInBackground`.
- **`sherpa_onnx` v2.0.4 & Model Tiếng Việt đã kiểm chứng:**
  - `dataDir` (`espeak-ng-data`) bị bỏ qua từ v2.0.0 — **BẮT BUỘC** dùng `lexicon-vi.txt` (>10 KB).
  - **CẤM dùng `vits-piper-vi_VN-25hours_single-low-int8`:** giọng nữ 16 kHz (`213.3 Hz`), thiếu token `'0'..'9'` (mất dấu!).
  - `altotram` / `diemdam` / `tramvang` (`vnhellboy/vietnamese-piper-voices`) là FP32 (60.6 MB), đủ token `0..9`, nhanh gấp 4× `int8`.
  - `VieNeu-TTS-v3-Turbo` (`vieneu 3.8.7` trên Python 3.13) cần **`tokenizers<0.23`**. Không dùng tag `[cười]` thô (artifact `"hần"`).
  - **Clone chéo `Kokoro-82M` tiếng Trung (`zf_*`) → `VieNeu-TTS` tiếng Việt:** đã test thực tế (`D:\redawn-voice-lab\cute_vi_samples\`): `zf_xiaobei` & `zf_xiaoyi` bị lơ lớ miền Trung/Đắk Lắk; pitch-shift `+2.2` semitone nghe như trẻ em miền Bắc; `zf_xiaoni` & `zf_xiaoxiao` ổn nhưng hơi nhanh và thiếu nhấn nhá cảm thấu → **dùng `openbmb/VoxCPM2` Voice Design gốc tiếng Việt thay thế**.
  - **`openbmb/VoxCPM2` (Apache-2.0, 2B, 48 kHz):** cần ~8 GB VRAM (RTX 3050 4 GB trên máy local không đủ thoải mái; chạy mượt trên Colab Pro `L4` 23 GB). Tách rõ 2 chế độ: **Ultimate Cloning** (`prompt_wav_path` + `prompt_text` + `reference_wav_path`, không kèm `(style)`) vs **Controllable Cloning** (`(style)` + chỉ `reference_wav_path`).
  - **Upload file tự động trên Colab:** bị chặn bởi frame Google Auth nhúng → tạo notebook mới & dán code cell trực tiếp (chú ý Monaco auto-indent khi nhập vòng lặp lồng nhau).
- **Android 11+ `flutter_tts` v4.2.5 & `just_audio`:** Khai báo `TTS_SERVICE`, giữ `awaitSpeakCompletion(false)` + timeout 3s + `Completer` + lọc bỏ `network_required=='1'`/`notInstalled`. `AudioPlayer(handleInterruptions: false, handleAudioSessionActivation: false)`.
- **`flutter_overlay_window` v1.0.2:** `overlayMain()` tại `lib/main.dart`; Overlay Isolate **CẤM mở Drift SQLite**.
- **Drift `schemaVersion = 2`:** `UserProfiles` thêm `userGender`, `userAge`, `useCustomPronouns`.
- **AGP 9.3.1 + JDK 17 & Windows Gradle lock:** Tắt `kotlin.incremental` & `lintVital*`. `compileSdk = 37`.

---

## 5. Current Ground-Truth File Map
- **Specs:** `docs.md`, `docs/01_architecture_and_data.md` .. `docs/05_development_roadmap_and_apk_plan.md`
- **Assets & Tools:** `assets/branding/redawn_logo.png`, `assets/pets/*/` (`idle.png`, `avatar.png`), `assets/fonts/`, `assets/audio/{rings,bgm,sfx}/` (`cat_meow.wav`, `cat_purr.wav`), `assets/audio/voices/{manifest.json,gentle_female/,cheerful_female/,attentive_butler/,cold_ceo_male/,mochi_cat/}`, `tools/{process_pet_assets.py,generate_starter_audio.py,generate_brand_icons.py,generate_voices/generate_redawn_voices.py,generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb}`
- **Core:** `lib/core/theme/`, `lib/core/data/seed_data.dart`, `lib/core/database/`, `lib/core/adapters/`, `lib/core/services/` (`audio_agent_service.dart`, `voice_clip_registry.dart`, `offline_ai_voice_service.dart`, `notification_service.dart`, `media_storage.dart`), `lib/core/providers/app_providers.dart`
- **Features:** `lib/features/{onboarding,home,alarm,companion,routine,empathy,overlay,theme_studio,test_lab}/`, `lib/features/theme_studio/widgets/offline_voice_card.dart`, `lib/features/empathy/persona_addressing.dart`, `lib/app.dart`, `lib/main.dart`
- **Tests:** `test/empathy_engine_test.dart`, `test/theme_config_test.dart`, `test/comic_bubble_widget_test.dart`, `test/offline_ai_voice_test.dart`
- **Ngoài repo (local scratch):** `D:\redawn-voice-lab\` (venv `sherpa-onnx==2.0.4`, `vieneu==3.8.7`, `cute_vi_samples/`).

---

## 6. Completed Milestones
- **Phase 0 & 1 (`v0.1.0-alpha`):** Spec v2.0, assets offline, Drift DB 12 bảng, 5 Theme + Editor, Empathy Engine 3 tầng, Alarm + Morning Briefing, Pet Overlay, Test Lab.
- **v0.1.1-alpha:** Logo ReDawn cố định + icon thông báo động theo Pet; sửa TTS Android; Drift v2 + 5 cá tính; nâng cấp Pet Overlay menu.
- **v0.1.2-alpha:** Hotfix màn hình đen (R8 `keep.xml` + fallback `@mipmap/ic_launcher`).
- **v0.1.3-alpha:** Hotfix treo spinner TTS (`awaitSpeakCompletion(false)`, lọc giọng local, timeout 3s).
- **v0.2.0-beta:** Sửa 12 lỗi audit + tích hợp `sherpa_onnx` 2.0.4.
- **v0.2.1-beta:** Hotfix `Isolate.run` capture `this` + bắt buộc `lexicon-vi.txt` cho `sherpa_onnx` v2.0.4 + viết hoa chữ đầu câu thoại.
- **v0.3.0-beta:** Nâng cấp giọng lai 2 lớp (96 clip Studio `VieNeu-TTS-v3-Turbo` 2.27 MB + Mochi SFX + `VoiceClipRegistry` + 4 gói ONNX `vais1000_int8`/`altotram`/`diemdam`/`tramvang` + chuẩn hóa phát âm/ngắt nhịp tiếng Việt + Voice Studio Manager UI), 17/17 tests pass.
- **VoxCPM2 Voice Design Colab Pro Prep:** Đánh giá Cách 1 (`Kokoro-zh` → `VieNeu`, ghi nhận hạn chế accent & nhịp nhanh), tạo notebook `tools/generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb` (đã validate JSON + AST), chạy xong Cell 1–3 trên Colab Pro `NVIDIA L4` (12 mẫu WAV 48 kHz chờ chọn).

---

## 7. Active Next Tasks (Theo thứ tự ưu tiên)
1. **Chờ user nghe 12 mẫu `VoxCPM2` trong tab Colab Pro (`Untitled1.ipynb`, `NVIDIA L4`)** và chọn mẫu thắng cuộc + mục tiêu áp dụng (thay `gentle_female` / `cheerful_female` / `mochi_cat` hoặc thêm nhân vật thứ 6).
2. **Chạy Cell 4** trong [ReDawn_VoxCPM2_Colab_Pro.ipynb](tools/generate_voices/ReDawn_VoxCPM2_Colab_Pro.ipynb) để xuất `redawn_voxcpm2_voice_pack.zip` (`.m4a` AAC 24 kHz 36 kbps `-16 LUFS` + `clips_fragment.json` + `winner_reference.wav`).
3. **Tích hợp gói giọng mới → phát hành `v0.3.1-beta`:** ghép vào `assets/audio/voices/`, cập nhật `manifest.json` & metadata giọng, chạy `flutter analyze`/`flutter test`, build APK & release.
4. **Mở rộng Phase sau (`v0.3.x+`):** `BrianSG26/scut-kokoro-vi` (Apache-2.0, 14 giọng, cần Dart `vig2p`→CJK lexicon), thêm biến thể xưng hô (`Ngài`/`Phu nhân`/`Chủ nhân`/`anh`/`chị`), kho `catalog.json` & i18n.

---

## 8. Cross-Machine Commands
```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```
