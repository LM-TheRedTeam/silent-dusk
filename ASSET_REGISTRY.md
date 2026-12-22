# Asset registry — Phase 1
Tất cả raster là hình ảnh nguyên bản do code art dự án tạo ra, không lấy từ trò chơi tham chiếu. Nguồn tái tạo: `tools/build_art.py` (deterministic seed 2032); PNG được commit. **Prototype / cần chủ dự án duyệt trước production**, không xác nhận là tài nguyên đã qua kiểm tra giấy phép thương mại hoàn chỉnh.
| File | Kích thước px | Loại / status |
|---|---:|---|
| assets/characters/minh_atlas.png | 1024×640 | frame sheet; prototype |
| assets/characters/minh_preview.png | 128×128 | idle preview |
| assets/environment/sky.png | 1600×540 | sky art |
| assets/environment/far.png | 1800×540 | parallax xa |
| assets/environment/near.png | 3520×540 | parallax gần |
| assets/environment/street.png | 3520×540 | phố/facade + nền |
| assets/environment/foreground.png | 3520×540 | cột và dây trước nhân vật |
| assets/environment/rental_room.png | 1280×540 | phòng trọ |
| assets/lighting/flashlight.png | 512×256 | light mask |
| assets/lighting/glow.png | 192×192 | local light mask |
| assets/ui/menu_backdrop.png | 960×540 | composition từ art đã đăng ký |
| scripts/world/ambient_audio.gd | PCM mono 16 kHz, 3 s | rain bed do algorithm tạo; prototype |
| docs/previews/*.jpg | 640×360 | ảnh thực tế từ render Godot, không phải art asset |
Font in-world sign: DejaVu Sans Condensed Bold (font trên hệ thống, dùng để rasterize chữ; không phân phối tệp font riêng). DejaVu là font thuộc nhóm giấy phép Bitstream Vera/DejaVu, phải lưu license nếu về sau phân phối font; kiểm tra gói font/mục giấy phép trước release. UI dùng font mặc định engine; Vietnamese render được trong QA. Xem license third-party của engine ở release. Không tích hợp bản ghi âm hoặc texture third-party khác. Nếu AI/phần mềm tạo hình tham gia pipeline, lưu nguồn và xét yêu cầu disclosure hiện hành của Steam trước phát hành.

## 0.1.1 addition
Ten separate original native-resolution textures in assets/environment/signs/: grocery (264×47), lodging (238×48), cafe (197×43), repair (247×47), motel (300×54), rice (274×47), pharmacy (231×49), electric (268×45), warehouse (391×46), evacuation (394×46). Source: tools/sign_art.py; generated raster materials/icons, no external photographs, no copied brand. Status: prototype, review pending. Raster typography uses installed Caveat, Playfair Display, Oswald and bundled fonts; original art outputs only from the former three.
Bundled UI fonts: Barlow Condensed Bold and Space Grotesk Regular from installed font packages; SIL Open Font License 1.1 supplied alongside original TTFs under assets/fonts. Both cover Vietnamese text tested in preview.
