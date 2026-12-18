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
- `memory_revision`: `8`
- `project_version`: `0.2.1-beta` (`0.2.1+6`)
- `branch`: `main` (duy nhất)
- `github_repo`: `https://github.com/tandzp0o/redawn`
- `latest_release`: `v0.2.1-beta` (`https://github.com/tandzp0o/redawn/releases/tag/v0.2.1-beta`)
- `last_updated`: `2026-12-19`
- `flutter_sdk`: `3.50.3` (Dart `3.14.3`)
- `android_sdk`: `compileSdk = 37`, `minSdk = 24`, `targetSdk = 36`, `ndk = 28.2.13676358`
- `last_verified`:
  - `flutter analyze`: **0 issues** (`No issues found!`)
  - `flutter test`: **13/13 passed** (`empathy_engine_test.dart`, `theme_config_test.dart`, `comic_bubble_widget_test.dart`, `offline_ai_voice_test.dart`)
  - Release APKs built (`0.2.1+6`): `redawn-v0.2.1-beta-arm64-v8a.apk` (56.3 MB), `redawn-v0.2.1-beta-universal.apk` (151.3 MB)

---

## 3. Locked Product Principles
1. **Thuần Flutter (100% Dart):** Sẵn sàng Android & iOS qua `core/adapters/` (`AlarmEngineAdapter`, `CompanionDisplayAdapter`).
2. **Phi thương mại & 0 Telemetry:** 100% Offline SQLite (`drift`), có Export/Import `.json` và Wipe All Data.
3. **Empathy Engine 3 tầng cục bộ:** Lịch trình hằng ngày + Đường cơ sở cá nhân (EMA $\alpha=0.2$) + Trigger 2 chiều + phản hồi 1 chạm (`♡` / `×`).
4. **Giọng nói 100% AI Mã nguồn mở miễn phí:** Ưu tiên **Piper VITS tiếng Việt offline (`sherpa_onnx` 2.0.4)** tải 1 chạm (~22 MB) trực tiếp từ GitHub Releases `k2-fsa/sherpa-onnx` (hoạt động trên mọi máy Android kể cả ROM nội địa không có Google TTS); fallback `flutter_tts` khi chưa tải. Chỉ xin quyền `INTERNET` để tải gói giọng 1 chiều (0 telemetry).
5. **Hệ thống Cá tính & Xưng hô động:** Tách rời `Theme × Persona × Pet` (5 Persona: Linh, Na, Quản gia Sebastian, Tổng tài Minh Triết, Mèo Mochi Hoàng Thượng + 5 Pet Nano Banana + tự chọn ảnh máy), tự động điều chỉnh xưng hô theo giới tính & tuổi (`persona_addressing.dart`).
6. **Logo cố định + Thông báo động theo Pet:** Logo app ReDawn giữ nguyên (`assets/branding/redawn_logo.png`), icon/avatar thông báo thay đổi theo Pet đang chọn.
7. **UI Cozy 60/120fps & Comic Pet Overlay:** Font offline (`BeVietnamPro`, `Nunito`, `PatrickHand`), không `BackdropFilter` nặng; Overlay 3 chế độ (`idle`, `bubble`, `menu`) có To-do, Mood, Focus timer và fallback offline.

---

