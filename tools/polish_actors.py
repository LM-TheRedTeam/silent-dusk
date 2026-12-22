"""Original pixel sprites, reusable poses and foreground cover; no borrowed game art."""
from PIL import Image, ImageDraw
from pathlib import Path
import math, random
ROOT=Path(__file__).resolve().parents[1]/'assets'
def box(d,x,y,w,h,c): d.rectangle((round(x),round(y),round(x+w-1),round(y+h-1)),fill=c)
def poly(d,p,c): d.polygon([(round(x),round(y)) for x,y in p],fill=c)
def line(d,p,c,w=1): d.line([(round(x),round(y)) for x,y in p],fill=c,width=w)
# Share the original adult silhouette and proportions, not the environment-generator side effects.
src=(Path(__file__).parent/'build_art.py').read_text()
code=src[src.index('CELL=128; FRAMES='):src.index('sheet=Image.new',src.index('CELL=128; FRAMES='))]
code=code.replace("'interact':4}", "'interact':4,'crouch_idle':4,'hurt':6,'punch':6,'push':6,'dodge':6}")
code=code.replace("crouch=state=='crouch'", "crouch=state in ('crouch','crouch_idle')")
code=code.replace("hx=62+(4 if run else 0)", "hx=62+(4 if run else 0)-(round(8*math.sin(math.pi*i/n)) if state=='hurt' else 0)")
code=code.replace("reach=state=='interact'", "reach=state in ('interact','hurt','punch','push','dodge')")
code=code.replace("(22 if reach else 0)", "(round(22*math.sin(math.pi*(i+1)/(n+1))) if reach else 0)")
code=code.replace("(23 if reach else 0)", "(round(23*math.sin(math.pi*(i+1)/(n+1))) if reach else 0)")
code=code.replace("    limb(d,shoulder,elbow,hand,", """    if state in ('punch','push','dodge'):
        progress=[0,0.25,1,0.78,0.35,0][i]
        if state=='dodge':
            shoulder=(hx-4,hipy-43); elbow=(hx-10,hipy-24); hand=(hx+5,hipy-38)
        else:
            hand=(hx+7+progress*(36 if state=='punch' else 29),hipy-40+4*progress)
            elbow=(hx-5+progress*21,hipy-30-progress*9)
            if state=='push':
                limb(d,(hx+9,hipy-42),(hx+13+progress*17,hipy-31),(hx+20+progress*23,hipy-38),'#4b6047','#344c3c','#778465',10,8)
    limb(d,shoulder,elbow,hand,""")
code=code.replace("    return im", """    # Clustered wear highlights: jacket stitching, pack seam, cuffs, scuffed leather.
    line(d,[(hx-19,hipy-40),(hx-20,hipy-29)],'#b2a17c')
    line(d,[(hx-12,hipy-46),(hx-8,hipy-44)],'#9aa482')
    line(d,[(hx+3,hipy-14),(hx+8,hipy-17)],'#87916b')
    box(d,hx+5,hipy-9,2,4,'#263b34')
    box(d,headx+3,hy+11,2,1,'#d4ddd2')
    return im""")
exec(code,globals())
sheet=Image.new('RGBA',(1024,128*len(FRAMES)))
for row,(state,n) in enumerate(FRAMES.items()):
    for i in range(n): sheet.alpha_composite(frame(state,i,n),(i*128,row*128))
