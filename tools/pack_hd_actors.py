"""Pack generated, transparent pose artwork into native-resolution game atlases.
Inputs are the approved-source pose sheets; no sprite painting is done here.
Usage: python tools/pack_hd_actors.py minh_sheet.png people_sheet.png street_sheet.png
"""
from PIL import Image
from pathlib import Path
import sys, statistics
ROOT = Path(__file__).resolve().parents[1]
CELL, BASE = 224, 216

def cells(path):
    im=Image.open(path).convert("RGBA")
    return [im.crop((round(c*im.width/4),round(r*im.height/4),round((c+1)*im.width/4),round((r+1)*im.height/4))) for r in range(4) for c in range(4)]

def crop_pose(im):
    # Ignore tiny translucent generator fringe; preserve the original painted pixels.
    a=im.getchannel('A')
    bbox=a.point(lambda x:255 if x>=128 else 0).getbbox()
    if bbox is None: raise ValueError("Empty pose")
    im=im.crop(bbox)
    im.putalpha(im.getchannel('A').point(lambda x:0 if x<64 else x))
    return im

def normal(im,scale):
    im=crop_pose(im)
    im=im.resize((round(im.width*scale),round(im.height*scale)),Image.Resampling.NEAREST)
    # Anchor at pelvis, rather than the extended arms or backpack.
    a=im.getchannel('A')
    xs=[x for y in range(round(im.height*.54),round(im.height*.65)) for x in range(im.width) if a.getpixel((x,y))>=128]
    pivot=round(statistics.median(xs)) if xs else im.width//2
    return im,pivot

def pack(poses,name,columns=4):
    out=Image.new('RGBA',(columns*CELL,((len(poses)+columns-1)//columns)*CELL))
    for i,(im,pivot) in enumerate(poses):
        x=i%columns*CELL+CELL//2-pivot
        y=i//columns*CELL+BASE-im.height
        if x<i%columns*CELL or x+im.width>(i%columns+1)*CELL or y<i//columns*CELL:
            raise ValueError(f"{name} pose {i} exceeds cell")
        out.alpha_composite(im,(x,y))
    out.save(ROOT/'assets/characters'/name,lossless=True,method=6)

def actor(src,height,name,fall=False):
    scale=height/crop_pose(src[0]).height
    poses=[normal(im,scale) for im in src]
    if fall:
        im,_=poses[3]
        for angle in (0,14,28,44,60,76,90,90):
            # Technical rotated body frames keep the corpse on the same ground anchor.
            rotated=im.rotate(angle,Image.Resampling.NEAREST,expand=True)
            rotated=rotated.crop(rotated.getbbox())
            poses.append((rotated,rotated.width//2))
    pack(poses,name)

minh,people,street=sys.argv[1:4]
actor(cells(minh),160,'minh_hd.webp')
people=cells(people)
actor(people[:4],151,'walker_hd.webp',True)
actor(people[4:8],157,'runner_hd.webp',True)
actor(people[8:12],145,'survivor_lan_hd.webp')
actor(people[12:],146,'survivor_bay_hd.webp')

# Fit new facade art to actual fixed collision/door/sidewalk coordinates.
# Stretch the ground-floor architecture to adult scale; retain sky alpha.
im=Image.open(street).convert('RGBA')
im.putalpha(im.getchannel('A').point(lambda x:0 if x<64 else x))
patch=Image.new('RGBA',(1280,540))
# Source ratios from the generated art: sign/ground-floor transition at .50,
# door bottoms at .74, curb roughly .80. Preserve an unobstructed walk lane.
for a,b,c,d in [(0,.50,0,212),(.50,.74,212,407),(.74,.80,407,427),(.80,1,427,540)]:
    seg=im.crop((0,round(a*im.height),im.width,round(b*im.height))).resize((1280,d-c),Image.Resampling.NEAREST)
    patch.alpha_composite(seg,(0,c))
# Replace the first stretch, retaining a short blend before the old motel art.
old=Image.open(ROOT/'assets/environment/street.png').convert('RGBA')
blend=Image.new('L',(1280,540))
blend.putdata([255 if x<1175 else max(0,round(255*(1280-x)/105)) for y in range(540) for x in range(1280)])
old.paste(patch,(0,0),blend)
old.save(ROOT/'assets/environment/street_hd.webp',quality=92,method=6)

if len(sys.argv)>4:
    # Six ordered pose bounds: source poses have different vertical baselines.
    # The first 3 rest on the mattress; the last 3 stand on the floor.
    src=Image.open(sys.argv[4]).convert('RGBA')
    bounds=[(37,271,516,379),(581,123,1018,377),(1118,98,1472,379),(138,635,366,946),(683,508,890,947),(1180,467,1328,947)]
    out=Image.new('RGBA',(4*CELL,2*CELL))
    for i,b in enumerate(bounds):
        im=crop_pose(src.crop(b))
        im=im.resize((round(im.width/3),round(im.height/3)),Image.Resampling.NEAREST)
        x=(i%4)*CELL+(CELL-im.width)//2
        y=(i//4)*CELL+BASE-(64 if i<3 else 0)-im.height
        out.alpha_composite(im,(x,y))
    out.save(ROOT/'assets/characters/minh_wake_hd.webp',lossless=True,method=6)
