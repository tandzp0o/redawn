# 03. Đặc tả Cá tính Bạn đồng hành, Giọng AI Mã nguồn mở & Pet Overlay Truyện tranh

## 1. Hệ thống Cá tính Bạn đồng hành / Quản gia (Companion Persona System)

Để app có chiều sâu cảm xúc và hợp gu nhiều nhóm người dùng, ReDawn tách biệt hoàn toàn 3 lớp:
**`Theme Pack (Màu sắc & Nền)` × `Persona Pack (Tính cách, Cách xưng hô & Giọng AI)` × `Pet Visual Pack (Hình ảnh nhân vật)`**

Người dùng có thể **phối tự do** (ví dụ: chọn tính cách & giọng trầm của *Tổng tài Lạnh lùng*, nhưng gắn lên hình ảnh *Chú mèo Mochi* và nền *Trà Matcha*).

### 1.1. Cấu trúc gói Persona (`persona.json` + `scripts.json`)
Mỗi câu thoại hỗ trợ biến động để cá nhân hóa ngay trên máy:
- `{nickname}`: Tên thân mật người dùng đặt (vd: *Minh*, *Lan*, *Cậu chủ*).
- `{user_pronoun}` / `{companion_pronoun}`: Cặp xưng hô tùy chọn (*mình–bạn*, *em–anh*, *tôi–cậu chủ*, *tôi–em*).
- `{pending_count}` / `{completed_count}`: Số việc còn lại / đã xong trong ngày.

### 1.2. Bốn Cá tính Khởi đầu (Starter Personas)

| ID | Tên hiển thị | Phong cách & Xưng hô mặc định | Chất giọng AI mục tiêu |
| --- | --- | --- | --- |
| `gentle_female` *(Mặc định)* | **Bạn đồng hành Dịu dàng** | Ấm áp, tinh tế, thấu cảm (*mình – bạn*) | Nữ giọng ấm áp, nhịp chậm vừa, dễ chịu mỗi sáng |
| `cheerful_female` | **Bạn thân Nhí nhảnh** | Tươi vui, giàu năng lượng, trêu nhẹ (*tớ – cậu* hoặc *mình – bạn*) | Nữ giọng sáng, lanh lợi, giàu ngữ điệu |
| `attentive_butler` | **Quản gia Tận tâm** | Điềm đạm, lịch thiệp, chu đáo (*tôi – cậu chủ / tiểu thư*) | Nam hoặc Nữ giọng chuẩn mực, rõ ràng, trang nhã |
| `cold_ceo_male` | **Tổng tài Lạnh lùng** | Ít lời, hơi nghiêm, nhưng quan tâm ngầm (*tôi – em* hoặc *tôi – cậu*) | Nam giọng trầm, dứt khoát, tiết chế cảm xúc |

#### Bảng đối chiếu lời thoại mẫu theo cùng 1 ngữ cảnh:

| Tình huống | Bạn đồng hành Dịu dàng | Bạn thân Nhí nhảnh | Quản gia Tận tâm | Tổng tài Lạnh lùng |
| --- | --- | --- | --- | --- |
| **Chào buổi sáng** | *"Chào buổi sáng {nickname}. Hôm nay cứ đi từng bước nhẹ nhàng thôi nhé."* | *"Dậy thôi {nickname} ơi! Nắng lên rồi, hôm nay tụi mình xử gọn nhé!"* | *"Chào buổi sáng {user_pronoun}. Mọi lịch trình hôm nay tôi đã sắp sẵn rồi ạ."* | *"Dậy rồi à {nickname}? Đừng lề mề nữa, xem việc hôm nay rồi bắt đầu đi."* |
| **Snooze nhiều lần** | *"Hôm nay có vẻ hơi thiếu ngủ đúng không? Chọn 1 việc nhẹ nhất làm trước thôi."* | *"Bấm hoãn hơi nhiều rồi nha! Vươn vai một cái cho tỉnh táo nào~"* | *"Có vẻ {user_pronoun} chưa đủ giấc. Tôi gợi ý dời bớt việc phụ sang chiều nay ạ."* | *"Ngủ cố thêm cũng mệt hơn thôi. Rửa mặt đi, nay chỉ cần xong việc chính là được."* |
| **Xong việc nặng** | *"Giỏi lắm {nickname}! Việc khó nhất xong rồi, uống ngụm nước nghỉ chút đi."* | *"Đỉnh quá trời! Xong ca khó rồi, tự thưởng một chút gì ngon đi nha!"* | *"Xin chúc mừng {user_pronoun}, hạng mục quan trọng nhất đã hoàn tất mỹ mãn."* | *"Làm tốt lắm. Biết ngay không làm khó được {user_pronoun} mà. Nghỉ 5 phút đi."* |
| **Thức khuya quá giờ ngủ** | *"Đã quá giờ ngủ rồi đó {nickname}, tạm gác lại để giữ sức cho ngày mai nhé."* | *"Êy giờ này còn cày gì nữa đó! Đi ngủ mau không mai lại gật gù bây giờ~"* | *"Thưa {user_pronoun}, đã quá giờ nghỉ ạ. Tôi xin phép dời các việc còn lại sang mai."* | *"Định thức đến sáng luôn à? Tắt máy ngủ ngay. Việc còn lại để mai tính."* |
| **Quay lại sau vài ngày** | *"Mừng {nickname} quay lại. Không sao hết, hôm nay chỉ cần làm 1 việc nhỏ thôi."* | *"Lâu lắm mới thấy mặt nha! Không cần bù hết đâu, khởi động nhẹ nhàng thôi!"* | *"Chào mừng {user_pronoun} trở lại. Mình bắt đầu từ một đầu việc nhỏ hôm nay nhé ạ."* | *"Cuối cùng cũng chịu xuất hiện rồi à. Đừng tự trách, làm từ việc dễ nhất trước đi."* |

