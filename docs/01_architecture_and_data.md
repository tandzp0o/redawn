# 01. Kiến trúc Hệ thống, Cấu trúc Thư mục & Cơ sở dữ liệu Cục bộ

## 1. Triết lý Kiến trúc: Feature-First Clean Architecture (100% Dart)

Để ứng dụng **nhanh, nhẹ, mượt mà**, dễ bảo trì và chuyển sang iOS không phải viết lại phần lõi, toàn bộ code tổ chức theo mô hình **Feature-First** kết hợp **Platform Abstraction Adapters** tại tầng `core/adapters/`.

```text
lib/
├── main.dart                          # Entry point ứng dụng chính
├── overlay_main.dart                  # Entry point isolate riêng cho Android Pet Overlay
├── app.dart                           # MaterialApp + ThemeExtension + Riverpod root
├── core/
│   ├── adapters/                      # Tầng trừu tượng hóa phần cứng / OS (Android vs iOS)
│   │   ├── alarm_engine_adapter.dart
│   │   ├── companion_display_adapter.dart
│   │   └── voice_engine_adapter.dart
│   ├── database/
│   │   ├── app_database.dart          # Drift database + migration + wipe/backup helpers
│   │   ├── tables/                    # 12 bảng dữ liệu cục bộ
│   │   └── daos/                      # Data Access Objects theo từng miền
│   ├── theme/
│   │   ├── redawn_theme_tokens.dart   # ThemeExtension<RedawnThemeTokens>
│   │   ├── builtin_themes.dart        # 5 theme cozy đóng gói sẵn offline
│   │   └── theme_loader.dart          # Parse theme.json & ảnh nền cục bộ
│   ├── services/
│   │   ├── audio_agent_service.dart   # Điều phối just_audio + ducking + sherpa_onnx/flutter_tts
│   │   ├── silent_mode_detector.dart  # Kiểm tra âm lượng chuông / tai nghe
│   │   ├── pack_downloader_service.dart # Tải 1 chiều catalog.json & giải nén .zip
│   │   └── backup_service.dart        # Xuất/Nhập .redawn.json & Xóa sạch dữ liệu
│   └── utils/
├── features/
│   ├── onboarding/                    # Khởi tạo nhanh 4 bước (có thể bỏ qua)
│   ├── home/                          # Màn hình Hôm nay: Greeting, 1-tap Mood, To-do ưu tiên
│   ├── alarm/                         # CRUD báo thức, màn hình đổ chuông, Morning Briefing
│   ├── todo/                          # Quản lý việc cần làm, effort tag, reschedule
│   ├── routine/                       # Cài đặt lịch trình hằng ngày (Weekday / Weekend)
│   ├── empathy/                       # Personal Baseline EMA, Trigger Evaluator, Transparency Log
│   ├── companion/                     # Bộ sưu tập Persona, Pet visual picker, Custom script editor
│   ├── overlay/                       # Comic Speech Bubble painter + Pet Sprite + Overlay controller
│   ├── theme_studio/                  # Gallery Theme, Custom Theme Editor, Kho tải Pack tĩnh
│   ├── settings/                      # Chế độ âm thanh/chữ, Quyền Android, Backup/Wipe
│   └── test_lab/                      # Phòng thử nghiệm nhanh (Overlay, Trigger, Voice, Briefing)
```

---

## 2. Các Lớp Trừu tượng Đa nền tảng (`core/adapters/`)

### 2.1. `CompanionDisplayAdapter` — Hiển thị Bạn đồng hành xuyên nền tảng
Apple cấm vẽ cửa sổ nổi đè lên app khác trên iOS, trong khi Android cho phép. Do đó toàn bộ tầng Empathy Engine chỉ gọi một interface duy nhất:

```dart
abstract class CompanionDisplayAdapter {
  Future<bool> isSupported();
  Future<bool> hasPermission();
  Future<void> requestPermission();

  /// Hiển thị câu thoại kèm biểu cảm & hành động gợi ý
  Future<void> showMessage(CompanionBubblePayload payload);

  /// Thu gọn bong bóng về trạng thái nghỉ
  Future<void> collapseBubble();

  /// Lắng nghe thao tác người dùng: chạm Pet, bấm ♡, gạt bỏ, bấm Micro-Action
  Stream<CompanionUserAction> get userActions;
}
```

