"""Pack original generated pose sheet and revised shop plate (no sprite redraw).
Usage: python tools/pack_motion_v21.py POSES.png STREET_END.png [SKY.png]
"""
from pathlib import Path
from PIL import Image
import statistics, sys
ROOT = Path(__file__).resolve().parents[1]
C, BASE = 224, 216
sheet = Image.open(sys.argv[1]).convert("RGBA")
poses = []
for r in range(4):
    for c in range(4):
        pose = sheet.crop((round(c*sheet.width/4), round(r*sheet.height/4),
                           round((c+1)*sheet.width/4), round((r+1)*sheet.height/4)))
        pose.putalpha(pose.getchannel("A").point(lambda a: 0 if a < 64 else a))
        bbox = pose.getchannel("A").point(lambda a: 255 if a >= 128 else 0).getbbox()
        assert bbox
        poses.append((pose.crop(bbox), bbox[3]))
scale = 160 / poses[2][0].height
atlas = Image.new("RGBA", (4*C,4*C))
for i,(pose,foot) in enumerate(poses):
    pose = pose.resize((round(pose.width*scale),round(pose.height*scale)),Image.Resampling.NEAREST)
    # Preserve a single world unit/atlas pixel. Pelvis anchoring prevents arm reach
    # from shifting the character root. Airborne running poses retain lift.
    alpha = pose.getchannel("A")
    xs = [x for y in range(round(pose.height*.53),round(pose.height*.67))
          for x in range(pose.width) if alpha.getpixel((x,y))>=128]
    pivot = round(statistics.median(xs))
    lift = round(max(0, max(p[1] for p in poses[8:12])-foot)*scale) if 8<=i<12 else 0
    x = i%4*C+C//2-pivot
    y = i//4*C+BASE-pose.height-lift
    assert x>=i%4*C and x+pose.width<=(i%4+1)*C and y>=i//4*C
    atlas.alpha_composite(pose,(x,y))
    print(i,pose.size,"lift",lift)
atlas.save(ROOT/"assets/characters/minh_motion_v21.webp",lossless=True,method=6)
# Use the AI-edited right facade, leaving the rest of V0.2.0 intact.
old = Image.open(ROOT/"assets/environment/street_visual_v20.webp").convert("RGBA")
end = Image.open(sys.argv[2]).convert("RGBA")
assert end.size == (1870,841)
# same world coordinate mapping as pack_street_v20.gd
for a,b,c,d in [(0,420,0,350),(420,625,350,543),(625,665,543,569),(665,841,569,720)]:
    tile = end.crop((1060,a,1870,b)).resize((709,d-c), Image.Resampling.NEAREST)
    old.paste(tile,(3984,c))
old.save(ROOT/"assets/environment/street_visual_v21.webp",quality=94,method=6)
# Optional original slate-blue sky source.
if len(sys.argv)>3:
    sky = Image.open(sys.argv[3]).convert("RGB").resize((2172,720),Image.Resampling.NEAREST)
    sky.save(ROOT/"assets/environment/sky_visual_v21.webp", quality=94, method=4)