## 4. Verified Technical Pitfalls & Fixes (Đọc kỹ để không vấp lại)
- **Flutter 3.50 Material:** Dùng `package:material_ui/material_ui.dart` (`material_ui: ^1.14.0` trong `pubspec.yaml`), KHÔNG import `package:flutter/material.dart`.
- **`file_picker` v13.6.3:** Dùng `FilePicker.pickFiles(...)`, KHÔNG dùng `FilePicker.platform.pickFiles()`.
- **`flutter_local_notifications` v23.2.0:** `initialize(settings: ...)` và `show(id: ..., ...)` dùng **named parameters**. Cần `isCoreLibraryDesugaringEnabled = true` (`desugar_jdk_libs:2.1.4`).
- **R8 resource shrinking & màn hình đen khi khởi động:** Mọi icon thông báo động chỉ được gọi qua chuỗi Dart (`ic_notif_redawn`, `ic_notif_pet_*`) **PHẢI** khai báo trong `android/app/src/main/res/raw/keep.xml` (`tools:keep="..."`), nếu không R8 sẽ xóa khỏi APK release và `FlutterLocalNotificationsPlugin.initialize()` ném `PlatformException(invalid_icon)` trước `runApp()`. Luôn bọc `try/catch` kèm fallback `@mipmap/ic_launcher` trong `lib/main.dart`.
- **`Isolate.run` capture `this` (Dart closure Context):** Không viết `Isolate.run(() => ...)` trực tiếp trong instance method có inner closure khác tham chiếu `this` (vd. `onProgress`), vì Dart đưa `this` vào cùng `Context` gây lỗi `Illegal argument in isolate message: object is unsendable`. Luôn gọi qua hàm **top-level** (`_extractInBackground`) hoặc `static` (`extractArchiveInBackground`) chỉ nhận dữ liệu sendable.
- **`sherpa_onnx` v2.0.4:**
  - **Từ v2.0.0 trở đi `dataDir` (`espeak-ng-data`) đã bị ngừng dùng và bị bỏ qua** — **BẮT BUỘC** tải & truyền `lexicon-vi.txt` (>10 KB) cho Piper VITS tiếng Việt; `vietnamese_tn.fst` là tùy chọn (fallback nếu lỗi).
  - Mỗi Isolate có FFI binding state riêng — phải gọi `sherpa_onnx.initBindings()` bên trong worker Isolate (`OfflineAiVoiceService`). Dùng streaming `extractFileToDisk` (`archive` v4.7.1) trong `_extractInBackground` để giải nén `.tar.bz2` tiết kiệm RAM. Luân phiên 2 file `.wav` tạm để tránh race condition khi nói liên tiếp.
- **Android 11+ `flutter_tts` v4.2.5 & `just_audio`:** Phải khai báo `<action android:name="android.intent.action.TTS_SERVICE" />` trong `<queries>`. **BẮT BUỘC giữ `awaitSpeakCompletion(false)`** vì `FlutterTtsPlugin.kt` (`onError`) không gọi `speakResult.success(0)` khiến `await speak()` treo vĩnh viễn khi TTS lỗi. Luôn lọc bỏ giọng `network_required == '1'` hoặc `features` chứa `notInstalled`, gắn `.timeout(3s)` cho mọi platform call, và dùng `Completer` + completion/cancel/error handlers khi cần chờ đọc tuần tự. Khởi tạo `AudioPlayer(handleInterruptions: false, handleAudioSessionActivation: false)` cho BGM/SFX để không cướp AudioFocus.
- **`alarm` v5.15.0:** `AlarmSet` từ `package:alarm/utils/alarm_set.dart`. `VolumeSettings.fade(...)` KHÔNG đặt `const`. `NotificationSettings` hỗ trợ `icon` (drawable name) & `iconColor`.
- **`flutter_overlay_window` v1.0.2:**
  - `@pragma('vm:entry-point') void overlayMain()` phải đặt tại `lib/main.dart`. Hỗ trợ `notificationIcon` và `updateNotification(...)`.
  - Overlay Isolate (`overlay_app.dart`) **CẤM mở Drift SQLite**; nhận payload JSON qua `shareData` / `overlayListener`. Engine cached tag là `myCachedEngine` (`MainActivity.kt` bind `com.redawn.app/launcher` ở cả `configureFlutterEngine` và `onResume`).
- **Drift `schemaVersion = 2`:** `UserProfiles` thêm `userGender`, `userAge`, `useCustomPronouns` với `onUpgrade` gọi `syncBuiltinPersonasAndPets()`.
- **AGP 9.3.1 + JDK 17 & Windows Gradle lock:** `android/gradle.properties` tắt `kotlin.incremental`; `android/build.gradle.kts` & `android/app/build.gradle.kts` tắt `lintVital*` để tránh crash `CommentDetector` (`List.removeLast()` yêu cầu Java 21) trên máy JDK 17. `compileSdk = 37`.

---

## 5. Current Ground-Truth File Map
- **Specs:** `docs.md`, `docs/01_architecture_and_data.md` .. `docs/05_development_roadmap_and_apk_plan.md`
- **Assets & Tools:** `assets/branding/redawn_logo.png`, `assets/pets/{gentle_female,cheerful_female,attentive_butler,cold_ceo,mochi_cat}/` (`idle.png`, `avatar.png`), `assets/fonts/`, `assets/audio/{rings,bgm,sfx}/`, `tools/{process_pet_assets.py,generate_starter_audio.py,generate_brand_icons.py}`
- **Core:** `lib/core/theme/` (`redawn_theme_tokens.dart`, `builtin_themes.dart`), `lib/core/data/seed_data.dart`, `lib/core/database/` (`tables.dart`, `app_database.dart`, `app_database.g.dart`), `lib/core/adapters/` (`alarm_engine_adapter.dart`, `companion_display_adapter.dart`), `lib/core/services/` (`audio_agent_service.dart`, `offline_ai_voice_service.dart`, `notification_service.dart`, `media_storage.dart`), `lib/core/providers/app_providers.dart`
- **Features:** `lib/features/{onboarding,home,alarm,companion,routine,empathy,overlay,theme_studio,test_lab}/`, `lib/features/theme_studio/widgets/offline_voice_card.dart`, `lib/features/empathy/persona_addressing.dart`, `lib/app.dart`, `lib/main.dart`
- **Tests:** `test/empathy_engine_test.dart`, `test/theme_config_test.dart`, `test/comic_bubble_widget_test.dart`, `test/offline_ai_voice_test.dart`

