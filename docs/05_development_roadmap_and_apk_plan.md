# 05. Quy trình Hoàn thiện App, Lộ trình Phát triển & Kế hoạch Bản APK Dùng thử

## 1. Tổng quan Quy trình Kỹ thuật (5 Giai đoạn)

Dự án đi theo quy trình cuốn chiếu: **dựng nền tảng chắc → ra sớm bản APK dùng thử đầy đủ luồng chính → sửa theo trải nghiệm thực tế trên điện thoại → hoàn thiện giọng AI & kho gói mở rộng → mở rộng iOS**.

| Giai đoạn | Tên giai đoạn | Mục tiêu chính | Đầu ra (Deliverable) |
| --- | --- | --- | --- |
| **Phase 0** | **Thiết lập Môi trường & Khung Dự án** | Cài đặt Flutter + Android SDK, khởi tạo repo, dựng Drift DB (12 bảng), Riverpod, bộ 5 Theme cozy & font offline | Project build sạch `flutter analyze` + `flutter test` |
| **Phase 1** | **Bản APK Dùng thử Đầu tiên (`v0.1.0-alpha`)** | Đóng gói đầy đủ các tính năng cốt lõi để bạn cài trực tiếp lên máy Android dùng thử & góp ý | File `app-release.apk` & `app-arm64-v8a-release.apk` + Phòng thử nghiệm (`Test Lab`) |
| **Phase 2** | **Sửa theo Feedback & Full Giọng AI Mã nguồn mở** | Tinh chỉnh UI/Overlay/Báo thức theo cảm nhận thực tế + chạy pipeline F5-TTS tiếng Việt đầy đủ + tích hợp `sherpa_onnx` | Bản `v0.2.0-beta` có giọng nói truyền cảm đầy đủ |
| **Phase 3** | **Kho Tải Gói Tĩnh, Đa ngôn ngữ & Sao lưu** | Hoàn thiện Pack Store 1 chiều (Theme/Pet/Persona/Voice), Xuất/Nhập `.redawn.json`, i18n (VI/EN/JA/ZH) | Bản `v0.3.0-rc` |
| **Phase 4** | **Tối ưu Pin/Doze & Mở rộng iOS** | Đo hiệu năng/pin thực tế, hoàn thiện `IosCompanionDisplayAdapter` (Widget + Live Activity) | Bản `v1.0.0` đa nền tảng |

---

## 2. Phase 0 — Thiết lập Môi trường (Hiện trạng Máy Phát triển)

Qua kiểm tra môi trường hiện tại trên máy (`d:\redawn`):
- **Đã sẵn sàng:** OpenJDK 21 (`JAVA_HOME`), Git 2.56, Python 3.12, `winget`, ổ `D:` còn ~1.48 TB trống.
- **Chưa cài đặt:** **Flutter SDK** và **Android SDK** (cần cài để biên dịch APK).
- **Kế hoạch cài đặt sạch:** Cài Flutter SDK vào `D:\dev\flutter` và Android Command-line Tools / SDK vào `D:\dev\android-sdk`, chạy `flutter doctor` xác nhận xanh toàn bộ cho mục tiêu Android trước khi khởi tạo dự án.

---

## 3. Phase 1 — Phạm vi Chi tiết Bản APK Dùng thử Đầu tiên (`v0.1.0-alpha`)

Mục tiêu của **APK v0.1** là bạn **cài lên điện thoại dùng thật hằng ngày được ngay** (báo thức sáng, ghi To-do, bật Pet Overlay ngoài màn hình chính, đổi Theme, thử 4 Cá tính) mà không cần chờ hoàn thiện kho tải cloud hay bộ 600 clip audio.