- **Triển khai Android (`AndroidOverlayDisplayAdapter`):** Dùng `flutter_overlay_window` vẽ Pet bám mép màn hình + bong bóng truyện tranh đè lên mọi app. Nếu người dùng tắt quyền overlay hoặc đang trong app ReDawn, tự động hiển thị mượt qua banner/bong bóng trong app.
- **Triển khai iOS (`IosCompanionDisplayAdapter`):** Hiển thị Pet & bong bóng truyện tranh ngay trong app ReDawn, đồng thời đẩy thông báo tương tác + cập nhật Home/Lock Screen Widget (qua `home_widget` / Live Activity ở Phase 4).

### 2.2. `VoiceEngineAdapter` — Điều phối Giọng AI Mã nguồn mở
- Lớp 1 (`PreRecordedClipPlayer`): phát clip Opus từ thư mục asset hoặc gói Persona đã tải về trên máy.
- Lớp 2 (`DynamicSpeechSynthesizer`): ưu tiên model **`sherpa_onnx`** (Piper VITS / Kokoro offline) nếu người dùng đã tải gói giọng động; tự động fallback sang `flutter_tts` offline của hệ thống hoặc chế độ `text_only` nếu chưa tải.

### 2.3. `AlarmEngineAdapter` — Bọc gói `alarm`
- Tách toàn bộ hàm đặt/hủy/lắng nghe luồng báo thức `Alarm.ringStream` sau một interface riêng để UI và Empathy Engine không phụ thuộc trực tiếp vào API của thư viện ngoài.

---

## 3. An toàn Isolate cho Android Pet Overlay

Trên Android, `flutter_overlay_window` chạy `overlay_main.dart` trong **một Dart Isolate riêng biệt** tách khỏi ứng dụng chính:
1. **Quy tắc vàng — Không mở Drift từ Overlay Isolate:** Mở SQLite cùng lúc từ 2 isolate dễ gây khóa database (`SQLITE_BUSY`) và tốn RAM. Chỉ **Main Isolate** giữ kết nối Drift.
2. **Giao tiếp 1 chiều dạng Payload nhẹ:** Khi cần hiện Pet hoặc đổi giao diện/câu thoại, Main Isolate đóng gói JSON gọn (`CompanionBubblePayload`: text, biểu cảm, theme màu bong bóng, vị trí, chế độ âm thanh) rồi gửi qua `FlutterOverlayWindow.shareData(...)`.
3. **Phản hồi ngược về Main Isolate:** Khi người dùng bấm `♡`, gạt bỏ, chạm check-in mood hoặc bấm Micro-Action trên bong bóng overlay, Overlay Isolate chỉ gửi event JSON nhẹ qua `overlayListener` để Main Isolate ghi xuống Drift và cập nhật `PersonalBaseline`.

---

## 4. Thiết kế Cơ sở dữ liệu Cục bộ (Drift / SQLite — 12 Bảng)

Toàn bộ dữ liệu nằm duy nhất trong file `redawn_local.sqlite` trong thư mục riêng tư của ứng dụng (`getApplicationDocumentsDirectory()`).

