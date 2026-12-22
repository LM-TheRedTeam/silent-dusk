# World design
## World topology (concept)
Thiết kế region thủ công có thể trở lại, tuyến kết nối bằng xe tải + đường đi bộ; không tuyến vượt màn cố định. Quan tâm hẻm, nội thất, tầng/lầu/sân thượng/tầng hầm qua scene cửa và cầu thang. 6–8 vùng là mục tiêu tham khảo, không cam kết production. Các cụm dự kiến: đô thị/khu trọ và chợ; khu sơ tán; quốc lộ/nhà nghỉ; quê, ruộng, kênh và cầu; công nghiệp; vành đai/rừng cao su; vùng kết truyện. Vị trí cụ thể chốt khi map blockout.
Kiến trúc: nhà ống/cấp bốn/khu trọ/chung cư, hẻm, chợ/tiệm/cà phê/cơm/nhậu/bánh mì, nhà nghỉ, xăng, trường/bệnh viện/đồn công an, xưởng, kênh/rạch. Props: biển dấu Việt, xe máy/tải, cột/dây điện, quạt, ghế nhựa, bàn thờ, lịch/mâm cơm, loa, cửa sắt/cửa cuốn.
## Implemented prototype
- Nhà trọ An Bình (1280×540), một phòng cutaway, giường, cửa, quạt, lịch 2032, bảng thông báo, điện thoại (ký ức tin nhắn). Cửa x145 → phố.
- Phố ven quốc lộ (3520×540), nhà mặt phố, tiệm tạp hóa/cà phê/sửa xe, xe máy, băng ghế, cột, dây điện, trời và cảnh xa. Cửa x489 → phòng trọ; bảng thông báo x1180. Các facade khác mới là art, không phải nội thất hoàn chỉnh. Có biển NHÀ NGHỈ LÊ MINH, chưa thành khu vực chơi.
## Easter egg / future
**NHÀ NGHỈ LÊ MINH**: ven quốc lộ, neon cũ, lễ tân, bãi xe, hành lang/phòng/cầu thang/sân thượng/sổ khách/kho; nơi trú tạm của tài xế/gia đình/tị nạn. Quest “Vị Khách Cuối Cùng”.
**KHU CÔNG NGHIỆP THE RED TEAM** / **THE RED TEAM INDUSTRIAL PARK**: cổng/logo, nhà máy/kho/xưởng cơ khí/văn phòng/nhà ăn/bãi container/xe tải, điện, bảo vệ/xử lý nước/hầm kỹ thuật; phụ tùng, dầu, công cụ và tranh giành tài nguyên. Quest “Ca Làm Cuối”. Không làm căn cứ/cơ sở sản xuất.
## World state contract (planned)
Stable IDs cho area/entity, loot collected, doors, NPC known/left/dead/hostile, zombie dead, event time, vehicle, quest and consequence memory. Scene loading không reset world; procedural chỉ phụ trợ loot/sự kiện, không làm bản đồ vô hồn. Phase 1 chỉ chuyển scene và giữ player/light/time khi quay lại trong phiên, chưa lưu gameplay persistent.

## Prologue 0.1.3
Room: actual contextual props and five inspectable records (phone memory, medicine/water, lodging payment receipt, repair ticket, delivery slip). Street: four records (two old newspapers, emergency closure notice, pharmacy stock/closure notice). Only one accessible interior and two linked scenes remain; facade doors are not represented as accessible. Nine optional records are retained within the current play session in the Field Notes UI. No physical item inventory or persistent save yet.

## An Bình block, 0.1.4
Room 02 exits to a 1600×540 corridor with return doors to room 02, room 04, and reception. Room 04 (960×540) contains medicine/batteries; reception (1280×540) contains the lodging receipt, cold meal under food dome, crackers and main street exit. Street returns to reception. One infected stands near the far corridor; crouching and moving quietly allows passing, noisy standing alerts it. No fixed shelter/base or re-spawned loot. All four pickups and the infected's last position/awareness are retained in session. Five linked areas overall, four accessible interiors. No additional street interior implemented.

0.1.5 — An Bình corridor: low laundry cart near the closed storage shutter (x840), permits crouched concealment and attenuates sound; it is not a traversable new room or hard movement blocker. No additional location or main story beat added. Room 02 and corridor high-detail textures keep existing routes and evidence anchors.

## 0.1.8 An Bình
Hai tương tác tùy chọn ngoài phố: Lan và chú Bảy, mỗi người có sprite và thoại riêng, không mở chương mới và không tiết lộ H-32. Chưa có hậu quả/di chuyển NPC. Đoạn đầu phố được thay texture HD, giữ nguyên các điểm tương tác.

## 0.1.9
Phố An Bình dùng actor_scale 0.75. Chân mặt đường, vị trí cửa, dấu vết, NPC, patrol và các tọa độ x không thay đổi. Mặt tiền và giấy tờ được hiệu chỉnh theo chiều cao, không mở thêm địa điểm. Đoạn phố cũ vẫn cần repaint HD.

## 0.1.10
Quy chuẩn 1:1 thay thế quy tắc 0.1.9. Phố rộng ~4693px; các landmark x cũ nhân 4/3, mặt đất y427 không thay đổi. Cửa, NPC, giấy tờ, ánh sáng và patrol theo kiến trúc. Save cũ migrate tọa độ phố. Không đổi lộ trình hoặc thêm khu vực.

## 0.2.0
Repaint only the existing An Bình street at coordinates of layout 2; no new playable area. Hotel, rice shop, pharmacy, electrical shop, material warehouse and evacuation center have unique signs and everyday props; remain exteriors. Existing Lan/Bảy, Runner, evidence and lodging door stay at their positions. Old facade textures preserved.

## 0.2.1 — An Bình street correction
The last frontage is ordinary Tạp hóa Minh Tâm with a portable barrier and hurriedly abandoned bags. No permanent evacuation sign or navigational arrow. Existing street scene width, doors, NPC, notes, and coordinates remain; the barricade is painted environmental storytelling, not a new solid collider or enterable room. Actual evacuation site is later story content, discovered via evidence.