### 3.1. Những gì CÓ SẴN trong APK `v0.1.0-alpha`
1. **Giao diện Cozy & Theme Studio hoàn chỉnh:**
   - Onboarding 4 bước nhanh (tên, cá tính, lịch trình, quyền).
   - 4 tab chính (*Hôm nay · Báo thức · Đồng hành · Giao diện & Cài đặt*) mượt mà, dùng font offline (`Nunito`, `Be Vietnam Pro`, `Patrick Hand`).
   - 5 Theme đóng gói sẵn + **Trình tùy chỉnh Theme cá nhân** (đổi màu, chọn ảnh nền từ thư viện máy, chỉnh độ bo góc & kích thước Pet).
2. **To-do List cục bộ đầy đủ (`drift` SQLite):**
   - Thêm/sửa/xóa việc, chọn độ ưu tiên (`1–3`) và độ nặng (`Nhẹ / Vừa / Nặng`), đánh dấu hoàn thành, dời lịch 1 chạm (tự động ghi nhận cho Empathy Engine).
3. **Báo thức & Morning Briefing chạy thật (`alarm` package):**
   - Đặt/bật/tắt/lặp lại theo thứ trong tuần, màn hình đổ chuông toàn màn hình khi khóa máy, snooze, chuyển tiếp sang **Morning Briefing** (nhạc nền lo-fi ducking + câu chào mẫu + đọc To-do hôm nay qua TTS offline của máy).
4. **Pet Overlay Bong bóng Truyện tranh (`flutter_overlay_window`):**
   - Nhân vật Pet gọn bám mép màn hình (kéo thả đổi cạnh trái/phải, mờ nhẹ khi nghỉ), bung **bong bóng thoại viền nét truyện tranh** có đuôi trỏ đúng hướng nhân vật.
   - Đủ **4 Cá tính khởi đầu** (*Dịu dàng, Nhí nhảnh, Quản gia, Tổng tài*) với bộ lời thoại tiếng Việt phân biệt rõ + 6 biểu cảm sprite starter + trình sửa lời thoại cá nhân.
   - Đủ **3 Chế độ đầu ra** (`Chỉ chữ`, `Chỉ âm thanh`, `Cả hai`) + công tắc *"Tự im lặng thông minh"*.
   - **Âm thanh trong v0.1:** Kèm nhạc nền lo-fi, hiệu ứng chuông cozy và bộ clip giọng starter mẫu (~10–15 câu cốt lõi) + TTS offline để kiểm chứng trọn vẹn luồng âm thanh & audio ducking (full bộ hàng trăm clip AI sẽ sinh ở Phase 2).
5. **Empathy Engine v1 (Động viên đúng lúc):**
   - Thiết lập Lịch trình hằng ngày (4 mẫu + kéo chỉnh giờ Ngày thường/Cuối tuần).
   - Mood Check-in 1 chạm + Đường cơ sở cá nhân (EMA) + 12 Trigger 2 chiều + Chống làm phiền DND + Nút phản hồi `♡` / `×` + Nhật ký thấu hiểu.
6. **Phòng Thử nghiệm (`Test Lab`) tích hợp sẵn trong Cài đặt:**
   - Giúp bạn **không phải đợi 1–2 tuần** vẫn kiểm tra được hết tính năng ngay trong buổi đầu cài APK:
     - Bấm `[Thử bung Bong bóng Pet ngay]` (chọn bất kỳ 1 trong 4 Cá tính & chế độ Text/Sound/Both).
     - Bấm `[Giả lập Ngủ muộn quá giờ]` / `[Giả lập Snooze 3 lần]` / `[Giả lập Xong việc nặng]` để xem Empathy Engine phản hồi thực tế.
     - Bấm `[Test Báo thức sau 10 giây]` và `[Nghe thử Morning Briefing]` ngay lập tức.

### 3.2. Checklist Kiểm thử trước khi giao file APK v0.1 cho bạn
- `flutter analyze` → 0 error.
- `flutter test` → toàn bộ unit test cho **Empathy Engine (EMA, DND, Anti-Spam, Trigger)**, **Drift DAOs**, và **Theme JSON Parser** đều PASS.
- Build release APK (`flutter build apk --release --split-per-abi`) và kiểm tra dung lượng APK gọn nhẹ (mục tiêu `< 35 MB` cho bản `arm64-v8a`).