sheet.save(ROOT/'characters/minh_combat.png',optimize=True)
# Infected: slouched adult former maintenance worker, frayed uniform, staggered gait.
def infected(state,i,n):
    im=Image.new('RGBA',(128,128)); d=ImageDraw.Draw(im); a=math.tau*i/n
    walking=state=='walk'; attack=state=='attack'
    reach=math.sin(math.pi*i/(n-1)) if attack else 0
    h=76+round(math.sin(a)* (2 if walking else 1)); x=60+round(6*reach)
    if state=='hurt': x-=round(10*math.sin(math.pi*i/(n-1)))
    for side in (-1,1):
        phase=a+(math.pi if side==-1 else 0)
        dx=round(math.sin(phase)*14) if walking else side*4
        lift=round(max(0,math.cos(phase))*6) if walking else 0
        foot=(x+dx,118-lift); knee=(x+dx*.65+3,h+20)
        limb(d,(x+side*3,h),knee,foot,'#676761' if side==1 else '#434b4b','#343e3e','#858479' if side==1 else '#626c67',12,9)
        fx,fy=foot; poly(d,[(fx-6,fy-5),(fx+5,fy-4),(fx+11,fy+1),(fx+11,fy+4),(fx-7,fy+4)],'#282e30');line(d,[(fx-5,fy+3),(fx+9,fy+3)],'#696a58')
    # Far sleeve, torso, layered creases, torn hem.
    limb(d,(x+4,h-43),(x+17,h-23),(x+29+14*reach,h-19-10*reach),'#7c897b','#46534d','#a2a392',10,7)
    poly(d,[(x-13,h-44),(x+5,h-50),(x+18,h-43),(x+17,h-20),(x+10,h+3),(x+1,h-1),(x-6,h+3),(x-15,h-2)],'#263c3b')
    poly(d,[(x-11,h-41),(x+4,h-47),(x+14,h-40),(x+13,h-20),(x+8,h-1),(x-11,h-3)],'#526b63')
    poly(d,[(x-10,h-40),(x-6,h-21),(x-11,h-7),(x-3,h-4),(x+2,h-25),(x-1,h-44)],'#758477')
    for yy in (-36,-25,-14): line(d,[(x-8,h+yy),(x+2,h+yy+4),(x+8,h+yy+1)],'#394f4b',2)
    box(d,x+3,h-31,8,7,'#65786e'); line(d,[(x+4,h-31),(x+11,h-31)],'#a1a08e')
    poly(d,[(x+1,h-7),(x+8,h-4),(x+10,h+1),(x+6,h-1),(x+3,h+3)],'#302e2b')
    # Near arm changes silhouette during windup and lunging.
    k=round(22*reach); hand=(x+22+k,h-11-round(15*reach))
    limb(d,(x+4,h-39),(x+13+round(k*.4),h-24),hand,'#849084','#4c5d56','#acac96',11,7)
    fx,fy=hand;poly(d,[(fx-4,fy-4),(fx+3,fy-5),(fx+9,fy-1),(fx+9,fy+2),(fx+5,fy+2),(fx+6,fy+5),(fx,fy+4),(fx-4,fy+1)],'#aea28b')
    line(d,[(fx+2,fy),(fx+7,fy+1)],'#6e6e60')
    # Adult head and neck: uneven cropped hair, hollow eye, shadowed lower jaw.
    xx=x+12; yy=h-61+round(3*reach)
    poly(d,[(xx-7,yy+13),(xx-6,yy+24),(xx+4,yy+26),(xx+7,yy+16)],'#686d61')
    poly(d,[(xx-8,yy-5),(xx+5,yy-6),(xx+11,yy),(xx+11,yy+8),(xx+15,yy+12),(xx+10,yy+14),(xx+10,yy+20),(xx+3,yy+23),(xx-8,yy+15)],'#35413c')
    poly(d,[(xx-6,yy-2),(xx+4,yy-3),(xx+9,yy+2),(xx+9,yy+8),(xx+12,yy+12),(xx+8,yy+14),(xx+8,yy+19),(xx+3,yy+21),(xx-6,yy+14)],'#aaa68f')
    poly(d,[(xx-6,yy+2),(xx-1,yy+4),(xx+1,yy+13),(xx+6,yy+19),(xx+3,yy+21),(xx-6,yy+14)],'#747e70')
    poly(d,[(xx-9,yy+2),(xx-10,yy-4),(xx-4,yy-8),(xx+5,yy-7),(xx+10,yy-1),(xx+7,yy+2),(xx+1,yy),(xx-3,yy+5)],'#293535')
    line(d,[(xx-7,yy-4),(xx-2,yy-5),(xx+4,yy-4)],'#56605a')
    box(d,xx+3,yy+7,6,3,'#414943');box(d,xx+6,yy+8,2,1,'#c1bca4');box(d,xx+4,yy+16,5,2,'#514e46')
    return im
