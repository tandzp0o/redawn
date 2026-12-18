# 02. Đặc tả Bộ phân tích Tâm lý & Động viên Đúng lúc (On-Device Empathy Engine)

## 1. Vì sao ngưỡng cứng thất bại & Nguyên lý của ReDawn

Mỗi người có nhịp sinh học và tâm lý hoàn toàn khác nhau:
- Một bạn lập trình viên hay thức đến 1:30 sáng là **bình thường**, nếu app cứ sau 23:30 lại nhắc "bạn đang căng thẳng" sẽ gây khó chịu.
- Một người có thói quen đặt báo thức dự phòng cách nhau 5 phút và bấm snooze 2 lần mỗi sáng không hẳn là đang kiệt sức.
- Ngược lại, một người bình thường dậy 06:30, hoàn thành 80% To-do mỗi ngày, bỗng 2 hôm liền snooze 4 lần và bỏ dở hết việc nặng → đó chính là tín hiệu tụt năng lượng thực sự.

Vì vậy, ReDawn vận hành theo **Kiến trúc 3 tầng 100% On-Device** (chỉ dùng dữ liệu trong SQLite của chính người dùng, tính toán dưới 2ms, **không gửi dữ liệu đi đâu**):

```text
[Tầng 1: Lịch trình hằng ngày]  +  [Tầng 2: Đường cơ sở cá nhân (EMA)]
                 │                                │
                 └──────────────┬─────────────────┘
                                ▼
             [Tầng 3: Đánh giá Trigger 2 chiều & Hàng rào DND]
                                │
                                ▼
           [Pet Overlay / Trong App] ──► Phản hồi 1 chạm (♡ / Gạt bỏ)
                                               │
                                               └──► Tự điều chỉnh trọng số & cooldown
```

---

## 2. Tầng 1: Lịch trình hằng ngày (Daily Routine Input)

Việc người dùng khai báo nhanh lịch trình giúp app **hiểu đúng ngay từ Ngày 1** mà không cần chờ đợi tích lũy dữ liệu, đồng thời tạo ra các "vùng cấm làm phiền" tuyệt đối chính xác.

### 2.1. Nhập nhanh trong 20–30 giây (Presets + Tách Ngày thường / Cuối tuần)
Người dùng chọn 1 mẫu gần nhất rồi kéo chỉnh giờ trên thanh timeline trực quan (có thể tắt riêng cuối tuần nếu không muốn bị nhắc):

| Mẫu cài sẵn | Thức dậy (`wake`) | Tập trung (`focus`) | Nghỉ trưa (`lunch`) | Dễ tụt pin (`slump`) | Tan làm/học (`commute_end`) | Thư giãn (`wind_down`) | Đi ngủ (`sleep`) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Dân văn phòng** | 06:45 | 08:30–11:45, 13:30–17:00 | 12:00–13:15 | 15:00–16:00 | 17:30 | 20:30–22:30 | 23:00 |
| **Sinh viên** | 07:15 | 08:00–11:30, 14:00–17:00 | 11:45–13:30 | 15:30–16:30 | 17:30 | 21:00–23:30 | 23:45 |
| **Freelancer** | 08:30 | 09:30–12:00, 14:30–18:00 | 12:15–14:00 | 16:00–17:00 | 18:30 | 21:30–00:00 | 00:30 |
| **Ca đêm / Cú đêm** | 13:30 | 20:00–02:00 | 18:00–19:00 | 02:30–03:30 | 05:00 | 05:30–06:30 | 07:00 |

### 2.2. Cách Lịch trình điều khiển Empathy Engine
1. **Bảo vệ vùng cấm (`strict_dnd = 1` tại `focus` và `sleep`):** Trong giờ tập trung sâu hoặc giờ ngủ, Pet **tuyệt đối không tự bật bong bóng** (trừ khi người dùng chủ động chạm vào Pet).
2. **Khung giờ vàng (`Golden Windows`):** Các khoảng giao thoa `lunch`, `slump`, `commute_end`, `wind_down` là lúc được phép xuất hiện nếu có tín hiệu phù hợp.
3. **Phát hiện Lệch lịch trình (`Schedule Drift`):**
   - Nếu đang mở app sửa/thêm To-do **sau giờ `sleep` từ 45 phút trở lên** → kích hoạt nhận diện thức khuya/OT.
   - Nếu qua giờ `commute_end` mà vẫn còn $\ge 2$ việc ưu tiên cao chưa xong → nhận diện áp lực cuối ngày.
