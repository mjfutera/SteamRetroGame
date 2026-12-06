"""Split a transparent sheet into parts by empty column gaps. usage: splitcols.py src outdir name1 name2 ..."""
import sys
from PIL import Image
src,out,names=sys.argv[1],sys.argv[2],sys.argv[3:]
im=Image.open(src).convert("RGBA");a=im.split()[3].point(lambda v:255 if v>40 else 0)
W,H=im.size;px=a.load()
cols=[any(px[x,y] for y in range(0,H,2)) for x in range(W)]
segs=[];x=0
while x<W:
    if cols[x]:
        s=x
        while x<W and cols[x]:x+=1
        segs.append((s,x))
    else:x+=1
# merge segments separated by small gaps (<25px)
m=[]
for s in segs:
    if m and s[0]-m[-1][1]<int(sys.argv[0:1] and 70):m[-1]=(m[-1][0],s[1])
    else:m.append(s)
m=[s for s in m if s[1]-s[0]>40]
print("segments",m)
for n,(s,e) in zip(names,m):
    c=im.crop((s,0,e,H));c=c.crop(c.split()[3].point(lambda v:255 if v>20 else 0).getbbox())
    c.thumbnail((512,512));c.save(f"{out}/{n}.webp","WEBP",quality=88);print(n,c.size)
