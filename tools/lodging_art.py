"""Original pixel environment and actor assets for An Bình. Native 1:1 viewport."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import random, math
ROOT=Path(__file__).resolve().parents[1]/'assets'
R=random.Random(14032); G=428; H=540
F='/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf'
def rect(d,x,y,w,h,c): d.rectangle((int(x),int(y),int(x+w-1),int(y+h-1)),fill=c)
def line(d,p,c,w=1):d.line(p,fill=c,width=w)
def label(d,x,y,t,n=12,c='#eee2b8'):
 f=ImageFont.truetype(F,n); m=Image.new('1',(max(1,len(t)*n),n*3)); md=ImageDraw.Draw(m); md.text((m.width//2,m.height//2),t,font=f,fill=1,anchor='mm');m=m.crop(m.getbbox());d.bitmap((x-m.width//2,y-m.height//2),m,fill=c)
def base(w,tone):
 im=Image.new('RGBA',(w,H),'#172a30');d=ImageDraw.Draw(im)
 for y in range(38,G):
  k=(G-y)/390; c=tuple(int(v*(.81+.19*k)) for v in tone)
  rect(d,20,y,w-40,1,c)
 rect(d,20,300,w-40,5,'#9b9180');rect(d,20,305,w-40,118,'#45635d');rect(d,20,409,w-40,19,'#2e4846')
 for i in range(w*4):
  x=R.randrange(25,w-25);y=R.randrange(40,425);col=R.choice(['#7e8073','#686e65','#829085'] if y<300 else ['#3e5654','#617568','#354f4d']);rect(d,x,y,R.randint(1,3),1,col)
 for x in range(0,w,155):
  for i in range(R.randint(2,6)):
   a=x+R.randint(0,90);b=R.randint(42,175);line(d,[(a,b),(a+R.randint(-3,3),b+R.randint(3,27))],'#596b62')
 rect(d,20,33,w-40,9,'#394748');rect(d,20,42,w-40,3,'#a9967d')
 rect(d,0,G,w,H-G,'#434d48')
 for y in range(G,H,14):line(d,[(0,y),(w,y)],'#263b3a')
 for x in range(-120,w,48):line(d,[(x,G),(x+45,H)],'#263b3a')
 for i in range(w):
  x=R.randrange(w);y=R.randrange(G,H);rect(d,x,y,R.randint(1,5),1,R.choice(['#53605a','#383f3e','#7a7162']))
 return im,d
def door(d,x,n,wood='#766653',h=178):
 y=G-h;rect(d,x-9,y-9,105,h+9,'#33403d');rect(d,x-4,y-4,95,h+4,'#aa9875');rect(d,x,y,87,h,wood)
 for j in range(3):
  yy=y+8+j*52;rect(d,x+8,yy,71,43,'#4f4c44');rect(d,x+10,yy+2,67,38,'#82735e');rect(d,x+13,yy+5,2,30,'#9d8c71')
 for i in range(130):
  xx=x+R.randrange(87);yy=y+R.randrange(h);rect(d,xx,yy,1,R.randrange(1,5),'#655a4c')
 rect(d,x+68,y+92,8,5,'#c5ac76');rect(d,x+72,y+97,3,6,'#9a8c63');rect(d,x+26,y-25,35,16,'#294943');label(d,x+43,y-17,n,10)
def barred(d,x,y,w=115,h=145):
 rect(d,x-6,y-6,w+12,h+12,'#3d4c49');rect(d,x,y,w,h,'#c68561')
 for k in range(h):rect(d,x,y+k,w,1,(min(255,147+k//2),min(255,98+k//3),min(255,96+k//5)))
 for j in range(0,w,13):rect(d,x+j,y,3,h,'#57636a')
 for j in [0,h//2,h-3]:rect(d,x,y+j,w,3,'#777c65')
 rect(d,x-9,y+h,w+18,6,'#9d8c72')
def lightpipe(d,x,w=116):
 rect(d,x,80,w,7,'#334748');rect(d,x+6,82,w-12,3,'#c0bba0')
 line(d,[(x+w,83),(x+w+38,83),(x+w+38,45)],'#485357',2)
def paper(d,x,y,w=28,h=20):
 rect(d,x,y,w,h,'#b8b29a');rect(d,x+2,y+2,w-4,2,'#96735a')
 for j in range(y+6,y+h-2,3):line(d,[(x+3,j),(x+w-4,j)],'#7f8172')
def stool(d,x,y,c='#974f4f'):
 rect(d,x,y-27,30,7,c);rect(d,x+4,y-20,4,20,'#724b46');rect(d,x+24,y-20,4,20,'#724b46');rect(d,x+4,y-7,24,3,'#744f4b')
def bed(d,x):
 rect(d,x,G-55,237,39,'#675744');rect(d,x-4,G-64,245,18,'#cfbfa0');rect(d,x+6,G-62,65,15,'#c9c0aa');rect(d,x+73,G-61,161,29,'#637c78')
 for q in range(85,237,20):line(d,[(x+q,G-60),(x+q+5,G-36)],'#8d9989')
 rect(d,x+6,G-16,8,16,'#443d31');rect(d,x+219,G-16,8,16,'#443d31')
def save(im,n): im.save(ROOT/'environment'/n,optimize=True)
# corridor with three real doorways, one inaccessible shutter, open window.
im,d=base(1600,(113,121,105))
for x,n in [(116,'02'),(555,'04'),(1380,'LỄ TÂN')]:door(d,x,n)
barred(d,320,142,150,142);barred(d,1060,120,175,172)
for x in [100,600,1110,1430]:lightpipe(d,x,104)
rect(d,775,246,118,182,'#4c5047');rect(d,780,252,108,176,'#6f7463')
for i in range(257,428,10):line(d,[(782,i),(885,i)],'#858675')
rect(d,804,339,66,16,'#364542');label(d,837,347,'KHO',11)
# buckets, flip flops, mop, wet trail, plant
rect(d,280,401,26,26,'#8d8570');rect(d,284,403,18,4,'#c0b797');line(d,[(288,406),(275,332)],'#7e765e',3)
for x in [500,530,1310]:rect(d,x,418,15,6,'#645951');rect(d,x+3,417,7,2,'#aaa088')
for i in range(150):x=R.randrange(940,1320);y=R.randrange(434,473);rect(d,x,y,R.randrange(2,10),1,'#4d6460')
save(im,'lodging_corridor.png')
# room 04
im,d=base(960,(125,116,99));door(d,78,'RA');barred(d,376,108,185,159);lightpipe(d,392)
bed(d,288);rect(d,643,307,138,12,'#8b7964');rect(d,650,319,6,109,'#5b5549');rect(d,768,319,6,109,'#5b5549')
rect(d,660,294,27,13,'#aeb9a3');rect(d,664,296,19,9,'#e5d9bd');rect(d,669,297,3,7,'#ad5d50');rect(d,666,300,10,2,'#ad5d50')
rect(d,735,289,20,18,'#455b59');rect(d,737,290,16,3,'#8f9887')
stool(d,814,428);rect(d,228,394,31,29,'#746b54');rect(d,230,395,27,4,'#a6a08a')
save(im,'lodging_room04.png')
# reception (room to left, street exit right)
im,d=base(1280,(128,117,99));door(d,115,'HÀNH LANG');door(d,1090,'LỐI RA');barred(d,776,113,175,150);lightpipe(d,590)
rect(d,400,274,320,14,'#a88b67');rect(d,409,288,302,140,'#78634e')
for x in range(417,710,31):rect(d,x,298,26,121,'#92785d');rect(d,x+2,302,2,115,'#b09676')
rect(d,478,205,164,35,'#49362f');label(d,560,222,'NHÀ TRỌ AN BÌNH',14)
rect(d,458,254,66,20,'#42534a');paper(d,472,250,48,24);paper(d,588,255,26,18)
rect(d,650,238,28,34,'#802f28');rect(d,655,234,16,6,'#727b62')
rect(d,812,350,147,10,'#9e825c');rect(d,821,360,6,68,'#665747');rect(d,946,360,6,68,'#665747')
d.ellipse((852,313,925,352),fill='#999a82',outline='#555c51',width=2)
for x in range(860,922,6):line(d,[(x,323),(x,346)],'#707b65')
d.arc((868,306,908,330),180,360,fill='#d2bfa0',width=2)
stool(d,783,428);stool(d,960,428)
rect(d,328,134,67,100,'#a6a38b');rect(d,328,134,67,18,'#87574d');label(d,361,143,'2032',13);label(d,361,164,'THÁNG 8',9)
for y in range(180,229,8):
 for x in range(337,387,8):rect(d,x,y,3,2,'#797c69')
save(im,'lodging_reception.png')
# Adult infected original hand-drawn sprite, bent posture, wrinkled work shirt.
def limb(d,a,b,c,width,col,shade):
 line(d,[a,b,c],'#1a2728',width+3);line(d,[a,b,c],col,width);line(d,[(a[0]-2,a[1]),(b[0]-2,b[1]),(c[0]-2,c[1])],shade,2)
sheet=Image.new('RGBA',(1024,128))
for i in range(8):
 f=Image.new('RGBA',(128,128));d=ImageDraw.Draw(f);a=i*math.tau/8;h=70+int(math.sin(a)*2)
 limb(d,(58,h),(51+int(10*math.sin(a)),96),(54+int(14*math.sin(a)),119),11,'#4e5352','#777870')
 limb(d,(65,h),(68-int(9*math.sin(a)),96),(67-int(14*math.sin(a)),119),11,'#777971','#959489')
 rect(d,49+int(14*math.sin(a)),117,17,5,'#313739');rect(d,62-int(14*math.sin(a)),117,17,5,'#333a38')
 d.polygon([(51,h-45),(75,h-44),(80,h-22),(70,h+4),(49,h)],fill='#4b665f',outline='#253938')
 line(d,[(55,h-41),(53,h-13),(57,h)],'#84938a',3);line(d,[(69,h-41),(71,h-10)],'#37534f',2)
 limb(d,(70,h-38),(81,h-24),(91,h-21+int(4*math.sin(a))),8,'#78887e','#a6a89a')
 rect(d,88,h-25+int(4*math.sin(a)),9,10,'#a0957d')
 d.polygon([(67,h-62),(82,h-61),(87,h-52),(89,h-48),(84,h-45),(83,h-38),(69,h-40),(64,h-52)],fill='#a39a83',outline='#33433d')
 rect(d,66,h-65,17,7,'#303b3a');rect(d,80,h-54,5,2,'#353936');rect(d,79,h-45,5,1,'#554f49')
 sheet.alpha_composite(f,(i*128,0))
sheet.save(ROOT/'characters'/'walker_atlas.png',optimize=True)
# Wake poses: same adult dimensions and olive jacket, silhouette transitions from lying to seated then standing.
wake=Image.new('RGBA',(768,128));old=Image.open(ROOT/'characters'/'minh_atlas.png').convert('RGBA')
for i in range(6):
 f=Image.new('RGBA',(128,128));d=ImageDraw.Draw(f)
 if i==5:f=old.crop((0,0,128,128))
 else:
  poses=[((24,50),(49,58),(73,61),(99,61),(115,61)),((29,35),(48,51),(68,63),(95,65),(112,75)),((42,28),(57,49),(63,72),(83,91),(86,113)),((46,32),(58,56),(67,80),(68,103),(55,121)),((57,18),(59,42),(62,72),(65,96),(64,121))]
  head,shoulder,hip,knee,foot=poses[i]
  limb(d,hip,knee,foot,13,'#445054','#697778');rect(d,foot[0]-5,foot[1]-1,17,5,'#263232')
  line(d,[shoulder,hip],'#263938',21);line(d,[shoulder,hip],'#657553',17);line(d,[(shoulder[0]-5,shoulder[1]),(hip[0]-5,hip[1])],'#889370',3)
  limb(d,shoulder,(shoulder[0]+13,shoulder[1]+12),(hip[0]+8,hip[1]-1),8,'#607358','#9ba18a')
  x,y=head;rect(d,x-9,y-10,19,20,'#273638');rect(d,x-6,y-4,15,16,'#bb9d82');rect(d,x-9,y-10,19,7,'#263235');rect(d,x+5,y-1,7,5,'#233030');rect(d,x+6,y,5,3,'#a9b9a8')
 wake.alpha_composite(f,(i*128,0))
wake.save(ROOT/'characters'/'minh_wake.png',optimize=True)
print('Lodging art ready')
