# PKS Mini Games trên Google Play

Bản đầu gồm ba trò chơi ngoại tuyến. Mã gói đề xuất là `vn.edu.pks.minigames`. Nhánh Android sử dụng API đích 36 và đóng gói đúng ba game HTML5 vào APK/AAB. Ứng dụng không khai báo quyền Internet và không tích hợp quảng cáo, đăng nhập hoặc phân tích hành vi. Kỷ lục được lưu trên thiết bị.

| Mốc | Bằng chứng cần có |
|---|---|
| Build Android | GitHub Actions qua build, lint và kiểm tra nội dung APK. Bản AAB từ CI chưa ký. |
| Thử nội bộ | AAB ký bằng khóa tải lên hợp lệ. Cài từ link Play và xác minh ba trò chơi, điều hướng quay lại, ngoại tuyến và lưu kỷ lục. |
| Thử kín | Nhóm người thử thật tham gia qua trang đăng ký; dùng cổng Play Console để theo dõi số người và thời điểm bắt đầu. Ghi nhận lỗi, phiên bản sửa và phản hồi sử dụng. |
| Xin quyền sản xuất | Khi Play Console xác nhận đạt điều kiện, nộp câu trả lời dựa trên phản hồi thật và chờ Google duyệt. |
| Phát hành | Kiểm tra lại thông tin cửa hàng, quyền riêng tư, độ tuổi và trạng thái duyệt trước khi đưa bản ổn định lên kênh sản xuất. |

## Theo dõi thử kín

- Với tài khoản cá nhân thuộc diện yêu cầu, cần ít nhất 12 người tham gia liên tục 14 ngày. Chỉ ghi ngày 1 khi Play Console có đủ người đã tham gia. Theo dõi mốc do Console xác nhận.
- Ghi ngày kiểm tra, số người còn tham gia, bản phát hành đang thử, phản hồi, lỗi có thể tái hiện và bản sửa. Dùng số liệu tổng hợp trong nhật ký dự án. Giữ danh sách địa chỉ trong Play Console.
- Kịch bản test gồm cài qua CH Play, chơi từng game, chuyển màn, nhấn quay lại Android và thử ngoại tuyến. Với game drone, kiểm tra cả giao hàng, hết pin và lưu kỷ lục sau khi mở lại.
- Sau 14 ngày, chuẩn bị hồ sơ xin quyền sản xuất. Google quyết định quyền sản xuất và xét duyệt ứng dụng.

Nguồn: [Yêu cầu thử nghiệm Google Play](https://support.google.com/googleplay/android-developer/answer/14151465), [Yêu cầu API đích](https://developer.android.com/google/play/requirements/target-sdk).