---

## 6. Completed Milestones
- **Phase 0 & Phase 1 (`v0.1.0-alpha`):** Hoàn tất bộ spec v2.0, assets offline, Drift DB 12 bảng, Theme Engine 5 theme + Custom Editor, Empathy Engine 3 tầng, Alarm + Morning Briefing, Android Comic Pet Overlay, Test Lab, 7/7 tests pass, build APK release đầu tiên.
- **v0.1.1-alpha Feedback Upgrade:** Logo app ReDawn cố định + icon/avatar thông báo động theo Pet; sửa giọng nói tiếng Việt Android (`TTS_SERVICE`, AudioFocus, kiểm tra TTS); nâng cấp Drift `v2` & 5 cá tính riêng biệt (thêm Mèo Mochi, xưng hô Quản gia/Tổng tài theo giới tính & tuổi); nâng cấp Pet Overlay thành menu trợ lý mini (To-do, Focus 25p/Nghỉ 5p, Mood, Mở app, Ẩn Pet, fallback offline), 9/9 tests pass.
- **v0.1.2-alpha Hotfix:** Sửa lỗi màn hình đen khi mở app ở `v0.1.1-alpha` do R8 xóa `ic_notif_*` drawables (`keep.xml` + `try/catch` fallback trong `main.dart` & `notification_service.dart`).
- **v0.1.3-alpha TTS Fix:** Sửa lỗi treo spinner "Kiểm tra giọng nói tiếng Việt" do bug `awaitSpeakCompletion(true)` của `flutter_tts` 4.2.5, lọc bỏ giọng `network_required`/`notInstalled`, thêm timeout 3s & `Completer`, 10/10 tests pass.
- **v0.2.0-beta Audit + Offline AI Voice:** Sửa 12 lỗi audit (backup restore `alarms`/`customPets`/`moods`, lưu bền vững ảnh qua `media_storage.dart`, `snoozeAlarm` & alarm lặp, `sync_state` cho Overlay, ưu tiên dời việc `light`, bỏ `existsSync`/`FutureBuilder` thừa, dọn `TextEditingController`, `MorningBriefing` dispose & replay). Tích hợp `sherpa_onnx` 2.0.4 (Piper VITS `vi_VN-vais1000-medium-int8` ~22 MB tải 1 chạm từ GitHub), 12/12 tests pass.
- **v0.2.1-beta Hotfix:** Sửa lỗi `Illegal argument in isolate message: object is unsendable` khi giải nén giọng AI offline (tách top-level `_extractInBackground` / static `extractArchiveInBackground`, thêm regression test `test/offline_ai_voice_test.dart`). Sửa tương thích `sherpa_onnx` v2.0.4 (bỏ `dataDir`, bắt buộc `lexicon-vi.txt`, fallback khi `vietnamese_tn.fst` lỗi, log chi tiết `INIT_ERROR`, `message is Map`), mở rộng hiển thị lỗi lên 4 dòng, và viết hoa chữ đầu câu trong `interpolateTokens`, 13/13 tests pass.

---

## 7. Active Next Tasks (Theo thứ tự ưu tiên)
1. **Nhận feedback bản APK `v0.2.1-beta`** từ user trên thiết bị ROM nội địa (xác nhận tải/giải nén/khởi tạo giọng AI 1 chạm, chất lượng phát âm `sherpa_onnx`, tốc độ nói 5 Persona).
2. **Phase 2 mở rộng (`v0.2.x`):**
   - Bổ sung lựa chọn thêm gói giọng nam/nữ tiếng Việt khác (nếu cộng đồng phát hành) hoặc bộ clip **F5-TTS tiếng Việt** truyền cảm riêng cho 5 Persona (nén Opus 32–48kbps, `-16 LUFS`).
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
