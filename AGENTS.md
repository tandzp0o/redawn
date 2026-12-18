# ReDawn — Hướng dẫn Bắt buộc cho Coding Agent (`AGENTS.md`)

1. **LUÔN ĐỌC [`AGENT_MEMORY.md`](AGENT_MEMORY.md) ĐẦU TIÊN** trước khi đọc code, lập kế hoạch hoặc chỉnh sửa bất kỳ file nào.
2. **Tuân thủ Giao thức Xóa Ngữ cảnh Cũ (Context Hard-Reset):** Không giữ giả định từ cuộc hội thoại cũ hay máy cũ. Sau khi `git pull origin main`, lấy **code hiện tại trên đĩa + `git log`** và **`AGENT_MEMORY.md`** làm chân lý duy nhất (Single Source of Truth).
3. **Quy tắc 1 nhánh duy nhất (`main`):** Mọi phát triển chỉ làm và push trên nhánh `main` (không tạo nhánh phụ trừ khi chủ dự án yêu cầu).
4. **Quy tắc Commit theo từng Feature:** Chia commit rõ ràng theo Conventional Commits (`feat(scope): ...`, `fix(scope): ...`, `docs(...): ...`, `chore(...): ...`) kèm mô tả chi tiết phần đã làm.
5. **Quy tắc Xác minh Trước khi Cập nhật Memory & Push:**
   - Phải chạy `flutter analyze` (0 issues) và `flutter test` (pass 100%) sau lần sửa cuối.
   - **Ghi đè (Overwrite) lại toàn bộ [`AGENT_MEMORY.md`](AGENT_MEMORY.md)** bằng trạng thái sự thật mới nhất (tăng `memory_revision`, gom việc xong vào `Completed Milestones`, giữ file gọn `< 220` dòng), rồi mới commit & push lên `origin main`.