### 1.3. Trình chỉnh sửa Bạn đồng hành Cá nhân (Custom Companion Editor)
Người dùng có thể đổi tên nhân vật, sửa cặp xưng hô và tự thêm/chỉnh sửa câu thoại riêng ngay trong app (lưu vào `config_json` của `installed_personas`).

---

## 2. Pipeline Giọng nói 100% AI Mã nguồn mở & Miễn phí

Ưu tiên hàng đầu của dự án là **giọng đọc truyền cảm, không mất phí API, không thu thập dữ liệu**. Hệ thống dùng kiến trúc 2 lớp:

### 2.1. Lớp 1: Câu thoại Cảm xúc Dựng sẵn (Pre-generated Open-Source AI Voices)
- **Công cụ tạo trên máy phát triển (`tools/generate_voices/`):**
  - **Tiếng Việt (ưu tiên số 1):** Dùng **F5-TTS** (bản fine-tune tiếng Việt mã nguồn mở) để tạo giọng nữ ấm áp, giọng nữ tươi sáng và giọng nam trầm với độ truyền cảm tự nhiên, nhấn nhá rõ hơi thở.
  - **Đa ngôn ngữ mở rộng (EN / JA / ZH — Phase 3):** Dùng **Kokoro-82M** / **XTTS-v2** / **CosyVoice** (đều mã nguồn mở).
- **Quy chuẩn đóng gói âm thanh:**
  - Chuẩn hóa âm lượng đều nhau ở mức `-16 LUFS` bằng `ffmpeg`.
  - Nén định dạng **Opus (`.ogg` / `.opus`) 32–48kbps** để giữ trọn độ ấm giọng nói mà mỗi clip 5–8 giây chỉ nặng **~35–60 KB** (100–150 clip cho cả 1 Persona chỉ khoảng **6–10 MB**).
- **Dung lượng cài đặt ban đầu (APK v0.1 → v0.2):** Đóng gói sẵn ~15–20 clip cốt lõi của `gentle_female` (~1.5–2 MB) ngay trong APK; các Persona đầy đủ tải thêm 1 chiều khi người dùng chọn.

### 2.2. Lớp 2: Đọc động Offline Trên máy (`sherpa_onnx` + Fallback)
Dùng để đọc **tên người dùng (`{nickname}`), ngày tháng và 1–3 đầu việc To-do quan trọng** trong màn hình Morning Briefing:
- **Chính (`sherpa_onnx` Flutter plugin):** Hỗ trợ cả Android & iOS, chạy offline 100% các model nhẹ mã nguồn mở như **Piper VITS** (`vi_VN`, ~20–60 MB) hoặc **Kokoro**. Model được tải riêng khi người dùng bật tùy chọn "Đọc To-do bằng giọng AI" để giữ APK cài đặt thật nhẹ.
- **Fallback mặc định:** Nếu người dùng chưa tải model `sherpa_onnx`, tự động dùng `flutter_tts` offline của hệ điều hành (tinh chỉnh `speechRate = 0.46`, `pitch = 1.0`, chèn dấu phẩy ngắt nhịp) hoặc chỉ hiển thị chữ trong bong bóng.

### 2.3. Kỹ thuật Ghép Âm thanh 3 Lớp & Background Ducking (`AudioAgentService`)
Khi tắt chuông báo thức buổi sáng → chuyển sang màn hình **Morning Briefing**:
1. **Nhạc nền Lo-fi / Piano ấm:** Phát liên tục ở mức âm lượng **12–15%** (audio ducking), fade-in 2 giây.
2. **Track 1 (AI Voice Clip):** Lời chào buổi sáng đúng phong cách Persona đang chọn.
3. **Track 2 (Dynamic Offline TTS):** Đọc ngày hiện tại + tối đa 3 To-do ưu tiên cao nhất hôm nay.
4. **Track 3 (AI Voice Clip):** Câu chốt ngắn truyền năng lượng.
5. **Xử lý `audio_session`:** Tự động tạm dừng nếu có cuộc gọi đến, và phát đúng kênh `USAGE_ALARM` khi đang đổ chuông.

