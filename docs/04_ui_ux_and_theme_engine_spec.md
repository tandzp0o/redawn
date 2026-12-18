# 04. Thiết kế Giao diện Cozy & Hệ thống Theme Tùy chỉnh / Tải thêm

## 1. Nguyên tắc Giao diện Cozy, Thân thuộc & Mượt 60/120fps

1. **Tông màu ấm áp, không chói mắt:** Tránh trắng tinh (`#FFFFFF`) hay đen tuyệt đối (`#000000`). Dùng nền giấy kem ấm, xanh lá trà dịu, hoặc than ấm ban đêm kết hợp màu nhấn mềm mại.
2. **Bo góc mềm & khoảng thở rõ ràng:** Thẻ (card) bo tròn `18–24px`, viền mảnh nhẹ hoặc đổ bóng rất khẽ (`elevation <= 1`), tránh giao diện dày đặc chữ.
3. **Font chữ đóng gói offline 100% (`assets/fonts/`):**
   - `Nunito`: Tiêu đề mềm mại, số đồng hồ lớn.
   - `Be Vietnam Pro`: Nội dung To-do, cài đặt rõ nét, hiển thị chuẩn dấu tiếng Việt.
   - `Patrick Hand`: Chữ trong bong bóng thoại truyện tranh của Pet.
4. **Quy tắc hiệu năng mượt mà trên mọi máy:**
   - **Không dùng `BackdropFilter` (blur theo thời gian thực)** trong danh sách cuộn hay thẻ lặp để tránh tụt FPS trên máy tầm trung.
   - Tách widget nhỏ, dùng `const` constructor triệt để, ảnh nền nén WebP tối ưu độ phân giải màn hình và cache trước.

---

## 2. Sơ đồ Màn hình & Luồng Điều hướng

### 2.1. Onboarding Lần đầu (4 bước gọn nhẹ — bỏ qua được)
1. **Chào hỏi & Xưng hô:** Nhập tên thân mật (`nickname`) + chọn cặp xưng hô.
2. **Chọn Bạn đồng hành / Quản gia:** Nghe thử giọng & xem biểu cảm 4 cá tính khởi đầu (*Dịu dàng, Nhí nhảnh, Quản gia, Tổng tài*).
3. **Thiết lập Lịch trình nhanh:** Chọn 1 trong 4 mẫu (*Văn phòng, Sinh viên, Freelancer, Ca đêm*) + kéo chỉnh giờ ngủ/dậy.
4. **Quyền cần thiết (Cozy Permissions):** Giải thích rõ lý do từng quyền (*Báo thức chính xác*, *Thông báo*, *Hiển thị Pet Overlay*) — không ép buộc, không làm người dùng bối rối.

### 2.2. 4 Tab Chính trên Thanh Điều hướng Đáy (Bottom Navigation)

| Tab | Tên | Thành phần chính trên màn hình |
| --- | --- | --- |
| **1** | **Hôm nay** | • **Thẻ Bạn đồng hành + Bong bóng truyện tranh** ở đầu trang (chạm vào để nghe câu động viên hoặc xem gợi ý).<br>• **Thanh Mood Check-in 1 chạm:** 4 icon 🪫 Cạn pin · 🌀 Hơi rối · ☁️ Bình thường · ☀️ Ổn áp.<br>• **Tóm tắt Lịch trình hiện tại** (vd: *"Đang trong giờ tập trung đến 17:00"*).<br>• **Danh sách To-do hôm nay:** Thêm nhanh 1 dòng, tick hoàn thành (hiệu ứng cozy nhẹ), vuốt/bấm để dời ngày, gắn tag độ nặng (`Nhẹ / Vừa / Nặng`). |
| **2** | **Báo thức** | • Thẻ báo thức lớn dễ nhìn, nút bật/tắt mượt.<br>• Sheet Thêm/Sửa báo thức: Giờ, ngày lặp, nhạc chuông, **Persona đọc buổi sáng**, bật/tắt đọc To-do sau báo thức, thời gian snooze, tăng âm lượng từ từ (fade-in).<br>• **Màn hình Đổ chuông Toàn màn hình** → trượt tắt chuông chuyển mượt sang **Màn hình Morning Briefing** (sóng âm + phụ đề + danh sách việc hôm nay). |
| **3** | **Đồng hành** | • Hồ sơ Bạn đồng hành đang dùng (đổi nhanh cá tính / xưng hô / sửa câu thoại riêng).<br>• Bộ chọn **Hình ảnh Pet** (hoặc tải ảnh từ thư viện máy làm avatar Pet).<br>• **Trình chỉnh Lịch trình hằng ngày** (Ngày thường / Cuối tuần).<br>• **Nhật ký thấu hiểu:** Xem lý do vì sao Pet xuất hiện gần đây & bật/tắt từng nguồn tín hiệu. |
| **4** | **Giao diện & Cài đặt** | • **Thư viện Theme:** 5 mẫu cài sẵn + mẫu đã tải + nút **Tạo Theme riêng**.<br>• **Kho Tải miễn phí (Pack Store):** Tải Theme / Pet / Persona / Gói giọng nói (chỉ tải khi bấm mở).<br>• **Cài đặt Pet Overlay & Âm thanh:** Bật/tắt overlay, kích thước, độ mờ, chế độ `Chỉ chữ / Chỉ âm thanh / Cả hai`, tự im lặng thông minh.<br>• **Sao lưu & Quyền riêng tư:** Xuất/Nhập `.redawn.json`, Xóa toàn bộ dữ liệu.<br>• **Phòng thử nghiệm (Test Lab — có ở bản Alpha/Beta):** Nút bấm test ngay Overlay, thử các Trigger tâm lý và Morning Briefing. |

