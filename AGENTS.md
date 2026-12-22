# Silent Dusk — quy tắc bắt buộc

- Đọc README, PROGRESS, ROADMAP và tài liệu liên quan trước khi sửa. Master Development Prompt V1.0 (22/12/2026) là định hướng chính thức; nếu có xung đột, ưu tiên chỉ đạo mới nhất của chủ dự án.
- Windows PC / Steam; Godot 4 stable, GDScript typed, Compatibility. Web chỉ là tùy chọn xuất thử; không phát triển Phaser song song. Nhánh `archive/web-v1` lưu nguyên web cũ. Không làm mất tiến độ.
- 2D side-scrolling cố định, HD pixel art, tỷ lệ người lớn, Việt Nam chân thực. Nguyễn Minh 28 tuổi, tài xế xe tải, tóc đen, kính gọng đen, áo xanh rêu, quần tối, balo. Không đổi góc nhìn, nhân vật, chất nghệ thuật tùy tiện.
- Xe tải là mái nhà di động duy nhất. Không xây căn cứ cố định, định cư, quản lý thuộc địa, multiplayer, co-op hay zombie arcade.
- Chất lượng > số lượng. Chỉ mở rộng hệ thống sau khi phase liền trước đạt tiêu chí nghiệm thu. Không tạo UI giả; asset prototype phải được nhận diện rõ và thay/duyệt trước phát hành.
- Kể chuyện về gia đình, mất mát, đạo đức. Không thanh thiện/ác; hậu quả phải có nhân quả và được lưu. Trẻ em không phải mục tiêu chiến đấu trực tiếp.
- Dùng scene tái sử dụng, signals, Resources/data; UI/hội thoại qua translation key VI/EN. Không nhồi logic; không over-engineer. Save Desktop qua user://; không IndexedDB.
- Không lấy asset/code/music của game thương mại; tham chiếu đặc điểm nghệ thuật, không sao chép. Đăng ký asset, nguồn và giấy phép; AI asset cần kiểm định và khai báo Steam theo yêu cầu hiện hành lúc phát hành.
- Mỗi phiên: audit → mục tiêu → implement → test → sửa → cập nhật docs / PROGRESS / CHANGELOG → commit có ý nghĩa. Ghi chính xác Implemented, Partially Implemented, Placeholder, Tested, Blocked, Not Started. Không tuyên bố build, Steamworks, hay 60 FPS nếu chưa kiểm chứng.
- Không commit .godot, build nhị phân, thông tin bí mật hoặc save cá nhân. Giữ UID/import settings và test. Không xóa archive.

- Mỗi NPC và zombie được đặt vào thế giới phải có art identity riêng (khuôn mặt, tóc, trang phục, dáng người, pose); tái dùng module code được, không dùng chung sprite rồi chỉ đổi màu. Kiểm tra chiều cao người với cửa/nội thất, chân và collider; gửi concept duyệt trước khi thay nhận diện chính.

- Quy chuẩn toàn game: 1 world pixel = 1 pixel atlas cho mọi nhân vật; Minh 160px trong nhà và ngoài trời. Không dùng hệ số khác theo khu vực, kể cả camera zoom dùng để giả sửa tỷ lệ. Điều chỉnh kiến trúc và khung nhìn nếu lệch. Pivot chân, collider, vận tốc, combat/AI và tương tác dùng một đơn vị. Bắt buộc kiểm thử ra/vào và load save. Phân biệt ảnh CPU layout proof với screenshot gameplay thực.

- Từ V0.2.1: tham chiếu art noir/chiều sâu 2.5D của Silver Pines ở mức bảng màu, nhịp animation và tương phản ánh sáng, không sao chép asset/nội dung; giữ HD pixel góc ngang cố định và bản sắc Việt Nam. Bối cảnh prologue 24/08/2032 chỉ vài ngày sau hỗn loạn tại địa phương, tránh hạ tầng hậu tận thế lâu năm và biển chỉ đường sơ tán quá tiện lợi; manh mối có nguồn gốc đời thường, không spoil.