### 3.3. Checklist Dùng thử Thực tế trên Máy của Bạn (Sau khi cài APK v0.1)
Khi cầm máy test bản đầu tiên, bạn chỉ cần đánh giá 7 điểm sau để mình cập nhật chính xác cho Phase 2:
1. **Cảm giác UI & Tốc độ:** Mở app, chuyển tab, cuộn danh sách có mượt và mang lại cảm giác cozy/dễ gần chưa?
2. **Thẩm mỹ Bong bóng Truyện tranh:** Kích thước Pet, hướng đuôi bong bóng, font chữ, độ dễ đọc khi đè lên app khác (Facebook/TikTok/Trình duyệt) có bị vướng hay quá to/nhỏ không?
3. **3 Chế độ Âm thanh/Chữ:** Chuyển giữa `Chỉ chữ`, `Chỉ âm thanh`, `Cả hai` và tự im lặng có hoạt động đúng ý không?
4. **Tính cách AI:** Giọng văn của 4 cá tính (*Dịu dàng, Nhí nhảnh, Quản gia, Tổng tài*) có tự nhiên, cuốn hút không — cần thêm bớt cá tính nào?
5. **Báo thức thực tế:** Hẹn giờ thật rồi khóa màn hình (hoặc để qua đêm) xem chuông có kêu đúng giờ và mở được Morning Briefing không?
6. **Lịch trình & Động viên:** Việc nhập Lịch trình hằng ngày có nhanh gọn không, các tình huống giả lập trong Test Lab có hợp lý không?
7. **Tùy chỉnh Theme:** Đổi 5 theme sẵn & tự chọn màu/ảnh nền từ máy có dễ dùng không?

---

## 4. Phase 2 → Phase 4 (Hoàn thiện sau khi nhận Feedback APK v0.1)

- **Phase 2 (`v0.2.0-beta`):**
  - Sửa toàn bộ điểm chưa ưng ý từ trải nghiệm thật trên máy của bạn (bố cục bong bóng, kích thước Pet, màu sắc, cách đặt báo thức, lời thoại Persona).
  - Chạy script Python (`tools/generate_voices/`) dùng **F5-TTS tiếng Việt** tạo trọn bộ **100–150 câu thoại truyền cảm** cho từng Persona (ưu tiên tinh chỉnh kỹ nhất gói **Giọng Nữ Dịu dàng** trước, sau đó đến Nhí nhảnh, Quản gia, Tổng tài), chuẩn hóa `-16 LUFS` và nén Opus.
  - Tích hợp **`sherpa_onnx`** (Piper VITS tiếng Việt) tải tùy chọn để đọc tên & To-do bằng giọng neural offline mượt mà hơn TTS mặc định.
  - Hoàn thiện bộ ảnh sprite Pet vẽ chỉn chu theo từng biểu cảm + công cụ cắt tròn/bo viền khi người dùng tự tải ảnh nhân vật lên.
- **Phase 3 (`v0.3.0-rc`):**
  - Ra mắt **Kho tải Gói Tĩnh** (1 chiều, 0 telemetry) trên GitHub Releases / Cloudflare R2 cho Theme, Pet, Persona và Gói giọng nói.
  - Hoàn thiện Sao lưu/Khôi phục `.redawn.json`, chia sẻ Theme tự tạo, và hỗ trợ đa ngôn ngữ (`vi`, `en`, `ja`, `zh`).
- **Phase 4 (`v1.0.0`):**
  - Tối ưu sâu thời lượng pin trên các hãng Android (Xiaomi/Oppo/Samsung) và triển khai `IosCompanionDisplayAdapter` (Home/Lock Screen Widget + Live Activity) để phát hành bản iOS dùng chung 100% codebase Flutter.