---

## 3. Hệ thống Theme Engine Dữ liệu hóa (`theme.json`)

Toàn bộ giao diện đọc trực tiếp từ `RedawnThemeTokens` (`ThemeExtension` trong Flutter), giúp **đổi theme tức thì không cần khởi động lại app** và cho phép tải thêm không giới hạn.

### 3.1. Cấu trúc chuẩn `theme.json`

```json
{
  "id": "warm_cream",
  "name": "Kem Sáng Ấm",
  "version": 1,
  "isDark": false,
  "colors": {
    "background": "#FBF7F0",
    "surface": "#FFFDF9",
    "surfaceVariant": "#F3ECE0",
    "primary": "#D97B59",
    "onPrimary": "#FFFFFF",
    "secondary": "#7A9E7E",
    "textPrimary": "#2F2621",
    "textSecondary": "#7A6C63",
    "bubbleBackground": "#FFFFFF",
    "bubbleBorder": "#2F2621",
    "bubbleText": "#2F2621"
  },
  "typography": {
    "uiFontFamily": "BeVietnamPro",
    "displayFontFamily": "Nunito",
    "bubbleFontFamily": "PatrickHand"
  },
  "shape": {
    "cardRadius": 20.0,
    "buttonRadius": 16.0,
    "bubbleBorderWidth": 1.8
  },
  "backgroundImage": {
    "assetOrPath": null,
    "opacity": 0.18
  }
}
```

### 3.2. Năm Theme Cozy Đóng gói Sẵn Offline

| ID | Tên Theme | Bảng màu chủ đạo | Cảm giác mang lại |
| --- | --- | --- | --- |
| `warm_cream` *(Mặc định sáng)* | **Kem Sáng Ấm** | Kem giấy `#FBF7F0`, đất nung `#D97B59`, chữ nâu `#2F2621` | Ấm áp như trang sổ tay buổi sáng |
| `lofi_rain_night` *(Mặc định tối)* | **Đêm Mưa Lo-fi** | Than ấm `#1B1918`, thẻ `#262321`, hổ phách dịu `#E6A15C` | Dịu mắt ban đêm, thư giãn |
| `matcha_tea` | **Trà Matcha** | Xanh kem `#F3F7F1`, xanh matcha `#658B67`, gỗ nhạt `#C7A27C` | Tươi mát, thanh tĩnh, tập trung |
| `pastel_dusk` | **Hoàng Hôn Pastel** | Hồng kem `#FDF4F5`, oải hương `#9B89B3`, đào `#E5989B` | Mơ màng, nhẹ nhàng |
| `manga_minimal` | **Truyện Tranh Minimal** | Giấy trắng ngà `#FAF9F5`, viền mực mảnh `#1F1F1F`, nhấn xanh cobalt `#4A6FA5` | Sắc nét kiểu trang manga sạch sẽ |

### 3.3. Trình Tùy chỉnh Theme Cá nhân (Custom Theme Studio)
Người dùng có thể nhân bản từ 1 theme có sẵn để tự chỉnh:
- Bảng màu chính, màu nền, màu thẻ, màu bong bóng thoại.
- Chọn **ảnh nền từ thư viện máy** + thanh kéo chỉnh độ mờ ảnh nền để chữ vẫn rõ nét.
- Chỉnh độ bo góc thẻ (`12 – 28px`), độ dày viền bong bóng truyện tranh, kích thước & độ mờ Pet Overlay.
- **Xuất file `theme.json`** chia sẻ cho bạn bè hoặc nhập lại vào máy khác.

---

## 4. Định dạng Kho Tải Gói Tĩnh 1 Chiều (`catalog.json`)

Để giữ đúng cam kết **chi phí 0 đồng & 0 thu thập dữ liệu**, Kho tải mẫu chỉ đọc 1 file JSON tĩnh đặt trên GitHub Releases hoặc Cloudflare R2:

```json
{
  "schemaVersion": 1,
  "packs": [
    {
      "id": "theme_autumn_cafe",
      "kind": "theme",
      "name": "Quán Cà Phê Mùa Thu",
      "description": "Tông nâu latte ấm kèm ảnh nền góc cửa sổ mưa nhẹ.",
      "previewUrl": "https://cdn.example.com/previews/autumn_cafe.webp",
      "downloadUrl": "https://cdn.example.com/packs/theme_autumn_cafe_v1.zip",
      "sizeBytes": 420000,
      "sha256": "..."
    }
  ]
}
```
*(Trường `kind` nhận các giá trị: `theme`, `pet`, `persona`, `voice_sherpa` — tất cả đều tải về giải nén vào thư mục cục bộ và đăng ký vào bảng SQLite tương ứng.)*