4. **Tự đồng bộ nhẹ nhàng:** Nếu 7 ngày liên tiếp giờ hoạt động thực tế lệch hơn 60 phút so với lịch đã nhập, app hiển thị gợi ý 1 lần: *"Dạo này thấy nhịp sinh hoạt của bạn có thay đổi, có muốn cập nhật lại lịch trình không?"*.

---

## 3. Tầng 2: Đường cơ sở Cá nhân (Personal Baseline — EMA)

App duy trì 5 chỉ số đường cơ sở trong bảng `personal_baselines` bằng công thức **Trung bình trượt hàm mũ (EMA)** với hệ số thích nghi $\alpha = 0.2$:

$$\text{EMA}_{\text{mới}} = 0.2 \times \text{Giá trị hôm nay} + 0.8 \times \text{EMA}_{\text{cũ}}$$

| `metric_key` | Ý nghĩa | Giá trị khởi tạo (Ngày 1–6) |
| --- | --- | --- |
| `avg_wake_minute` | Phút thức dậy bình thường trong ngày | Lấy từ khối `wake` của Lịch trình |
| `avg_last_active_minute` | Thời điểm mở app cuối ngày | Lấy từ `sleep - 30 phút` |
| `avg_snooze_count` | Số lần snooze báo thức trung bình mỗi sáng | Mặc định `1.0` (hoặc `2.0` với `night_owl`) |
| `avg_daily_completion_rate` | Tỉ lệ % việc hoàn thành trong ngày | Mặc định `0.65` |
| `avg_daily_task_count` | Số lượng To-do trung bình tạo mỗi ngày | Mặc định `4.0` |

**Cách phát hiện bất thường theo cá nhân (từ Ngày 7 trở đi, `sample_count >= 5`):**
- **Lệch nhịp ngủ/dậy:** Tắt báo thức muộn hơn `avg_wake_minute + 35 phút`, hoặc số lần snooze hôm nay $\ge \max(3, \lceil \text{avg\_snooze\_count} \times 2 \rceil)$.
- **Tụt tỉ lệ hoàn thành:** Tỉ lệ hoàn thành 2 ngày liên tiếp $< 0.45 \times \text{avg\_daily\_completion\_rate}$.

---

## 4. Tầng 3: Danh mục 12 Trigger 2 Chiều & Học Phản hồi

Thay vì chỉ đợi người dùng buồn mới nói, hệ thống động viên theo **cả 2 chiều** (An ủi đúng lúc + Khen thưởng tích cực):

