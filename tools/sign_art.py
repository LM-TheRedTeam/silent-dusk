"""Original, pixel-scale Vietnamese storefront sign designs. No real brand logos."""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import random
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/environment/signs';OUT.mkdir(parents=True,exist_ok=True)
FONTS=Path('/usr/share/fonts/truetype/artifacts')
F={
'bold': ROOT/'assets/fonts/BarlowCondensed-Bold.ttf',
'sans':ROOT/'assets/fonts/SpaceGrotesk-Regular.ttf',
'marker':FONTS/'caveat/Caveat_700Bold.ttf',
'serif':FONTS/'playfair-display/PlayfairDisplay_700Bold.ttf',
'slab':FONTS/'oswald/Oswald_700Bold.ttf'}
def letter(d,xy,s,color,size=15,face='bold',anchor='mm',stroke=0,stroke_fill=None):
    path=F[face]
    try: f=ImageFont.truetype(str(path),size)
    except OSError: f=ImageFont.truetype(str(F['bold']),size)
    d.text(xy,s,fill=color,font=f,anchor=anchor,stroke_width=stroke,stroke_fill=stroke_fill)
def block(d,x,y,w,h,c):d.rectangle((x,y,x+w-1,y+h-1),fill=c)
def screws(d,w,h,shade='#b2a98e'):
    for x,y in [(3,3),(w-4,3),(3,h-4),(w-4,h-4)]:
        d.rectangle((x-1,y-1,x+1,y+1),fill=shade);d.point((x,y),fill='#25292a')
