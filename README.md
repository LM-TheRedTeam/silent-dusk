# SILENT DUSK
**Hoàng Hôn Tĩnh Lặng** — *Survival has a price. Humanity has another.*

Original Vietnamese post-apocalyptic side-scrolling survival horror. Commercial indie project targeting Windows and Steam, presently **0.1.3 Visual Prototype**, not a finished game. Lead project: LM — The Red Team.

![Actual Godot street preview](docs/previews/street.jpg)

## Chạy trên PC
1. Cài **Godot 4.8 stable** bản Standard (GDScript), từ https://godotengine.org/download/.
2. Clone hoặc tải ZIP của repository, giải nén. Trong Godot Project Manager chọn Import → `project.godot` ngay tại thư mục gốc; mở project rồi F5.
3. Chọn Trò chơi mới. Minh bắt đầu trong nhà trọ; đi tới cửa LỐI RA và nhấn E để ra phố, trở lại cửa nhà trọ để vào. Đọc điện thoại, phiếu sửa xe, biên nhận, thuốc, giấy giao hàng và báo/thông báo ngoài phố. J / Back mở Sổ ghi chép (chỉ lưu trong phiên). T dùng thử chu kỳ sáng/tối.
4. Menu **Tiếp tục / Tải trò chơi** chưa hoạt động vì chưa có gameplay save system.

| Keyboard | Controller | Tác dụng |
|---|---|---|
| A/D hoặc ←/→ | Left stick / D-pad | Di chuyển |
| Shift | RB | Chạy |
| C / Ctrl | B | Đi khom |
| E | A | Tương tác |
| F | X | Đèn pin |
| T | Y | Preview ngày/đêm |
| J | Back | Sổ ghi chép |
| Esc | Start | Tạm dừng |

Mouse điều khiển menu. Mappings controller có trong code, chưa kiểm trên tay cầm thật.

## Build / QA
```bash
godot --headless --path . --editor --import --quit
godot --headless --path . res://tests/phase1_smoke.tscn
godot --path . res://tests/render_preview.tscn
```
Render test cần graphical display; lưu PNG trong `user://` hoặc thư mục môi trường `SD_PREVIEW_DIR`. Python + Pillow chỉ cần khi tái tạo/kiểm asset: `python tools/build_art.py` và `python tools/verify_assets.py`.
Để xuất Windows: trong Godot cài Export Templates **đúng 4.8 stable**, Project → Export → Windows Prototype → Export Project. Hoặc:
```bash
mkdir -p builds
godot --headless --path . --export-release "Windows Prototype" builds/SilentDusk.exe
```
Phải có cả .exe và .pck nếu preset không embed. Môi trường hiện tại thiếu Windows templates, nên chưa giao build .exe. PCK export thử thành công; không phải chương trình chạy độc lập.

## Cấu trúc
- scenes/: menu, phiên chơi, hai khu vực, actor Minh.
- scripts/: app/config, player, world, HUD/menu.
- assets/: nguyên bản 2D, pixel art sprite sheet, light masks.
- localization/: VI/EN translation key.
- tests/, tools/, docs/: QA, art generator, tài liệu audit / preview.
- Tài liệu gốc: [AGENTS](AGENTS.md), [Game Design](GAME_DESIGN.md), [Art Direction](ART_DIRECTION.md), [Story Bible](STORY_BIBLE.md), [World Design](WORLD_DESIGN.md), [Technical Design](TECHNICAL_DESIGN.md), [Asset Registry](ASSET_REGISTRY.md), [Roadmap](ROADMAP.md), [Progress](PROGRESS.md), [Changelog](CHANGELOG.md).

[Web prototype cũ được lưu nguyên tại archive/web-v1](https://github.com/LM-TheRedTeam/silent-dusk/tree/archive/web-v1). Không duy trì Phaser/song song. Website Pages không còn là mục tiêu chính.

## Current screenshots
[Repair evidence](docs/previews/prologue_repair.jpg) · [Field notes](docs/previews/prologue_journal.jpg)

Voice preview: [Minh — deep nonverbal cue](audio/voice/cues/minh/cue_1.ogg). Original synthetic placeholder, not a real actor or English dialogue.
![Menu render](docs/previews/menu.jpg)
![Motel district](docs/previews/street_motel.jpg)
![Pharmacy district](docs/previews/street_pharmacy.jpg)
![Room render](docs/previews/room.jpg)

Đồ họa chưa được chủ dự án duyệt, chưa đạt chuẩn thương mại cuối cùng. Không combat, zombie, inventory, xe tải hay lưu tiến độ gameplay ở build hình ảnh này; xem PROGRESS.md.