| # | Mã `trigger_reason` | Nhóm | Điều kiện kích hoạt | Hành động gợi ý (Micro-Action) |
| --- | --- | --- | --- | --- |
| 1 | `morning_snooze_drift` | Chăm sóc sáng | Snooze vượt baseline hoặc tắt báo thức muộn $> 35$ phút | Gợi ý giữ lại 1–2 việc quan trọng nhất sáng nay |
| 2 | `late_night_overtime` | Nhắc nghỉ ngơi | Dùng app sửa/thêm To-do sau `sleep + 45 phút` | Nút 1 chạm: *"Dời việc chưa gấp sang ngày mai"* |
| 3 | `task_reschedule_pileup` | Giảm tải áp lực | Dời lịch $\ge 3$ task trong 24h hoặc 1 task bị dời $\ge 3$ lần | Gợi ý tách nhỏ task hoặc dời bớt task nhẹ |
| 4 | `completion_drop` | Động viên vượt chững | Tỉ lệ hoàn thành 2 ngày liền $< 45\%$ baseline cá nhân | *"Chọn 1 việc nhỏ nhất làm trong 5 phút"* |
| 5 | `comeback_after_absence` | Đón quay lại | Không mở app $\ge 3$ ngày rồi mở lại | Nút *"Bắt đầu nhẹ từ 1 việc hôm nay"* |
| 6 | `heavy_task_completed` | **Khen thưởng** | Vừa tick xong 1 task có `effort_tag = 'heavy'` | Đánh dấu mood / nghỉ uống nước 5 phút |
| 7 | `all_daily_tasks_done` | **Khen thưởng** | Hoàn thành 100% task hôm nay (tối thiểu 2 task) | Ghi nhận hoàn thành ngày & tắt nhắc tối |
| 8 | `end_of_workday_decompress` | Chuyển nhịp | Khung `commute_end` khi còn task tồn hoặc vừa qua giờ tan làm | Gợi ý chốt sổ ngày hôm nay |
| 9 | `afternoon_slump_boost` | Tiếp sức giữa ngày | Trong khung `slump` nếu người dùng mở app hoặc mới check-in | Nhắc đứng dậy vươn vai / uống nước |
| 10 | `manual_mood_low` | Chủ động check-in | Người dùng chọn mood `low_battery` (🪫 Cạn pin) | Bật chế độ "Ngày nhẹ nhàng" (lọc bớt task) |
| 11 | `manual_mood_overwhelmed` | Chủ động check-in | Người dùng chọn mood `overwhelmed` (🌀 Hơi rối) | Chọn giúp 1 việc duy nhất để làm trước |
| 12 | `manual_mood_energized` | **Khen thưởng** | Người dùng chọn mood `energized` (☀️ Ổn áp) | Cổ vũ ngắn theo đúng cá tính Persona |

### 4.1. Vòng học Phản hồi 1 Chạm (On-Device Preference Adaptation)
Dưới mỗi bong bóng thoại có nút nhỏ `♡` (Đúng lúc / Thích) và cử chỉ vuốt/bấm `×` (Lúc khác). App lưu trọng số ưu tiên theo `(trigger_reason, hour_bucket)`:
- Bấm **`♡`**: Cộng `+1` điểm ưu tiên cho khung giờ đó & tăng xác suất chọn mẫu thoại cùng sắc thái.
- Bấm **`×` / gạt bỏ**: Trừ `-1` điểm ưu tiên cho khung giờ đó; nếu gạt bỏ **2 lần liên tiếp** bất kỳ câu chủ động nào → tự động kích hoạt **cooldown 48–72 giờ** không tự hiện tin nhắn (trừ khi người dùng tự chạm Pet).

### 4.2. Hàng rào Chống Làm phiền Tuyệt đối (Anti-Spam Guardrails)
1. **Chế độ Yên tĩnh (`quiet_mode_enabled = 1`):** Tắt 100% tin nhắn tự động, Pet chỉ nói khi được chạm vào.
2. **Vùng cấm Lịch trình:** Không bao giờ tự bật trong khối `focus` và `sleep` (`strict_dnd = 1`).
3. **Giới hạn tần suất:** Tối đa **2 tin nhắn chủ động/ngày** (tối đa 1 tin an ủi/nhắc nhở + 1 tin khen ngợi; người dùng có thể chỉnh về 1/ngày hoặc 0/ngày).
4. **Khoảng cách an toàn:** Hai lần chủ động xuất hiện phải cách nhau tối thiểu **3 tiếng** (ngoại trừ phản hồi ngay lập tức khi người dùng tự check-in mood hoặc vừa hoàn thành task `heavy`).

---

## 5. Bảng Minh bạch & Quyền kiểm soát của Người dùng

Người dùng luôn biết rõ vì sao app phản hồi như vậy thông qua mục **Nhật ký thấu hiểu** trong tab *Đồng hành*:
- Bật/tắt độc lập từng nguồn tín hiệu: `[✓] Nhịp báo thức`, `[✓] Tiến độ To-do`, `[✓] Hoạt động khuya`, `[✓] Mood Check-in`.
- Xem câu giải thích đơn giản cho từng lần xuất hiện (ví dụ: *"Hiển thị lúc 23:55 vì bạn đang thêm việc muộn hơn giờ ngủ 23:00 đã cài 55 phút"*).
- Nút **"Đặt lại dữ liệu học thói quen"** để xóa bảng `personal_baselines` & `behavioral_events` nếu người dùng vừa đổi công việc/múi giờ sinh hoạt mà không mất To-do hay Báo thức.
