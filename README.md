# SILENT DUSK — Hoàng hôn tĩnh lặng

Game web kinh dị sinh tồn pixel nguyên bản của LM. Bối cảnh hư cấu: thị trấn An Bình, miền Nam Việt Nam, năm 1998.

## Chơi
GitHub Pages: https://lm-theredteam.github.io/silent-dusk/

- PC: WASD / mũi tên di chuyển; Shift chạy; E tương tác; F đèn pin; R radio; Tab túi đồ; M bản đồ; Esc tạm dừng.
- Mobile: joystick ảo, giữ Chạy, nút tương tác, đèn pin, radio, túi đồ và bản đồ. Hỗ trợ cả dọc và ngang.
- Khám phá 8 địa điểm: nhà bác Tư, tạp hóa, trạm y tế, trường học, đài truyền thanh, bến xe, đình, cà phê.
- Thu thập vật tư, manh mối, sửa bộ phát và dò tần số để gọi cứu hộ. Có lựa chọn cứu cô Hạnh và hai kết thúc chiến thắng.
- Sinh vật đi tuần, truy đuổi dựa trên ánh sáng/tiếng động; định tuyến tránh tường. Đói, khát, máu, thể lực, pin, tinh thần, thời gian ngày/đêm.
- Toàn bộ đồ họa pixel vẽ bằng Canvas; âm thanh tổng hợp Web Audio. Không dùng tài nguyên hoặc game engine bên ngoài.
- Lưu tiến trình tự động qua localStorage. Mỗi trình duyệt/thiết bị có bản lưu riêng. Khi hết máu hoặc hoàn thành, bản lưu lượt chơi sẽ kết thúc.

## Phạm vi V1.0
Chương chơi đầu tiên với bản đồ thị trấn, tám nội thất, hai kết thúc chiến thắng và một kết thúc thất bại. Các hệ thống cốt truyện dài, thêm vùng, NPC phức tạp, AI giả giọng nói nâng cao và chế tạo sẽ là nội dung cho bản sau. Không sử dụng địa danh hay vụ việc có thật.

## Phát triển
Mở qua máy chủ HTTP tĩnh: `python -m http.server 8000`. Kiểm thử logic: `node test.cjs`.
