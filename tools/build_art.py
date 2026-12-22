"""Original, deterministic Silent Dusk Phase 1 raster art generator.
All geometry, palette, textures and animations authored for this project.
Prototype sprites, not approved commercial final assets.
Requires Pillow; output PNGs are committed and no Python is required to run Godot.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import math, random, json
from sign_art import paint_signs
ROOT=Path(__file__).resolve().parents[1]
ENV=ROOT/'assets/environment'; CHAR=ROOT/'assets/characters'; LIGHT=ROOT/'assets/lighting'; UI=ROOT/'assets/ui'
for folder in (ENV,CHAR,LIGHT,UI): folder.mkdir(parents=True,exist_ok=True)
R=random.Random(2032)
FONTPATH=Path('/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf')
def font(n):
    try:return ImageFont.truetype(str(FONTPATH),n)
    except OSError:return ImageFont.load_default()
def box(d,x,y,w,h,c): d.rectangle((int(x),int(y),int(x+w-1),int(y+h-1)),fill=c)
def poly(d,p,c): d.polygon([(int(x),int(y)) for x,y in p],fill=c)
def line(d,p,c,w=1): d.line([(int(x),int(y)) for x,y in p],fill=c,width=w)
def text(d,x,y,s,c,n=13,anchor='mm'):
    # 1-bit rasterized display text, no antialiasing on in-world signs.
    mask=Image.new('1',(max(1,len(s)*n),n*3))
    q=ImageDraw.Draw(mask); q.text((mask.width//2,mask.height//2),s,font=font(n),fill=1,anchor='mm')
    bb=mask.getbbox()
    if bb:
        mask=mask.crop(bb); d.bitmap((int(x-mask.width/2),int(y-mask.height/2)),mask,fill=c)
def texture(d,x,y,w,h,colors,count):
    for _ in range(count):
        px=x+R.randrange(max(1,w)); py=y+R.randrange(max(1,h))
        box(d,px,py,R.choice((1,1,2,3,4)),R.choice((1,1,2)),R.choice(colors))
def gradient(w,h,a,b):
    im=Image.new('RGBA',(w,h)); d=ImageDraw.Draw(im)
    for y in range(h):
        t=y/max(1,h-1); q=tuple(round(a[i]+(b[i]-a[i])*t) for i in range(3))+(255,)
        d.line((0,y,w,y),fill=q)
    return im
def save(im,p): im.save(p,optimize=True)
W=3520; H=540; G=428
# Sky: subtle ordered dithering, horizon after the last light.
sky=gradient(1600,H,(26,42,79),(222,126,83)); d=ImageDraw.Draw(sky)
# Layered sunset: angular warm cloud wisps catching the last light.
for cx,cy,cw in [(32,47,320),(420,68,250),(822,37,330),(1150,90,370)]:
    poly(d,[(cx,cy+15),(cx+cw*.17,cy+3),(cx+cw*.54,cy),(cx+cw*.91,cy+8),(cx+cw,cy+13),(cx+cw*.55,cy+18)],'#78556d')
    poly(d,[(cx+10,cy+16),(cx+cw*.52,cy+19),(cx+cw*.94,cy+13),(cx+cw*.56,cy+23),(cx+35,cy+21)],'#c37466')
for i in range(65):
    x=R.randrange(1600);y=R.randrange(20,265);w=R.randrange(20,150); h=R.randrange(1,5)
    box(d,x,y,w,h,R.choice(['#514968','#66516b','#8e5e72','#c37b71']))
for y in range(220,308,3):
    box(d,0,y,1600,1,'#b9786f' if y%6 else '#a96b70')
save(sky,ENV/'sky.png')
# Far background, roofs and trees behind urban road.
far=Image.new('RGBA',(1800,H));d=ImageDraw.Draw(far)
poly(d,[(0,248),(110,221),(225,235),(330,208),(459,232),(590,199),(760,255),(978,210),(1110,238),(1240,205),(1410,247),(1600,210),(1800,245),(1800,540),(0,540)],'#3d5151')
for x in range(-30,1800,73):
    h=R.randrange(40,140);y=343-h; w=R.randrange(44,83)
    col=R.choice(['#34474b','#405353','#485756','#3a4b4d'])
    box(d,x,y,w,h+100,col);poly(d,[(x-5,y),(x+w//2,y-16),(x+w+5,y),(x+w,y+4),(x,y+4)],'#2f4246')
    if R.random()<.8:
        for iy in range(y+15,338,24):
            for ix in range(x+9,x+w-7,15):box(d,ix,iy,5,9,'#516061')
    if R.random()<.25:
        box(d,x+w//2,y-32,2,30,'#334449');line(d,[(x+w//2-8,y-25),(x+w//2+9,y-25)],'#334449')
save(far,ENV/'far.png')
# Near layer with palms, distant rooflines and electricity poles.
near=Image.new('RGBA',(W,H));d=ImageDraw.Draw(near)
for x in range(-40,W,116):
    h=R.randrange(68,150);y=356-h;w=R.randrange(82,130);col=R.choice(['#465757','#425152','#39494a'])
    box(d,x,y,w,428-y,col);poly(d,[(x-4,y),(x+25,y-19),(x+w-7,y-19),(x+w+4,y+2)],'#3b4948')
    for dx in range(15,w-18,25):
        box(d,x+dx,y+24,11,23,'#293e41');box(d,x+dx+1,y+25,3,20,'#5a6765')
def palm(draw,x,y,h=135,shade='#273e3e'):
    poly(draw,[(x-4,y),(x+2,y),(x+12,y-h),(x+7,y-h)],shade)
    tx=x+9;ty=y-h
    for dx,dy in [(-49,-13),(-45,12),(-34,36),(-15,-39),(12,-37),(42,-16),(49,12),(29,34)]:
        poly(draw,[(tx,ty),(tx+dx*.52,ty+dy*.55-7),(tx+dx,ty+dy),(tx+dx*.66,ty+dy*.72+7)],shade)
for x in [190,420,740,1230,1510,1970,2190,2810,3180,3410]:palm(d,x,420,R.randrange(135,200))
save(near,ENV/'near.png')
# Main facade layer and wet street.
im=Image.new('RGBA',(W,H));d=ImageDraw.Draw(im)
box(d,0,G,W,H-G,'#253034');box(d,0,G,W,5,'#65706d');box(d,0,G+5,W,12,'#3d4747')
for y in range(G+17,H):
    t=(y-G)/112;col=tuple(int(v*(1-t)+z*t) for v,z in zip((48,59,85),(19,27,48)))
    box(d,0,y,W,1,col)
texture(d,0,G+18,W,H-G-21,['#425153','#313c40','#65716c','#20292c'],3700)
for x in range(0,W,95):
    line(d,[(x,G+20),(x+16,G+21),(x+19,G+26),(x+35,G+26)],'#3f4b4b')
for x in range(0,W,185):
    box(d,x,G+76,64,2,'#939488');box(d,x+4,G+79,56,1,'#797b71')
def wall(d,x,y,w,h,c):
    box(d,x,y,w,h,c);box(d,x,y,w,6,'#263b3c');box(d,x,y+h-17,w,17,'#3a4a49')
    texture(d,x+3,y+8,w-6,h-27,[c,'#8b8275','#797e7c','#bdab8f'],max(35,w*h//200))
    for j in range(w//50):
        xx=x+R.randrange(4,w-4);yy=y+R.randrange(15,h-25);line(d,[(xx,yy),(xx-3,yy+9),(xx+2,yy+16),(xx,yy+23)],'#445651')
def window(d,x,y,w,h,light=False,bars=True):
    box(d,x-3,y-3,w+6,h+7,'#303e3d');box(d,x,y,w,h,'#192930');box(d,x+2,y+2,w-4,h-4,'#e1aa67' if light else '#334e6a')
    for i in range(3,w-3,16):
        box(d,x+i,y+1,2,h-2,'#263c3f')
    box(d,x,y+h//2,w,2,'#263c3f');box(d,x-5,y+h,w+10,4,'#a19b84')
    if bars:
        for i in range(5,w,8):box(d,x+i,y,1,h,'#738077')
    if light:box(d,x+3,y+3,5,h-6,'#ffce82')
def shutter(d,x,y,w,h,open=False):
    box(d,x-4,y-4,w+8,h+4,'#293b3b');box(d,x,y,w,h,'#253b3d' if open else '#586965')
    if not open:
        for yy in range(y+2,y+h-2,5):box(d,x,yy,w,1,'#354c4c');box(d,x,yy+1,w,1,'#87918a')
        box(d,x+w//2-4,y+h-14,8,3,'#989b87')
    else:
        box(d,x+5,y+8,w-10,h-8,'#1b292c');box(d,x+9,y+12,w-18,21,'#374942')
def door(d,x,y,w,h,col='#485c5a'):
    box(d,x-5,y-4,w+10,h+4,'#263b3e');box(d,x,y,w,h,col)
    box(d,x+5,y+7,w-10,h-12,'#354846');box(d,x+8,y+10,w-16,h-18,'#526961');box(d,x+w-11,y+h//2,4,4,'#beaa7e');box(d,x-7,y+h,w+14,4,'#85887b')
def sign(d,x,y,w,h,s,bg='#43565b',fg='#ded9c2',sub=None):
    box(d,x+3,y+4,w,h,'#28343b');box(d,x,y,w,h,bg);box(d,x+2,y+2,w-4,h-4,'#65756e' if bg=='#43565b' else bg)
    line(d,[(x+2,y+2),(x+w-2,y+2),(x+w-2,y+h-2)],'#a5aa90')
    text(d,x+w/2,y+h*(.4 if sub else .5),s,fg, min(19,int((w-10)/max(1,len(s)) * 1.55)))
    if sub:text(d,x+w/2,y+h*.76,sub,'#d2c5a0',9)
def tile_roof(d,x,y,w,depth=31,col='#754f43'):
    poly(d,[(x-7,y+depth),(x+19,y),(x+w-14,y),(x+w+8,y+depth)],col)
    for xx in range(x-2,x+w,7):line(d,[(xx+11,y+3),(xx,y+depth-1)],'#996b57');line(d,[(xx+13,y+3),(xx+2,y+depth-1)],'#503e3a')
    box(d,x-8,y+depth,w+17,4,'#333d3b')
def awning(d,x,y,w):
    poly(d,[(x,y),(x+w,y),(x+w+9,y+15),(x-9,y+15)],'#355760')
    for i in range(0,w,20):poly(d,[(x+i,y),(x+i+9,y),(x+i+12,y+15),(x+i-2,y+15)],'#80938b')
    box(d,x-9,y+15,w+18,3,'#263c40')
def balcony(d,x,y,w):
    box(d,x-4,y,w+8,7,'#747c71');box(d,x,y-26,w,3,'#293c3e')
    for i in range(2,w,9):box(d,x+i,y-24,2,24,'#344b4b')
    box(d,x,y-2,w,3,'#344b4b')
# Distinct shop houses and rental building; no world-space perspective cheating.
for x,w,y,col in [(20,280,142,'#b58b60'),(326,260,104,'#7a919c'),(625,230,163,'#977266'),(891,270,130,'#738c8c'),(1194,335,78,'#b79b83'),(1580,300,157,'#a08760'),(1920,260,131,'#83a38f'),(2220,290,107,'#7a86a0'),(2555,420,152,'#a69c82'),(3020,430,126,'#72969c')]:
    wall(d,x,y,w,G-y,col)
    # rain-stained parapets, roof edges and trim
    box(d,x-4,y-6,w+8,10,'#394e4c');box(d,x-4,y-6,w+8,2,'#9b9e85')
    for xx in [x+8,x+w-12]:box(d,xx,y+10,6,G-y-17,'#95a091')
    for wx in range(x+25,x+w-45,70):
        window(d,wx,y+25,42,57,light=(wx//70)%6==0)
        if y<145: balcony(d,wx-7,y+93,58)
        if y<100:window(d,wx,y+115,42,54,False)
    if x!=1194:tile_roof(d,x+2, G-177,w-4,24, '#735647' if x%2==0 else '#586c68')
    wall(d,x+5,G-150,w-10,150,col)
    box(d,x+9,G-150,w-18,3,'#a7a895')
    door(d,x+w-60,G-111,40,111)
    for ix in range(x+20,x+w-75,75):shutter(d,ix,G-103,63,103,open=(x==625 or x==1920))
# Rental room entrance and unique business-specific raster sign textures.
door(d,463,G-123,52,123,'#52685e')
window(d,356,G-100,75,70,False);door(d,526,G-104,42,104)
box(d,459,G-128,64,5,'#d2b584')
awning(d,31,G-132,256)
awning(d,644,G-133,195)
paint_signs(im)
d=ImageDraw.Draw(im)
# Window boxes, weathered posters, wall-mounted lamps and a few local facade accents.
for x,y,c in [(34,306,'#bf804b'),(330,304,'#6792b7'),(625,304,'#d6a96a'),(905,310,'#b45c4c'),(1214,310,'#cc7392'),(1940,307,'#72b9a2')]:
    box(d,x,y,12,5,'#3d3a49');box(d,x+2,y+5,8,3,c)
for x,y in [(273,340),(345,358),(848,337),(1178,322),(1560,355),(2191,332)]:
    box(d,x,y,11,17,'#c8bba4');box(d,x+2,y+2,7,4,'#a64e4d');box(d,x+2,y+9,7,1,'#68646b');box(d,x+2,y+12,5,1,'#837971')
# alley background, brick edges, drainage, doors.
for xx in [299,590,860,1167,1538,1884,2182,2516,2982]:
    box(d,xx,272,20,G-272,'#283d3e');box(d,xx+5,310,10,G-310,'#1c3035');box(d,xx-2,G-3,25,3,'#81877a')
    for yy in range(284,410,20):line(d,[(xx+2,yy),(xx+16,yy+1)],'#3a5552')
def bike(d,x,y,col='#8b5047'):
    # side silhouette tires, rims, spokes, shaped frame, petrol tank, fenders, handlebars
    for cx in [x+13,x+72]:
        d.ellipse((cx-12,y-23,cx+12,y+1),fill='#1a2429');d.ellipse((cx-8,y-19,cx+8,y-3),fill='#697777')
        d.ellipse((cx-6,y-17,cx+6,y-5),fill='#263539')
        for a in range(0,360,60):line(d,[(cx,y-11),(cx+int(math.cos(math.radians(a))*7),y-11+int(math.sin(math.radians(a))*7))],'#76847d')
    poly(d,[(x+9,y-22),(x+25,y-39),(x+49,y-34),(x+64,y-23),(x+57,y-15),(x+27,y-14)],col)
    poly(d,[(x+26,y-34),(x+45,y-37),(x+58,y-31),(x+52,y-24),(x+31,y-22)],'#445e60')
    box(d,x+17,y-40,33,4,'#252c2e');box(d,x+52,y-24,16,4,'#a6ae9d')
    line(d,[(x+59,y-44),(x+70,y-13)],'#9ba9a2',3);line(d,[(x+58,y-44),(x+70,y-47)],'#718480',3);box(d,x+70,y-49,5,6,'#b8b89b');box(d,x+5,y-31,7,4,'#bc7563')
for x,c in [(92,'#7c4843'),(709,'#48747a'),(1080,'#7b6050'),(1518,'#657366'),(2070,'#925e46'),(2492,'#557477')]:bike(d,x,G-3,c)
def stool(d,x,y,col='#9b544a'):
    poly(d,[(x,y-15),(x+23,y-15),(x+21,y-9),(x+2,y-9)],col)
    box(d,x+3,y-9,4,9,'#563e3b');box(d,x+16,y-9,4,9,'#563e3b')
for x,c in [(58,'#56818a'),(89,'#a36756'),(678,'#a75e4f'),(805,'#4d7780'),(1630,'#9b5347'),(1693,'#627966')]:stool(d,x,G-2,c)
# Vietnamese vending cart
box(d,1783,G-68,77,49,'#82938a');box(d,1785,G-64,73,32,'#446368');box(d,1785,G-62,73,2,'#ccd4be')
for i in range(6):box(d,1790+i*10,G-48,7,5,'#a99a6e')
box(d,1778,G-72,87,6,'#7b5147');box(d,1785,G-26,74,11,'#84938a');text(d,1822,G-20,'BÁNH MÌ','#3d5558',10)
for xx in [1793,1849]:d.ellipse((xx-8,G-17,xx+8,G-1),fill='#253639',outline='#6f817b',width=2)
# Ground puddles reflect signs, irregular restrained highlights
for x,y,w,h in [(105,G+29,158,8),(382,G+44,123,10),(768,G+64,155,8),(1230,G+30,218,12),(1600,G+48,186,7),(2122,G+32,122,9),(2780,G+58,214,7)]:
    poly(d,[(x,y),(x+w*.25,y-3),(x+w*.69,y),(x+w,y+2),(x+w*.8,y+h),(x+w*.12,y+h+2)],'#384e51')
    for j in range(8):
        xx=x+R.randrange(w);yy=y+R.randrange(max(1,h));box(d,xx,yy,R.randrange(4,21),1,R.choice(['#719db0','#d59274','#c2b184','#638d9e']))
# street poles, ceramic insulators, decorative cables are independent foreground layer
for x in [306,873,1548,2207,2992]:
    box(d,x-5,113,10,G-111,'#536b66');box(d,x-4,113,2,G-111,'#87968b');box(d,x-6,G-25,12,27,'#3e5350')
    box(d,x-19,114,38,4,'#344d4d')
    for xx in [x-13,x,x+13]:box(d,xx-2,105,5,8,'#acae93')
    line(d,[(x,160),(x+33,154),(x+39,163)],'#445754',3);box(d,x+35,159,13,5,'#bbb79a');box(d,x+36,164,11,2,'#decf9a')
    # aged posters, taped notices
    box(d,x-4,G-85,8,14,'#aca491');box(d,x-3,G-83,6,2,'#7d7161')
for a,b in zip([306,873,1548,2207],[873,1548,2207,2992]):
    for yy in [106,112,117]:
        pts=[(a+(b-a)*i/30,yy+int(math.sin(math.pi*i/30)*20)) for i in range(31)]
        line(d,pts,'#263a3d',1)
# sparse grass and street detail
for x in range(0,W,43):
    if R.random()<.45:
        for j in range(5):
            xx=x+j*2;line(d,[(xx,G),(xx+R.randint(-4,4),G-R.randint(3,9))],'#61785c')
save(im,ENV/'street.png')
# Separate near-camera silhouettes at edges of buildings; mostly transparent
fg=Image.new('RGBA',(W,H));f=ImageDraw.Draw(fg)
for x in [10,592,1880,2980,3490]:
    poly(f,[(x-4,540),(x+6,540),(x+13,438),(x+7,430)],'#18292c')
    for i in range(8):
        a=R.uniform(-1.3,1.3);px=x+int(a*37);py=R.randrange(461,527)
        poly(f,[(x+4,530),(px,py),(px+9,py+6),(x+8,530)],'#273a37')
save(fg,ENV/'foreground.png')
# Interior, full side-view cutaway, rental room.
rw=1280;room=Image.new('RGBA',(rw,H));d=ImageDraw.Draw(room)
box(d,0,0,rw,H,'#1d2a30');box(d,32,42,rw-64,386,'#6c7369');box(d,32,42,rw-64,13,'#313d3d');box(d,35,55,rw-70,5,'#9b9c88')
texture(d,35,60,rw-70,345,['#626a60','#797e70','#535d58','#828476'],8500)
box(d,30,316,rw-60,112,'#57716e');box(d,30,316,rw-60,3,'#a2a38b');box(d,30,G-12,rw-60,12,'#354b4b');box(d,0,G,rw,H-G,'#343e3c')
for x in range(0,rw,38):line(d,[(x,G),(x+24,H)],'#202f32')
for y in range(G+8,H,16):line(d,[(0,y),(rw,y)],'#56635b')
texture(d,0,G+3,rw,H-G-4,['#4a514a','#283634','#63695c'],920)
# cracks and damp stains
for xx in [84,320,725,1040]:
    for i in range(12):
        x=xx+R.randrange(-23,25);y=73+R.randrange(85)
        box(d,x,y,R.randrange(1,4),R.randrange(4,15),'#58645a')
# doorway to street
door(d,102,G-175,83,175,'#705f4b');box(d,112,G-166,62,154,'#514b40')
for yy in [G-155,G-106,G-57]:
    box(d,117,yy,52,39,'#725f4e');box(d,120,yy+3,46,33,'#645744')
box(d,160,G-91,6,5,'#d1bd8d');sign(d,97,G-199,94,20,'LỐI RA','#3d5b59','#e5dcad')
# window with old bars and moon/dusk light; curtains
window(d,375,115,220,150,True,True)
poly(d,[(369,104),(403,104),(416,267),(369,273)],'#576e70');poly(d,[(580,104),(605,104),(607,274),(568,268)],'#60787c')
for xx in range(376,405,5):line(d,[(xx,110),(xx+3,264)],'#859592')
box(d,360,102,253,4,'#4b5350')
# bed/blanket and pillow
box(d,305,G-61,224,54,'#574b3b');box(d,300,G-65,235,19,'#b7ac8d');box(d,299,G-66,238,4,'#dfcfaa');box(d,307,G-62,69,14,'#ded2b3')
poly(d,[(374,G-65),(526,G-65),(535,G-47),(521,G-38),(372,G-39)],'#637977')
for xx in range(385,520,27):line(d,[(xx,G-62),(xx+4,G-40)],'#8d9b8a')
box(d,304,G-16,9,16,'#302f2a');box(d,520,G-16,9,16,'#302f2a')
# wardrobe and battered suitcase
box(d,660,G-201,94,201,'#675849');box(d,664,G-197,86,193,'#8c7558');box(d,707,G-195,2,190,'#4e493c')
for x in [668,713]:
    box(d,x,G-186,38,167,'#71634e');box(d,x+3,G-183,32,161,'#8b765f')
box(d,699,G-100,3,15,'#b7aa83');box(d,712,G-100,3,15,'#b7aa83')
texture(d,667,G-190,83,183,['#76654e','#a38c6c','#5e5142'],650)
box(d,797,G-38,72,35,'#3e4d4a');box(d,801,G-33,64,27,'#65746a');box(d,816,G-44,31,6,'#2d3938');box(d,830,G-32,5,23,'#a59d80')
# table, dead telephone, family photo, red thermos and enamel cup
box(d,909,G-76,161,9,'#8d7a5f');box(d,918,G-67,7,67,'#514a3b');box(d,1055,G-67,7,67,'#514a3b');box(d,920,G-62,143,5,'#6c624d')
box(d,932,G-89,33,13,'#293d3e');box(d,930,G-94,36,5,'#59635a');box(d,940,G-91,15,4,'#1d2c31')
box(d,978,G-106,13,29,'#a5594e');box(d,977,G-111,15,5,'#5b6761');box(d,980,G-109,11,3,'#bbbd9d')
box(d,1004,G-89,13,13,'#b0b6a1');box(d,1017,G-86,4,3,'#939b8d')
box(d,1031,G-106,25,30,'#a59470');box(d,1034,G-103,19,24,'#53685e');poly(d,[(1035,G-87),(1041,G-97),(1046,G-91),(1051,G-97),(1054,G-80)],'#cdba9a')
# calendar 2032 with Vietnamese dates
box(d,863,100,49,74,'#b8b6a1');box(d,863,100,49,14,'#8a4d43');text(d,887,107,'2032','#e6dac1',10);text(d,887,126,'THÁNG 8','#464f48',9)
for yy in range(138,169,6):
    for xx in range(868,908,6):box(d,xx,yy,2,2,'#6a6c5d')
# fan and wall socket
box(d,1107,G-8,52,8,'#3f5250');box(d,1130,G-101,4,93,'#798981');d.ellipse((1106,G-140,1156,G-90),fill='#405553',outline='#9fa99a',width=3)
for a in range(0,360,30):
    line(d,[(1131,G-115),(1131+int(math.cos(math.radians(a))*22),G-115+int(math.sin(math.radians(a))*22))],'#778c83')
for a in [0,120,240]:
    ang=math.radians(a);poly(d,[(1131,G-115),(1131+18*math.cos(ang),G-115+18*math.sin(ang)),(1131+12*math.cos(ang+.6),G-115+12*math.sin(ang+.6))],'#a8b39e')
d.ellipse((1128,G-118,1134,G-112),fill='#b6bdad')
# ceiling tube, wire and small photograph
box(d,525,67,180,10,'#3c4946');box(d,535,69,161,5,'#b5b6a1')
box(d,227,151,51,62,'#655e4d');box(d,231,155,43,54,'#8c9680');poly(d,[(232,191),(248,175),(265,189),(273,204),(232,204)],'#617268')
text(d,252,162,'AN BÌNH','#e4ddc1',7)
save(room,ENV/'rental_room.png')
# flashlight cone texture: luminance + alpha for PointLight2D additive lighting
lw=512;lh=256;light=Image.new('RGBA',(lw,lh));px=light.load()
# cone emanates near left of image; texture offset places origin near player.
for y in range(lh):
    for x in range(lw):
        dx=x-28;dy=y-lh/2
        if dx<0:continue
        spread=max(7,dx*.37);edge=max(0,1-abs(dy)/spread);fade=max(0,1-dx/(lw-28))
        power=(edge**.8)*(fade**.8); core=max(0,1-math.hypot(dx,dy)/34)*.45
        a=int(min(1,power+core)*220)
        if a: px[x,y]=(240,226,193,a)
save(light,LIGHT/'flashlight.png')
# small round light texture for warm neon/window bloom
rad=Image.new('RGBA',(192,192));p=rad.load()
for y in range(192):
    for x in range(192):
      a=int(max(0,1-math.hypot(x-96,y-96)/96)**1.7*255)
      p[x,y]=(255,244,218,a)
save(rad,LIGHT/'glow.png')
# Adult Nguyễn Minh, 112-ish pixels from boots to hair. All frames share canvas and origin.
CELL=128; FRAMES={'idle':4,'walk':8,'run':8,'crouch':6,'interact':4}
def limb(d,a,b,c,base,shade,highlight,width1=9,width2=7):
    def seg(p,q,w,col):
        dx=q[0]-p[0];dy=q[1]-p[1];m=max(1,math.hypot(dx,dy));nx=-dy/m*w/2;ny=dx/m*w/2
        poly(d,[(p[0]+nx,p[1]+ny),(q[0]+nx,q[1]+ny),(q[0]-nx,q[1]-ny),(p[0]-nx,p[1]-ny)],col)
    seg(a,b,width1+3,'#1c292b');seg(b,c,width2+3,'#1c292b');seg(a,b,width1,base);seg(b,c,width2,base);seg((a[0]-1,a[1]),(b[0]-1,b[1]),2,highlight);seg((b[0]+2,b[1]),(c[0]+2,c[1]),2,shade)
def frame(state,i,n):
    im=Image.new('RGBA',(CELL,CELL));d=ImageDraw.Draw(im)
    ang=2*math.pi*i/n
    walk=state in ('walk','run','crouch');run=state=='run';crouch=state=='crouch'
    bob=round((1-math.cos(ang*2))*1.1) if walk else round(math.sin(ang)*1)
    hipy=75+(13 if crouch else 0)+bob;hx=62+(4 if run else 0)
    headx=hx+(6 if run or crouch else 1);hy=hipy-61+(4 if crouch else 0)
    stride=17 if run else 11 if walk else 1
    # Far leg and near leg, knees and boots, distinct silhouette.
    for side in (-1,1):
        a=ang+(math.pi if side==-1 else 0)
        off=math.sin(a)*stride if walk else side*2
        lift=max(0,math.cos(a))* (11 if run else 5 if walk else 0)
        foot=(hx+off+side*2,118-lift);knee=(hx+off*.55+(5 if crouch else 0),hipy+((118-hipy)*.48)-lift*.35)
        base='#3d4c4d' if side==1 else '#303d41';high='#53615c' if side==1 else '#3e4d4b'
        limb(d,(hx+side*3,hipy),knee,foot,base,'#29383a',high,12,9)
        fx,fy=foot;poly(d,[(fx-6,fy-3),(fx+4,fy-4),(fx+9,fy+1),(fx+10,fy+4),(fx-6,fy+4),(fx-7,fy+1)],'#1b282a');box(d,fx-5,fy,12,3,'#394340');box(d,fx-5,fy+3,14,1,'#778077')
    # backpack behind torso: seams, buckles, pocket
    poly(d,[(hx-8,hipy-49),(hx-20,hipy-44),(hx-25,hipy-18),(hx-20,hipy-7),(hx-8,hipy-6),(hx-4,hipy-16),(hx-5,hipy-44)],'#222e30')
    poly(d,[(hx-9,hipy-46),(hx-19,hipy-42),(hx-22,hipy-19),(hx-18,hipy-11),(hx-9,hipy-10)],'#6d6950')
    poly(d,[(hx-18,hipy-38),(hx-22,hipy-21),(hx-19,hipy-14),(hx-14,hipy-13),(hx-13,hipy-35)],'#8b7c5b')
    box(d,hx-22,hipy-22,8,9,'#5b624e');line(d,[(hx-22,hipy-22),(hx-14,hipy-22),(hx-14,hipy-14)],'#a19a75');box(d,hx-19,hipy-23,3,4,'#b6aa83')
    # torso, jacket hem, olive material. Side profile shoulder/neck.
    poly(d,[(hx-10,hipy-47),(headx-4,hy+20),(headx+5,hy+20),(hx+13,hipy-44),(hx+14,hipy-16),(hx+10,hipy+3),(hx-13,hipy+3),(hx-15,hipy-14),(hx-14,hipy-36)],'#1c2e2f')
    poly(d,[(hx-10,hipy-44),(headx-4,hy+22),(headx+5,hy+22),(hx+10,hipy-42),(hx+11,hipy-16),(hx+8,hipy),(hx-11,hipy),(hx-12,hipy-14),(hx-11,hipy-35)],'#59694b')
    poly(d,[(hx-9,hipy-40),(hx-7,hipy-8),(hx+1,hipy-3),(hx+4,hipy-12),(hx+1,hipy-43)],'#75805a')
    poly(d,[(hx+4,hipy-42),(hx+10,hipy-32),(hx+10,hipy-5),(hx+2,hipy-3)],'#394f40')
    line(d,[(hx+6,hipy-39),(hx+7,hipy-3)],'#a49e73');box(d,hx+5,hipy-22,2,4,'#b8ad85')
    line(d,[(hx-10,hipy-39),(hx-6,hipy-20),(hx-5,hipy-8)],'#373f31',3);line(d,[(hx-11,hipy-15),(hx-4,hipy-18),(hx,hipy-16)],'#4a5942')
    box(d,hx-11,hipy-3,19,3,'#394d3d');box(d,hx-6,hipy-27,7,5,'#697859');line(d,[(hx-6,hipy-27),(hx+1,hipy-27)],'#8a9272')
    # near arm. Skin and articulated hand.
    swing=-math.sin(ang)* (15 if run else 10 if walk else 1);reach=state=='interact'
    shoulder=(hx-2,hipy-43);elbow=(hx+3+swing*.46,hipy-23-(7 if reach else 0));hand=(hx+5+swing+(22 if reach else 0),hipy-6-(23 if reach else 0))
    limb(d,shoulder,elbow,hand,'#637352','#3e5241','#85916a',11,8)
    x,y=hand;poly(d,[(x-4,y-4),(x+3,y-4),(x+6,y),(x+4,y+5),(x-2,y+5),(x-4,y+1)],'#b29177');box(d,x+2,y-1,3,3,'#d6b496');box(d,x-3,y-5,6,2,'#3d5140')
    # head 18x25, side-view profile nose/jaw, ear, stubble, glasses.
    poly(d,[(headx-6,hy+18),(headx-6,hy+25),(headx+4,hy+28),(headx+7,hy+19)],'#9d7f68')
    poly(d,[(headx-7,hy+2),(headx+4,hy),(headx+10,hy+4),(headx+11,hy+10),(headx+14,hy+15),(headx+10,hy+17),(headx+11,hy+22),(headx+6,hy+26),(headx-3,hy+23),(headx-8,hy+17),(headx-10,hy+8)],'#1d2929')
    poly(d,[(headx-6,hy+4),(headx+4,hy+2),(headx+9,hy+5),(headx+9,hy+11),(headx+12,hy+15),(headx+8,hy+16),(headx+9,hy+21),(headx+5,hy+24),(headx-3,hy+21),(headx-6,hy+16)],'#c5a58a')
    poly(d,[(headx-6,hy+8),(headx-2,hy+8),(headx-1,hy+18),(headx+4,hy+23),(headx-3,hy+21),(headx-6,hy+17)],'#a38470')
    box(d,headx+4,hy+18,5,1,'#805f50');box(d,headx+5,hy+21,3,1,'#947865')
    # ear
    box(d,headx-5,hy+13,4,6,'#b28e76');box(d,headx-4,hy+14,2,3,'#856958')
    # textured black hair with swept fringe
    poly(d,[(headx-10,hy+8),(headx-11,hy+1),(headx-8,hy-3),(headx-2,hy-5),(headx+6,hy-4),(headx+10,hy),(headx+11,hy+7),(headx+6,hy+6),(headx+4,hy+4),(headx-1,hy+7),(headx-3,hy+12),(headx-8,hy+14)],'#202d2e')
    poly(d,[(headx-8,hy+1),(headx-4,hy-3),(headx+5,hy-2),(headx+8,hy+1),(headx+3,hy+1),(headx-3,hy+5)],'#394747')
    for j in range(3):line(d,[(headx-7+j*3,hy+1),(headx-3+j*3,hy-1)],'#4b5350')
    # glasses strongly visible: black gọng, reflection, temple to ear
    box(d,headx+2,hy+10,9,7,'#192527');box(d,headx+3,hy+11,7,5,'#9faea1');box(d,headx+4,hy+12,4,3,'#c5a78c');box(d,headx+7,hy+12,2,2,'#283435');line(d,[(headx-6,hy+12),(headx+2,hy+10)],'#1b292a',2);box(d,headx+11,hy+12,2,1,'#273336')
    # collar, shoulder strap and wear
    poly(d,[(headx-6,hy+23),(hx-7,hipy-43),(hx+2,hipy-38),(headx+3,hy+24)],'#3a4c3a')
    line(d,[(hx-9,hipy-38),(hx-3,hipy-27),(hx-1,hipy-12)],'#a39668',2);box(d,hx-2,hipy-24,4,4,'#a9ad8e')
    return im
sheet=Image.new('RGBA',(8*CELL,len(FRAMES)*CELL))
for row,(state,n) in enumerate(FRAMES.items()):
    for i in range(n):sheet.alpha_composite(frame(state,i,n),(i*CELL,row*CELL))
save(sheet,CHAR/'minh_atlas.png')
save(frame('idle',0,4),CHAR/'minh_preview.png')
# UI cover art uses the ACTUAL environment, not concept image; original screenshot-like composition
cover=Image.new('RGBA',(960,540));cover.alpha_composite(sky.crop((0,0,960,540)));cover.alpha_composite(far.crop((0,0,960,540)));cover.alpha_composite(near.crop((0,0,960,540)));cover.alpha_composite(im.crop((0,0,960,540)));cover.alpha_composite(frame('idle',0,4),(562,306));dark=Image.new('RGBA',cover.size);dd=ImageDraw.Draw(dark)
for xx in range(960):
    opacity=int(222*max(0,1-(xx/550))**0.73+10)
    dd.line((xx,0,xx,540),fill=(12,16,32,opacity))
cover.alpha_composite(dark);save(cover,UI/'menu_backdrop.png')
print('Generated original assets:', sum(1 for _ in (ROOT/'assets').rglob('*.png')))
