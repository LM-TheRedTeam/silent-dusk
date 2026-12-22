# SILENT DUSK
**Hoàng Hôn Tĩnh Lặng** — *Survival has a price. Humanity has another.*

Original Vietnamese post-apocalyptic side-scrolling survival horror. Commercial indie project targeting Windows and Steam, presently **0.2.1 Motion & Noir Prototype**, not a finished game. Lead project: LM — The Red Team.

![0.2.1 CPU layout proof — Đường bị chặn cạnh tạp hóa Minh Tâm](docs/previews/visual_021_blocked_street.jpg)

**0.2.1:** [Đường bị chặn](docs/previews/visual_021_blocked_street.jpg) · [Kho vật tư](docs/previews/visual_021_runner.jpg) · [Bảng sprite chuyển động mới](docs/previews/visual_021_motion.jpg). Ảnh bố cục CPU, không phải screenshot gameplay; có mô phỏng CPU của grade, chưa có ánh sáng động, HUD hay thời tiết.

**0.2.0 — ảnh kiểm tra bố cục từ asset runtime:** [Nhà trọ](docs/previews/visual_020_street.jpg) · [Nhà nghỉ Lê Minh](docs/previews/visual_020_motel.jpg) · [Hiệu thuốc](docs/previews/visual_020_pharmacy.jpg) · [Kho vật tư](docs/previews/visual_020_runner.jpg) · [Ảnh cũ — biển sơ tán đã bỏ ở 0.2.1](docs/previews/visual_020_evacuation.jpg). Không phải screenshot gameplay; chưa có ánh sáng động, HUD và thời tiết.

**0.1.10:** [Tỷ lệ phố An Bình](docs/previews/native_0110_street.jpg) · [Tỷ lệ Runner tại kho vật tư](docs/previews/native_0110_runner.jpg). Đây là ảnh kiểm tra bố cục CPU từ scene/asset thật, không phải screenshot gameplay.

**0.1.9 — ảnh kiểm tra tỷ lệ từ asset thực tế, không phải screenshot gameplay:** [Đoạn nhà trọ trước](docs/previews/scale_019_street_before.jpg) / [sau](docs/previews/scale_019_street_after.jpg) · [Kho vật tư trước](docs/previews/scale_019_runner_before.jpg) / [sau](docs/previews/scale_019_runner_after.jpg).

Ảnh gameplay Godot thực tế của **0.1.8 (lưu tham chiếu, tỷ lệ ngoài phố cũ)**: [Character scale](docs/previews/character_scale.jpg) · [Combat](docs/previews/combat_contact.jpg) · [Survivor dialogue](docs/previews/survivor_dialogue.jpg) · [Runner](docs/previews/runner_hd.jpg).

## Chạy trên PC
1. Cài **Godot 4.8 stable** bản Standard (GDScript), từ https://godotengine.org/download/.
2. Clone hoặc tải ZIP của repository, giải nén. Trong Godot Project Manager chọn Import → `project.godot` ngay tại thư mục gốc; mở project rồi F5.
3. Chọn Trò chơi mới. Minh tỉnh dậy trong phòng 02 (E bỏ qua hoạt ảnh), đi qua hành lang, phòng 04 và quầy lễ tân để ra phố. C đi khom và ẩn sau xe đẩy thấp khi gặp người nhiễm. Chạy gây tiếng động; nếu bị phát hiện, lùi khỏi cú vồ hoặc đẩy lùi người nhiễm để thoát qua cửa. Đấm gây sát thương nhưng tốn thể lực; tránh giao tranh vẫn ưu tiên. I mở balo; Q dùng băng gạc nếu bị thương. Đọc điện thoại, phiếu sửa xe, biên nhận, thuốc, giấy giao hàng và báo/thông báo ngoài phố. J / Back mở Sổ ghi chép. Phòng 04 có ống sắt; trang bị trong balo và dùng K để đánh. Đồ ăn/nước, vết thương, thể lực và trọng lượng có hậu quả. T dùng thử chu kỳ sáng/tối.
4. Nhấn Esc → Lưu trò chơi khi an toàn; Tiếp tục / Tải trò chơi dùng cùng một ô lưu trên máy. Hướng dẫn xuất hiện lần đầu và có thể xem lại ở Main Menu hoặc menu tạm dừng.

| Keyboard | Controller | Tác dụng |
|---|---|---|
| A/D hoặc ←/→ | Left stick / D-pad | Di chuyển |
| Shift | RB | Chạy |
| C / Ctrl | B | Đi khom |
| E | A | Tương tác |
| F | X | Đèn pin |
| T | Y | Preview ngày/đêm |
| J | Back | Sổ ghi chép |
| I | LB | Balo |
| Q | R3 | Dùng băng gạc |
| K / Chuột trái | RT | Đấm hoặc dùng ống sắt |
| G | LT | Đẩy lùi |
| Space | L3 | Lùi né |
| Esc | Start | Tạm dừng |

