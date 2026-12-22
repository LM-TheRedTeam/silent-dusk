from pathlib import Path
from PIL import Image
import json

root = Path(__file__).resolve().parents[1]
layout = {
"characters/minh_atlas.png": (1024,640),
"characters/minh_preview.png": (128,128),
"environment/sky.png": (1600,540),
"environment/far.png": (1800,540),
"environment/near.png": (3520,540),
"environment/street.png": (3520,540),
"environment/foreground.png": (3520,540),
"environment/rental_room.png": (1280,540),
"lighting/flashlight.png": (512,256),
"lighting/glow.png": (192,192),
"ui/menu_backdrop.png": (960,540)}
for name, dimensions in layout.items():
    with Image.open(root/"assets"/name) as im:
        assert im.size == dimensions, (name, im.size, dimensions)
        im.verify()
catalog=json.loads((root/"localization/strings.json").read_text())
assert all(set(row)=={"vi","en"} and all(row.values()) for row in catalog.values())
print(f"PASS: {len(layout)} raster dimensions and {len(catalog)} paired localization keys")