---

## 3. Đặc tả Pet Overlay Bong bóng Truyện tranh (Comic Speech Bubble)

### 3.1. Bố cục Trực quan (Khớp thiết kế Truyện tranh)
- **Trạng thái nghỉ (Idle):**
  - Chỉ hiển thị nhân vật Pet nhỏ gọn (mặc định ~56–68dp, chỉnh được `0.8x – 1.3x`) bám sát mép trái hoặc phải màn hình, tự giảm độ mờ nhẹ (`overlay_opacity`) sau 5 giây không chạm để **không che chữ** khi đọc báo hay lướt mạng.
  - Kéo thả mượt dọc hai cạnh màn hình (tự hút dính vào mép gần nhất khi thả tay). Kéo xuống vùng "Ẩn tạm" ở đáy màn hình để thu gọn tới lần mở app sau.
- **Trạng thái nói (Speaking — Bung bong bóng thoại):**
  - Từ vị trí của Pet bung ra **bong bóng thoại truyện tranh** vẽ bằng Flutter `CustomPainter`:
    - Hình bầu dục / bo tròn hữu cơ nhẹ, nền sáng ấm (hoặc theo màu theme), viền nét mực truyện tranh mảnh rõ (`1.8px`).
    - **Đuôi bong bóng (Tail)** tự động đổi hướng trỏ chính xác về phía nhân vật Pet (trỏ phải nếu Pet bám mép phải, trỏ trái nếu Pet bám mép trái).
    - Nội dung dùng font chữ viết tay/truyện tranh hỗ trợ trọn vẹn dấu tiếng Việt (`Patrick Hand`), hiệu ứng hiện chữ mượt theo tốc độ đọc.
    - Thanh công cụ siêu nhỏ ở đáy bong bóng: nút `♡`, nút Micro-Action (nếu có, vd: `[Dời 2 việc]`), nút `×` đóng.
    - Tự động thu gọn sau `5–10 giây` (tính theo độ dài câu hoặc sau khi audio phát xong 1.5 giây).

### 3.2. Bộ Biểu cảm Sprite Nhẹ (Zero Lag)
Mỗi Pet Pack dùng **6 ảnh WebP/PNG nền trong suốt** kích thước chuẩn `256×256 px` (~40–80 KB/ảnh, tổng ~350 KB/Pet):
`idle`, `happy`, `sleepy`, `cheering`, `comforting`, `strict`.
Khi chuyển trạng thái chỉ đổi frame + hiệu ứng nhún nhẹ `AnimatedScale`/`AnimatedSlide` thuần Flutter — **không dùng video, không dùng 3D**, giúp lúc nghỉ tiêu tốn **~0% CPU**.

### 3.3. Chế độ Đầu ra (3 Modes + Thông minh)
Người dùng chọn tại Cài đặt hoặc đổi nhanh khi chạm giữ Pet:
1. **`text_only` (Chỉ chữ):** Chỉ bung bong bóng truyện tranh im lặng, không phát bất kỳ âm thanh nào.
2. **`sound_only` (Chỉ âm thanh):** Phát giọng AI (hoặc hiệu ứng chuông nhẹ nếu là thao tác nhỏ), không mở bong bóng che màn hình.
3. **`both` (Cả chữ & Âm thanh):** Hiện bong bóng thoại đồng bộ với giọng AI phát ra.
4. **Tùy chọn "Tự im lặng thông minh" (`auto_text_on_silent = 1`):** Trước khi phát tiếng, app kiểm tra nếu điện thoại đang ở chế độ *Im lặng / Rung* **và** *không kết nối tai nghe Bluetooth/có dây* → tự động chuyển lượt thoại đó sang **`text_only`** để không làm người dùng ngại nơi công cộng.

### 3.4. Quyền Android & Thích ứng iOS
- **Android:** Xin quyền `SYSTEM_ALERT_WINDOW` ("Hiển thị trên các ứng dụng khác") với màn hình hướng dẫn có hình minh họa trực quan (không bắt buộc — nếu từ chối, Pet vẫn hoạt động đầy đủ bên trong app ReDawn).
- **iOS:** Qua `CompanionDisplayAdapter`, bong bóng truyện tranh hiển thị ở đầu màn hình chính trong app và đồng bộ câu thoại ngắn mới nhất lên Home/Lock Screen Widget (Phase 4).