Mouse điều khiển menu. Mappings controller có trong code, chưa kiểm trên tay cầm thật.

## Build / QA
```bash
godot --headless --path . --editor --import --quit
godot --headless --path . res://tests/phase1_smoke.tscn
godot --path . res://tests/render_preview.tscn
```
Render test cần graphical display; lưu PNG trong `user://` hoặc thư mục môi trường `SD_PREVIEW_DIR`. Python + Pillow chỉ cần khi tái tạo/kiểm asset: `python tools/build_art.py`, `python tools/polish_actors.py` và `python tools/verify_assets.py`.
Để xuất Windows: trong Godot cài Export Templates **đúng 4.8 stable**, Project → Export → Windows Prototype → Export Project. Hoặc:
```bash
mkdir -p builds
godot --headless --path . --export-release "Windows Prototype" builds/SilentDusk.exe
```
Phải có cả .exe và .pck nếu preset không embed. Môi trường hiện tại thiếu Windows templates, nên chưa giao build .exe. PCK export thử thành công; không phải chương trình chạy độc lập.

## Cấu trúc
- scenes/: menu, phiên chơi, năm khu vực, actor Minh.
- scripts/: app/config, player, world, HUD/menu.
- assets/: nguyên bản 2D, pixel art sprite sheet, light masks.
- localization/: VI/EN translation key.
- tests/, tools/, docs/: QA, art generator, tài liệu audit / preview.
- Tài liệu gốc: [AGENTS](AGENTS.md), [Game Design](GAME_DESIGN.md), [Art Direction](ART_DIRECTION.md), [Story Bible](STORY_BIBLE.md), [World Design](WORLD_DESIGN.md), [Technical Design](TECHNICAL_DESIGN.md), [Asset Registry](ASSET_REGISTRY.md), [Roadmap](ROADMAP.md), [Progress](PROGRESS.md), [Changelog](CHANGELOG.md).

