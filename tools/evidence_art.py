"""Original small pixel props, native game density. Independent transparent layers."""
from pathlib import Path
from PIL import Image, ImageDraw
root=Path(__file__).resolve().parents[1]/"assets/environment"
def paper(d,x,y,w,h,kind="receipt"):
    d.polygon([(x,y+2),(x+w-4,y),(x+w,y+h-3),(x+3,y+h)],fill="#b9a98a",outline="#574d40")
    d.line((x+3,y+3,x+w-5,y+2), fill="#e4d7b5",width=2)
    for i in range(y+7,y+h-3,4):
        d.line((x+4,i,x+w-6-(i%3)*2,i),fill="#777367")
    if kind=="news":
        d.rectangle((x+4,y+4,x+w-5,y+7),fill="#79534b")
        d.rectangle((x+5,y+10,x+13,y+17),fill="#657574")
        d.line((x+w//2,y+9,x+w//2,y+h-4),fill="#96886e")
    if kind=="notice":
        d.line((x+3,y+5,x+w-4,y+5),fill="#a64d41",width=3)
        d.rectangle((x-1,y+1,x+3,y+5),fill="#aa9c77")
        d.rectangle((x+w-4,y+1,x+w,y+5),fill="#aa9c77")
room=Image.new("RGBA",(1280,540));d=ImageDraw.Draw(room)
# Medicine beside pillow, water on the floor by bed.
for x,y in [(391,361),(408,362)]:
    d.rounded_rectangle((x,y,x+14,y+9),radius=1,fill="#abb9af",outline="#526767")
    for a in (x+4,x+10):
        for b in (y+3,y+6):d.point((a,b),fill="#f5e9ce")
d.rounded_rectangle((551,403,559,425),radius=2,fill="#789c9e",outline="#344d50")
d.rectangle((552,411,558,418),fill="#a6c5c0");d.rectangle((553,399,557,403),fill="#6486a4")
# Open worn day bag by wardrobe, with receipt.
d.rounded_rectangle((610,402,651,426),radius=4,fill="#4c5247",outline="#252f2c",width=2)
d.arc((621,389,639,409),180,360,fill="#777b60",width=3)
d.line((615,410,646,410),fill="#81806a",width=2);paper(d,628,398,24,18)
# Repair ticket on suitcase, delivery copy on table.
paper(d,815,380,30,17);paper(d,1040,338,25,14)
room.save(root/"evidence_room.png",optimize=True)
street=Image.new("RGBA",(3520,540));d=ImageDraw.Draw(street)
paper(d,84,401,36,25,"news");paper(d,726,403,32,22,"news")
paper(d,1163,332,34,46,"notice");paper(d,2035,326,35,40,"notice")
street.save(root/"evidence_street.png",optimize=True)