sheet=Image.new('RGBA',(1024,640))
for row,(state,n) in enumerate([('walk',8),('idle',4),('attack',6),('hurt',4),('fall',8)]):
    for i in range(n):
        pose=infected(state,i,n)
        if state=='fall':
            # Authored pose tilted back in stages then grounded; final frame persists.
            angle=[0,13,26,43,60,77,90,90][i]
            pose=pose.rotate(angle,resample=Image.Resampling.NEAREST,expand=True)
            bounds=pose.getbbox();pose=pose.crop(bounds)
            cell=Image.new('RGBA',(128,128))
            cell.alpha_composite(pose,((128-pose.width)//2,122-pose.height))
            pose=cell
        sheet.alpha_composite(pose,(i*128,row*128))
sheet.save(ROOT/'characters/walker_combat.png',optimize=True)
# Foreground housekeeping handcart: real sight occluder; low enough to see over standing.
im=Image.new('RGBA',(100,94));d=ImageDraw.Draw(im);r=random.Random(2032)
for x in (13,75):
    d.ellipse((x,81,x+16,93),fill='#222b2b');d.ellipse((x+4,83,x+12,90),fill='#6f7770')
box(d,8,8,7,77,'#4d5b54');box(d,10,7,77,4,'#a59d83')
poly(d,[(12,15),(87,15),(79,78),(20,78)],'#303e38')
poly(d,[(15,18),(83,18),(76,74),(23,74)],'#68746a')
for y in range(22,74,9):
    line(d,[(20,y),(80,y)],'#899184',2);line(d,[(22,y+3),(78,y+3)],'#414c47',2)
for _ in range(155):
    x=r.randrange(25,74);y=r.randrange(23,73);box(d,x,y,r.randrange(1,4),1,r.choice(['#68746a','#56635b','#9a9b83']))
box(d,14,76,69,5,'#3e4a42');box(d,17,76,65,1,'#9a9b83')
# folded, dirty laundry just beneath the lip.
poly(d,[(14,16),(23,3),(49,4),(57,11),(75,6),(84,16)],'#8e8371')
line(d,[(23,7),(40,8),(52,15)],'#b9aa8d',2);line(d,[(61,14),(75,10),(80,15)],'#675f55',2)
im.save(ROOT/'environment/lodging_cart.png',optimize=True)
shadow=Image.new('RGBA',(80,24))
for y in range(24):
    for x in range(80):
        f=((x-39.5)/39.5)**2+((y-11.5)/11.5)**2
        if f<1: shadow.putpixel((x,y),(15,22,22,int(115*(1-f)**2)))
shadow.save(ROOT/'lighting/contact_shadow.png')

# Original faster infected: stronger stride, forward head and distinct workwear.
def runner_pose(state,i,n):
    im=Image.new('RGBA',(128,128)); d=ImageDraw.Draw(im); a=math.tau*i/n
    walking=state=='walk'; attack=state=='attack'
    reach=math.sin(math.pi*i/(n-1)) if attack else 0
    h=78+round(math.sin(a)* (2 if walking else 1)); x=57+round(6*reach)
    if state=='hurt': x-=round(10*math.sin(math.pi*i/(n-1)))
    for side in (-1,1):
        phase=a+(math.pi if side==-1 else 0)
        dx=round(math.sin(phase)*23) if walking else side*4
        lift=round(max(0,math.cos(phase))*10) if walking else 0
        foot=(x+dx,118-lift); knee=(x+dx*.65+3,h+20)
        limb(d,(x+side*3,h),knee,foot,'#485765' if side==1 else '#303943','#343e3e','#6a7880' if side==1 else '#53626b',12,9)
        fx,fy=foot; poly(d,[(fx-6,fy-5),(fx+5,fy-4),(fx+11,fy+1),(fx+11,fy+4),(fx-7,fy+4)],'#282e30');line(d,[(fx-5,fy+3),(fx+9,fy+3)],'#696a58')
    # Far sleeve, torso, layered creases, torn hem.
    limb(d,(x+4,h-43),(x+17,h-23),(x+29+14*reach,h-19-10*reach),'#9c7755','#534139','#b29972',10,7)
    poly(d,[(x-13,h-44),(x+5,h-50),(x+18,h-43),(x+17,h-20),(x+10,h+3),(x+1,h-1),(x-6,h+3),(x-15,h-2)],'#403127')
    poly(d,[(x-11,h-41),(x+4,h-47),(x+14,h-40),(x+13,h-20),(x+8,h-1),(x-11,h-3)],'#936d49')
    poly(d,[(x-10,h-40),(x-6,h-21),(x-11,h-7),(x-3,h-4),(x+2,h-25),(x-1,h-44)],'#b19462')
    for yy in (-36,-25,-14): line(d,[(x-8,h+yy),(x+2,h+yy+4),(x+8,h+yy+1)],'#624a35',2)
    box(d,x+3,h-31,8,7,'#997f57'); line(d,[(x+4,h-31),(x+11,h-31)],'#c3ab80')
    poly(d,[(x+1,h-7),(x+8,h-4),(x+10,h+1),(x+6,h-1),(x+3,h+3)],'#302e2b')
    # Near arm changes silhouette during windup and lunging.
    k=round(22*reach); hand=(x+30+k,h-11-round(15*reach))
    limb(d,(x+4,h-39),(x+13+round(k*.4),h-24),hand,'#a28661','#624d3a','#c4ac8a',11,7)
    fx,fy=hand;poly(d,[(fx-4,fy-4),(fx+3,fy-5),(fx+9,fy-1),(fx+9,fy+2),(fx+5,fy+2),(fx+6,fy+5),(fx,fy+4),(fx-4,fy+1)],'#aea28b')
    line(d,[(fx+2,fy),(fx+7,fy+1)],'#6e6e60')
    # Adult head and neck: uneven cropped hair, hollow eye, shadowed lower jaw.
    xx=x+20; yy=h-55+round(3*reach)
    poly(d,[(xx-7,yy+13),(xx-6,yy+24),(xx+4,yy+26),(xx+7,yy+16)],'#686d61')
    poly(d,[(xx-8,yy-5),(xx+5,yy-6),(xx+11,yy),(xx+11,yy+8),(xx+15,yy+12),(xx+10,yy+14),(xx+10,yy+20),(xx+3,yy+23),(xx-8,yy+15)],'#35413c')
    poly(d,[(xx-6,yy-2),(xx+4,yy-3),(xx+9,yy+2),(xx+9,yy+8),(xx+12,yy+12),(xx+8,yy+14),(xx+8,yy+19),(xx+3,yy+21),(xx-6,yy+14)],'#aaa68f')
    poly(d,[(xx-6,yy+2),(xx-1,yy+4),(xx+1,yy+13),(xx+6,yy+19),(xx+3,yy+21),(xx-6,yy+14)],'#747e70')
    poly(d,[(xx-9,yy+2),(xx-10,yy-4),(xx-4,yy-8),(xx+5,yy-7),(xx+10,yy-1),(xx+7,yy+2),(xx+1,yy),(xx-3,yy+5)],'#293535')
    line(d,[(xx-7,yy-4),(xx-2,yy-5),(xx+4,yy-4)],'#56605a')
    box(d,xx+3,yy+7,6,3,'#414943');box(d,xx+6,yy+8,2,1,'#c1bca4');box(d,xx+4,yy+16,5,2,'#514e46')
    return im
sheet=Image.new('RGBA',(1024,640))
for row,(state,n) in enumerate([('walk',8),('idle',4),('attack',6),('hurt',4),('fall',8)]):
    for i in range(n):
        pose=runner_pose(state,i,n)
        if state=='fall':
            # Authored pose tilted back in stages then grounded; final frame persists.
            angle=[0,13,26,43,60,77,90,90][i]
            pose=pose.rotate(angle,resample=Image.Resampling.NEAREST,expand=True)
            bounds=pose.getbbox();pose=pose.crop(bounds)
            cell=Image.new('RGBA',(128,128))
            cell.alpha_composite(pose,((128-pose.width)//2,122-pose.height))
            pose=cell
        sheet.alpha_composite(pose,(i*128,row*128))
sheet.save(ROOT/'characters/runner_combat.png',optimize=True)