[Web prototype cũ được lưu nguyên tại archive/web-v1](https://github.com/LM-TheRedTeam/silent-dusk/tree/archive/web-v1). Không duy trì Phaser/song song. Website Pages không còn là mục tiêu chính.

## Current screenshots
[Lodging corridor](docs/previews/lodging_corridor.jpg) · [Reception](docs/previews/lodging_reception.jpg) · [Room 04](docs/previews/lodging_room04.jpg) · [Wake sequence](docs/previews/lodging_wake.jpg)
[Punch contact](docs/previews/combat_contact.jpg) · [Infected fall](docs/previews/combat_fall.jpg)

[Repair evidence](docs/previews/prologue_repair.jpg) · [Field notes](docs/previews/prologue_journal.jpg)

Voice preview: [Minh — deep nonverbal cue](audio/voice/cues/minh/cue_1.ogg). Original synthetic placeholder, not a real actor or English dialogue.
![Menu render](docs/previews/menu.jpg)
![Motel district](docs/previews/street_motel.jpg)
![Pharmacy district](docs/previews/street_pharmacy.jpg)
![Room render](docs/previews/room.jpg)

Đồ họa chưa được chủ dự án duyệt, chưa đạt chuẩn thương mại cuối cùng. Có người nhiễm, né tránh và balo cơ bản; đã có cận chiến tay không cơ bản; chưa có vũ khí, xe tải, NPC hoặc lưu tiến độ gameplay; xem PROGRESS.md.

## 0.1.8
Minh, Walker, Runner, Lan và chú Bảy có atlas riêng. Hai người sống sót trên phố có tương tác hội thoại VI/EN và tiếng phản hồi riêng. Mới thay đoạn phố đầu; sprite/animation và art thương mại vẫn cần duyệt. QA: 121/121 smoke checks; actual Godot render (software GPU), chưa kiểm thử Windows EXE/hardware controller.

## 0.1.9 — Street Scale
- Ngoài phố dùng 0.75 world units/actor pixel; Minh 120px, trong nhà 160px. Không đổi atlas hay tỷ lệ cơ thể; cùng hệ số áp dụng cho NPC, zombie, chân, collider, đèn pin, vũ khí, thể lực, vận tốc và AI.
- Hiệu chỉnh riêng hai đoạn mặt tiền, giữ nguyên chiều rộng, chân kiến trúc, đường, các tọa độ điểm tương tác và save. Xem ảnh CPU layout proof ở trên; chưa có screenshot gameplay mới vì môi trường không mở được X11/Wayland.
- Chạy lại toàn bộ QA, hướng dẫn render khi có màn hình: `godot --path . res://tests/render_preview.tscn`. Tái tạo asset hiệu chỉnh: `godot --headless --path . --script tools/calibrate_street.gd`.

QA 0.1.9: **138/138** headless checks, PCK export successful; no new graphical screenshot or Windows EXE.

## 0.1.10 — Unified world scale
- Minh có chiều cao native 160px ở mọi nơi; NPC và infected giữ chiều cao atlas riêng. Camera zoom 1:1 trong mọi khu vực, ngoài phố đổi vị trí dọc để thấy mặt tiền lớn hơn, không thu nhỏ nhân vật.
- Dải kiến trúc phố 0.1.9 được phóng đồng đều 4/3 quanh chân y427; bản đồ rộng ~4693px, các cửa, vật phẩm, NPC, patrol và ánh sáng cùng chuyển vị trí. Tự migrate tọa độ save cũ đúng một lần, bao gồm ký ức Runner. Không đổi nội dung cốt truyện.
- Công cụ ảnh kiểm tra: `godot --headless --path . --script tools/proof_world_scale.gd` (SD_PREVIEW_DIR tùy chọn). Hình ảnh chưa có ánh sáng động, thời tiết hay HUD; cần Godot graphical render để duyệt.

QA 0.1.10: **143/143** headless checks passed; PCK export successful. Live render blocked by unavailable X11/Wayland.

## 0.2.0 — Visual Overhaul
- Hoàn thiện dải mặt tiền phố hiện tại từ tạp hóa đến khu sơ tán bằng art HD đồng bộ, giữ phần đầu đã duyệt; sáu công trình sau được vẽ mới. Kiến trúc, xe máy/xe đạp, xe bánh mì, ghế nhựa, thùng hàng, cây và các bảng hiệu riêng. Mặt tiền chỉ là cảnh quan, không tạo nội thất hoặc va chạm mới.
- Texture kiến trúc 4693×720 native, bầu trời và dãy nhà mái ngói/cây xa độc lập với parallax. Mặt đường phản chiếu được vẽ trong texture, thêm gợn mưa world-space khi bật mưa (độc lập với camera).
- Không đổi chiều cao 160px, camera 1:1, tọa độ cửa/NPC/giấy tờ, collision hay save. Full release art/animation và graphical QA chưa hoàn tất.
- Tool ghép texture: `godot --headless --path . --script tools/pack_street_v20.gd -- MID.png END.png SKY.png NEAR.png` (bốn asset AI-assisted gốc được tạo cho dự án, xem ASSET_REGISTRY).

QA 0.2.0: **150/150** headless checks passed; PCK export successful (14.4 MiB). Live graphical render unavailable; Windows EXE not built.

## 0.2.1 — Motion & Noir
- Bỏ biển cố định “KHU SƠ TÁN →”; tạp hóa Minh Tâm đóng cửa, rào chắn và hành lý bỏ lại. Thông báo 23/08 chỉ ghi đường tạm đóng; lời Bảy không biết điểm tập trung. Không thay đổi tin nhắn cuối của vợ và không tiết lộ Chương I. Người chơi phải tìm manh mối.
- Texture pose riêng mới cho đi, chạy, với tay mở cửa/kiểm tra và cúi nhặt vật phẩm. Bước theo quãng đường thực, phanh trước đổi hướng, âm bước chân tại pha đặt chân. Giữ Minh 160 px, camera 1:1 và atlas riêng NPC/zombie.
- Giao dịch pickup/đọc/mở cửa xảy ra tại mốc tiếp xúc 0.28s, không nhân đôi khi bấm liên tục; động tác bị hủy khi trúng đòn trước khi tiếp xúc. Mở cửa vẫn là fade giữa scene, chưa có cánh cửa độc lập/dynamic hinge.
- Art direction lấy cảm hứng noir 2.5D: xanh xám lạnh, điểm sáng vàng ấm; shader grade sau world/weather và trước HUD, giữ pixel sắc nét. Đây là bước đầu thống nhất palette, không phải repaint mọi nội thất hoặc chuyển sang engine 3D.
- Sky riêng được thay bằng mây xanh đá phiến, xanh xám lạnh và ánh hoàng hôn vàng nhạt thấp; giữ parallax độc lập.

QA cuối 0.2.1: **159/159** headless checks passed (bao gồm sky mới); PCK export thành công (19.8 MiB). Windows EXE và shader/animation trực tiếp chưa được kiểm tra do không có display.
