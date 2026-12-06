# OpenGame tại Phạm Kiệt

## Khởi chạy trên Windows

Tải hai tệp `START_OPENGAME.bat` và `OpenGame.ps1` trong thư mục này, đặt cùng một chỗ rồi mở `START_OPENGAME.bat`. Cần có Git for Windows kèm Git LFS và Node.js từ 22.18 trở lên. CI của dự án gốc ghim Node.js 26.11.1. Nếu chính sách Windows chặn tệp PowerShell, nhờ quản trị viên kiểm tra chính sách hiện hành.

Lần đầu, công cụ tải nhánh triển khai với lịch sử nông, bỏ qua tải hàng loạt tệp LFS, cài thư viện theo lockfile và build Studio. Mở địa chỉ `previewUrl` do chương trình in ra, thêm `/game` vào đường dẫn. Cổng có thể thay đổi. Chương trình đặt địa chỉ lắng nghe là `127.0.0.1`.

| Lệnh PowerShell | Công dụng |
|---|---|
| `.\OpenGame.ps1 -Action Check` | Kiểm tra Git, LFS, Node, npm và nhận diện Codex, FFmpeg, FFprobe |
| `.\OpenGame.ps1 -Action Install` | Tải và build Studio |
| `.\OpenGame.ps1 -Action Update` | Cập nhật nhánh bằng fast-forward, từ chối khi checkout có thay đổi |
| `.\OpenGame.ps1 -Action Backup` | Nén workspace vào thư mục backups, chạy khi Studio và agent đã đóng |

Mã nguồn, workspace và bản sao lưu đặt dưới `%LOCALAPPDATA%\PKS\OpenGame`. Workspace và ZIP có thể chứa dữ liệu riêng tư. Giữ bản sao lưu trên máy. Đóng Studio trước khi cập nhật.

## AI và chia sẻ

Ưu tiên Codex CLI cục bộ dùng đăng nhập ChatGPT. Cài Skill OpenGame chính thức cho phạm vi dự định dùng và cấu hình MCP stdio theo [tài liệu upstream](../opengame-setup.md). Dùng đường dẫn tuyệt đối tới `source\mcp.ts` và cùng thư mục `workspace` cho `MOTION_DATA_DIR`. Để xác minh, gọi `opendesign_discover` với `{"target":"workspace"}`, sau đó mở tài nguyên `opendesign://workflow/game/start` và kiểm tra đọc, ghi, xem trước một game tiếng Việt. Chrome/Chromium phục vụ playtest. FFmpeg/FFprobe phục vụ video. `prepare:account` chuẩn bị thành phần đăng nhập OpenDesign khi cần.

Dùng Studio và MCP trên máy cục bộ. Game HTML5 sau khi xuất có thể triển khai riêng lên GitHub Pages hoặc Cloudflare Pages. Xác minh ZIP hoặc thư mục xuất đầy đủ tài nguyên trước khi công khai.

## Nhật ký và tình trạng kiểm thử

- Tại thời điểm tạo nhánh, fork trùng upstream tại commit `629a925ad47fb3b35ca33a6b0de1b4fa9e032b4e`.
- Dự án gốc dùng Apache-2.0. Tài nguyên bên thứ ba cần đối chiếu giấy phép riêng trước khi phân phối.
- Bản này bổ sung launcher và công cụ cài đặt, kiểm tra, cập nhật, sao lưu. Các lệnh được đối chiếu với tài liệu và mã nguồn. Chưa chạy thử bộ cài, Studio, MCP, trò chơi hoặc quy trình xuất bản trên máy Windows.
- Chi phí phát sinh đến thời điểm bàn giao nhánh là 0 đồng. Tích hợp dịch vụ sinh ảnh, âm thanh hoặc hosting của OpenDesign cần đánh giá riêng trước khi kích hoạt.