```sql
-- 1. Hồ sơ & Tùy chọn cá nhân (luôn chỉ có 1 dòng id = 1)
CREATE TABLE user_profile (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  nickname TEXT NOT NULL DEFAULT 'Bạn',
  user_pronoun TEXT NOT NULL DEFAULT 'bạn',           -- 'bạn', 'anh', 'em', 'cậu chủ'...
  companion_pronoun TEXT NOT NULL DEFAULT 'mình',     -- 'mình', 'em', 'tôi'...
  chronotype TEXT NOT NULL DEFAULT 'balanced',        -- 'early_bird' | 'balanced' | 'night_owl'
  onboarding_completed INTEGER NOT NULL DEFAULT 0,
  output_mode TEXT NOT NULL DEFAULT 'both',           -- 'text_only' | 'sound_only' | 'both'
  auto_text_on_silent INTEGER NOT NULL DEFAULT 1,     -- Tự im lặng khi máy bật Rung/Im lặng & không đeo tai nghe
  active_theme_id TEXT NOT NULL DEFAULT 'warm_cream',
  active_persona_id TEXT NOT NULL DEFAULT 'gentle_female',
  active_pet_id TEXT NOT NULL DEFAULT 'pet_mochi_cat',
  overlay_enabled INTEGER NOT NULL DEFAULT 1,
  overlay_size REAL NOT NULL DEFAULT 1.0,             -- 0.8 -> 1.3
  overlay_opacity REAL NOT NULL DEFAULT 0.92,
  overlay_edge_side TEXT NOT NULL DEFAULT 'right',    -- 'left' | 'right'
  overlay_y_ratio REAL NOT NULL DEFAULT 0.45,         -- Vị trí dọc 0.1 -> 0.85
  quiet_mode_enabled INTEGER NOT NULL DEFAULT 0,      -- Tắt hoàn toàn gợi ý chủ động tạm thời
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 2. Khung lịch trình hằng ngày (Daily Routine)
CREATE TABLE daily_routine_blocks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  day_type TEXT NOT NULL,                             -- 'weekday' | 'weekend'
  block_type TEXT NOT NULL,                           -- 'wake' | 'focus' | 'lunch' | 'slump' | 'commute_end' | 'wind_down' | 'sleep'
  label TEXT NOT NULL,
  start_minute INTEGER NOT NULL,                      -- Phút trong ngày: 0..1439 (VD: 07:30 = 450)
  end_minute INTEGER NOT NULL,
  strict_dnd INTEGER NOT NULL DEFAULT 0,              -- 1: Tuyệt đối không gửi tin nhắn chủ động
  is_enabled INTEGER NOT NULL DEFAULT 1
);
CREATE INDEX idx_routine_day_type ON daily_routine_blocks(day_type, block_type);

-- 3. Báo thức
CREATE TABLE alarms (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  label TEXT NOT NULL DEFAULT 'Báo thức',
  hour INTEGER NOT NULL,
  minute INTEGER NOT NULL,
  repeat_days_json TEXT NOT NULL DEFAULT '[]',        -- JSON array ISO weekday: [1,2,3,4,5]
  is_enabled INTEGER NOT NULL DEFAULT 1,
  ringtone_asset TEXT NOT NULL DEFAULT 'assets/audio/rings/morning_chime.ogg',
  persona_id TEXT,                                    -- Null = dùng Persona đang kích hoạt
  read_todos_after INTEGER NOT NULL DEFAULT 1,        -- 1: Chuyển sang Morning Briefing sau khi tắt
  snooze_minutes INTEGER NOT NULL DEFAULT 5,
  volume REAL NOT NULL DEFAULT 0.85,
  fade_in_seconds INTEGER NOT NULL DEFAULT 10,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 4. Việc cần làm (To-do List)
CREATE TABLE todos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  note TEXT,
  due_date DATETIME,
  reminder_time DATETIME,
  priority INTEGER NOT NULL DEFAULT 2,                -- 1: Thấp | 2: Vừa | 3: Cao
  effort_tag TEXT NOT NULL DEFAULT 'normal',          -- 'light' | 'normal' | 'heavy'
  is_completed INTEGER NOT NULL DEFAULT 0,
  reschedule_count INTEGER NOT NULL DEFAULT 0,
  completed_at DATETIME,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_todos_due_completed ON todos(is_completed, due_date);

-- 5. Nhật ký Mood Check-in 1 chạm
CREATE TABLE mood_checkins (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mood_code TEXT NOT NULL,                            -- 'low_battery' | 'overwhelmed' | 'calm' | 'energized'
  note TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_mood_created ON mood_checkins(created_at);

-- 6. Đường cơ sở cá nhân (Personal Baseline — EMA)
CREATE TABLE personal_baselines (
  metric_key TEXT PRIMARY KEY,                        -- 'avg_wake_minute' | 'avg_last_active_minute' | 'avg_snooze_count' | 'avg_daily_completion_rate' | 'avg_daily_task_count'
  ema_value REAL NOT NULL,
  sample_count INTEGER NOT NULL DEFAULT 0,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 7. Nhật ký sự kiện hành vi (đầu vào tính toán cục bộ)
CREATE TABLE behavioral_events (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  event_type TEXT NOT NULL,                           -- 'ALARM_ON_TIME' | 'ALARM_SNOOZE' | 'ALARM_LATE_DISMISS' | 'TODO_COMPLETE' | 'TODO_RESCHEDULE' | 'APP_ACTIVE' | 'MOOD_CHECKIN'
  score_delta INTEGER NOT NULL DEFAULT 0,
  context_json TEXT,                                  -- JSON bổ sung (vd: {"effort":"heavy","snooze_count":2})
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_events_type_time ON behavioral_events(event_type, created_at);

-- 8. Lịch sử tương tác Bạn đồng hành & Học phản hồi
CREATE TABLE companion_interactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  persona_id TEXT NOT NULL,
  trigger_reason TEXT NOT NULL,                       -- Mã trigger trong 02_empathy_engine_spec.md
  message_key TEXT NOT NULL,                          -- ID câu thoại đã phát/hiển thị
  delivery_mode TEXT NOT NULL,                        -- 'overlay' | 'in_app' | 'notification'
  hour_bucket INTEGER NOT NULL,                       -- 0..23 để học khung giờ ưa thích
  fatigue_score INTEGER NOT NULL DEFAULT 0,
  feedback TEXT NOT NULL DEFAULT 'none',              -- 'none' | 'loved' | 'dismissed' | 'snoozed'
  shown_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX idx_interactions_shown ON companion_interactions(shown_at, trigger_reason);

-- 9. Kho Theme đã cài (Mặc định + Tải thêm + Tự tạo)
CREATE TABLE installed_themes (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  is_builtin INTEGER NOT NULL DEFAULT 0,
  is_custom INTEGER NOT NULL DEFAULT 0,
  config_json TEXT NOT NULL,                          -- Nội dung theme.json
  local_dir_path TEXT,                                -- Thư mục chứa ảnh nền (nếu có)
  installed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 10. Kho Cá tính Bạn đồng hành / Quản gia đã cài
CREATE TABLE installed_personas (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  role_type TEXT NOT NULL,                            -- 'companion' | 'best_friend' | 'butler' | 'ceo' | 'custom'
  voice_gender TEXT NOT NULL,                         -- 'female' | 'male' | 'neutral'
  language_code TEXT NOT NULL DEFAULT 'vi',
  is_builtin INTEGER NOT NULL DEFAULT 0,
  config_json TEXT NOT NULL,                          -- persona.json + scripts.json tùy biến
  local_dir_path TEXT,
  installed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 11. Kho Nhân vật Pet hiển thị (tách rời để phối tự do)
CREATE TABLE installed_pets (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  is_builtin INTEGER NOT NULL DEFAULT 0,
  is_custom INTEGER NOT NULL DEFAULT 0,
  config_json TEXT NOT NULL,                          -- Danh sách sprite theo biểu cảm & kích thước gốc
  local_dir_path TEXT,
  installed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 12. Metadata kho clip giọng AI đã tạo sẵn / tải về
CREATE TABLE voice_clips (
  id TEXT PRIMARY KEY,
  persona_id TEXT NOT NULL,
  language_code TEXT NOT NULL DEFAULT 'vi',
  trigger_tag TEXT NOT NULL,                          -- Khớp với trigger_reason hoặc 'morning_greeting', 'closing'
  tone_variant TEXT NOT NULL DEFAULT 'default',
  transcript TEXT NOT NULL,                           -- Lời thoại hỗ trợ placeholder {nickname}...
  local_file_path TEXT NOT NULL,
  duration_ms INTEGER NOT NULL DEFAULT 0,
  last_played_at DATETIME
);
CREATE INDEX idx_clips_persona_tag ON voice_clips(persona_id, trigger_tag);
```

---

## 5. Cam kết Quyền riêng tư, Sao lưu & Xóa dữ liệu

1. **Không rò rỉ dữ liệu:** Ứng dụng không khai báo quyền đọc danh bạ, SMS, lịch sử cuộc gọi, vị trí GPS, hay truy cập ứng dụng khác.
2. **Sao lưu ngoại tuyến 100% (`backup_service.dart`):** Cho phép xuất toàn bộ bảng dữ liệu + theme tự tạo thành 1 file `redawn_backup_YYYYMMDD.redawn.json` để người dùng tự lưu trên máy hoặc chuyển sang điện thoại mới.
3. **Nút "Xóa sạch mọi dữ liệu" (1 chạm):** Xóa toàn bộ dòng dữ liệu cá nhân trong SQLite, xóa file ảnh/theme tự nhập và đưa app về trạng thái Onboarding ban đầu.
