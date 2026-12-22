from pathlib import Path
from PIL import Image
import json

root = Path(__file__).resolve().parents[1]
layout = {
"characters/minh_atlas.png": (1024,640),
"characters/minh_polished.png": (1024,896),
"characters/minh_combat.png": (1024,1280),
"characters/walker_combat.png": (1024,640),
"environment/lodging_room04_hd.webp": (960,540),
"environment/lodging_reception_hd.webp": (1280,540),
"characters/walker_polished.png": (1024,384),
"environment/lodging_corridor_hd.webp": (1600,540),
"environment/rental_room_hd.webp": (1280,540),
"environment/lodging_cart.png": (100,94),
"lighting/contact_shadow.png": (80,24),
"characters/minh_preview.png": (128,128),
"environment/sky.png": (1600,540),
"environment/far.png": (1800,540),
"environment/near.png": (3520,540),
"environment/street.png": (3520,540),
"environment/foreground.png": (3520,540),
"environment/rental_room.png": (1280,540),
"environment/evidence_room.png": (1280,540),
"environment/lodging_corridor.png": (1600,540),
"environment/lodging_room04.png": (960,540),
"environment/lodging_reception.png": (1280,540),
"environment/lodging_pickups.png": (128,32),
"characters/walker_atlas.png": (1024,128),
"characters/minh_wake.png": (768,128),
"environment/evidence_street.png": (3520,540),
"lighting/flashlight.png": (512,256),
"lighting/glow.png": (192,192),
"ui/menu_backdrop.png": (960,540),
"ui/menu_sunset.webp": (960,540)}
for name, dimensions in layout.items():
    with Image.open(root/"assets"/name) as im:
        assert im.size == dimensions, (name, im.size, dimensions)
        im.verify()
from sign_art import SPECS
for key, x, y, w, h in SPECS:
    with Image.open(root/"assets/environment/signs"/(key+".png")) as im:
        assert im.size == (w,h)
        im.verify()
catalog=json.loads((root/"localization/strings.json").read_text())
assert all(set(row)=={"vi","en"} and all(row.values()) for row in catalog.values())
print(f"PASS: {len(layout)} base raster dimensions + 10 separate sign textures and {len(catalog)} paired localization keys")