def grain(im,seed,amount=15):
    # Native resolution material pinholes, rust, pigment flake. Preserve type legibility.
    rng=random.Random(seed);d=ImageDraw.Draw(im);w,h=im.size
    for i in range(w*h//30):
        x,y=rng.randrange(2,w-2),rng.randrange(2,h-2)
        p=im.getpixel((x,y))
        if p[3]==0:continue
        delta=rng.randrange(-amount,amount+1)
        d.point((x,y),tuple(max(0,min(255,v+delta)) for v in p[:3])+(p[3],))
    return im
def make(which,w,h):
    im=Image.new('RGBA',(w,h));d=ImageDraw.Draw(im)
    if which=='grocery':
        # Sun-faded yellow oil-painted chapa, hand-painted lettering and cold-drink bottle.
        block(d,0,0,w,h,'#d9a83d');block(d,2,2,w-4,h-4,'#edc65e')
        block(d,0,0,w,4,'#983f31');block(d,0,h-7,w,7,'#a63e2f')
        letter(d,(32,11),'TẠP HÓA','#713629',12,'slab')
        letter(d,(w//2+12,h//2-1),'CÔ HẠNH','#a42c2b',29,'serif',stroke=1,stroke_fill='#fbe095')
        letter(d,(w//2,h-4),'BÁNH KẸO   •   NƯỚC GIẢI KHÁT','#ffe5a1',9)
        for x,c in [(13,'#327c74'),(26,'#bf4935')]:
            block(d,x+3,6,5,4,'#dce3d0');block(d,x+2,10,7,8,c);block(d,x,18,11,17,c);block(d,x+1,23,9,6,'#f4d78e')
        screws(d,w,h,'#9d673a')
    elif which=='lodging':
        # Deep cobalt enamel / brass numbers and a separate white upper panel.
        block(d,0,0,w,h,'#263c6a');block(d,2,2,w-4,h-4,'#245591')
        d.rectangle((4,4,w-5,h-5),outline='#73a0d3')
        letter(d,(w//2,10),'NHÀ TRỌ','#dce6e7',12,'sans')
        letter(d,(w//2,27),'AN BÌNH','#f5d28a',25,'slab')
        block(d,8,h-12,w-16,9,'#1b365f');letter(d,(w//2,h-7),'PHÒNG THÁNG  /  CÒN PHÒNG','#c8e4dd',9)
        screws(d,w,h)
    elif which=='cafe':
        # Dark wooden plank sign; cup illustration and hand-lettered café name.
        d.rounded_rectangle((0,0,w-1,h-1),radius=7,fill='#593626',outline='#d6a15a',width=2)
        for y in range(6,h-3,7):d.line((4,y,w-5,y),fill='#75462d')
        d.ellipse((8,8,39,h-10),fill='#b57334',outline='#f3bc6b')
        d.arc((19,14,35,28),-60,60,fill='#f4dbaf',width=2)
        block(d,13,14,13,12,'#e9d3a7');block(d,11,27,19,2,'#e9d3a7')
        d.line((19,12,17,7,20,4),fill='#fff1ca')
        letter(d,(w//2+15,20),'Cà phê Võng','#f6cd8a',25,'marker')
        letter(d,(w//2+13,h-9),'CÀ PHÊ  •  TRÀ ĐÁ','#d9ac72',9,'sans')
    elif which=='repair':
        # Corrugated painted red workshop panel, wrench emblem and black bottom stripe.
        block(d,0,0,w,h,'#792c32');block(d,2,2,w-4,h-4,'#be5140')
        for x in range(3,w-3,6):block(d,x,3,1,h-6,'#9a3c39')
        d.ellipse((7,6,43,40),fill='#423238',outline='#f7c278',width=2)
        d.line((16,31,33,14),fill='#e7dbb4',width=5);d.arc((27,9,38,20),25,300,fill='#e7dbb4',width=3)
        letter(d,(w//2+18,13),'SỬA XE','#fce4b3',14,'slab')
        letter(d,(w//2+18,29),'TÂM','#fbe2a9',24,'slab')
        block(d,0,h-10,w,10,'#332d36');letter(d,(w//2,h-5),'VÁ VỎ  •  THAY NHỚT  •  XE MÁY','#dfd0b2',9)
    elif which=='motel':
        # A distinctive neon lightbox with broken tubing and a vertical room icon.
        block(d,0,0,w,h,'#262844');d.rectangle((2,2,w-3,h-3),outline='#b95778',width=2)
        d.rectangle((5,5,w-6,h-6),outline='#623658')
        letter(d,(w//2,13),'NHÀ NGHỈ','#eab5b0',13,'sans')
        letter(d,(w//2,32),'LÊ MINH','#ffae91',28,'slab',stroke=1,stroke_fill='#ca5472')
        block(d,9,16,3,23,'#ce7c85');block(d,13,27,27,9,'#f0aaa0');block(d,38,25,3,14,'#ce7c85')
        for x in range(w-48,w-10,9):block(d,x,33,4,2,'#e87c91')
    elif which=='rice':
        # Cheap hanging canvas red/cream, scalloped edge and bowl icon.
        d.polygon([(0,0),(w-1,0),(w-1,h-5),(w-12,h-1),(w-23,h-5),(12,h-5),(0,h-1)],fill='#e7cf9b')
        block(d,0,0,w,5,'#b74735');d.line((2,7,w-3,7),fill='#a57048')
        d.pieslice((10,10,47,42),0,180,fill='#7e4331');d.arc((10,10,47,42),0,180,fill='#bd7351',width=2)
        for x in (20,27,34):d.line((x,20,x-3,15,x+1,10),fill='#c77944')
        letter(d,(w//2+15,15),'QUÁN CƠM','#843335',16,'serif')
        letter(d,(w//2+15,33),'BÌNH DÂN','#b34d35',24,'slab')
    elif which=='pharmacy':
        block(d,0,0,w,h,'#1a7672');block(d,3,3,w-6,h-6,'#c8e2cb')
        block(d,8,6,40,h-12,'#257e64');block(d,24,10,8,h-20,'#e4eed4');block(d,13,h//2-4,30,8,'#e4eed4')
        letter(d,(w//2+22,13),'HIỆU THUỐC','#23695e',12)
        letter(d,(w//2+22,30),'AN TÂM','#1b7560',25,'bold');screws(d,w,h,'#638a72')
    elif which=='electric':
        block(d,0,0,w,h,'#263c56');block(d,0,0,51,h,'#cda749')
        d.polygon([(26,4),(12,25),(26,25),(21,h-5),(42,18),(28,18)],fill='#24364d')
        letter(d,(w//2+25,16),'ĐIỆN DÂN DỤNG','#eac06c',22,'bold')
        letter(d,(w//2+25,h-10),'SỬA CHỮA  ·  LẮP ĐẶT','#a9c9d5',10,'sans')
    elif which=='warehouse':
        block(d,0,0,w,h,'#78828a');block(d,4,4,w-8,h-8,'#b6b9ad')
        for y in range(8,h,6):d.line((5,y,w-6,y),fill='#a0a89f')
        letter(d,(w//2,h//2),'KHO VẬT TƯ AN BÌNH','#394958',29,'slab')
        screws(d,w,h,'#a07755')
    elif which=='evacuation':
        block(d,0,0,w,h,'#19695f');d.rectangle((3,3,w-4,h-4),outline='#d9e7bf',width=2)
        letter(d,(w//2-22,h//2),'KHU SƠ TÁN','#ecedc8',26,'slab')
        d.polygon([(w-72,h//2-5),(w-28,h//2-5),(w-28,7),(w-8,h//2),(w-28,h-7),(w-28,h//2+5),(w-72,h//2+5)],fill='#e7e7b8')
    grain(im,sum(map(ord,which)),25)
    return im

SPECS=[
('grocery',29,238,264,47),('lodging',337,238,238,48),('cafe',641,243,197,43),
('repair',902,239,247,47),('motel',1212,234,300,54),('rice',1592,241,274,47),
('pharmacy',1932,237,231,49),('electric',2232,240,268,45),('warehouse',2569,240,391,46),('evacuation',3037,240,394,46)]
def paint_signs(im):
    d=ImageDraw.Draw(im)
    for kind,x,y,w,h in SPECS:
        # Mounts and depth distinct from painted material; texture itself is an asset.
        block(d,x+4,y+5,w,h,'#2d303b')
        tex=make(kind,w,h);tex.save(OUT/(kind+'.png'),optimize=True)
        im.alpha_composite(tex,(x,y))
        # Brackets and rain-streaks into the facade at the mounting points.
        for bx in (x+6,x+w-9):
            block(d,bx,y+h,3,5,'#493c3b')
