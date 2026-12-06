import sys
from collections import deque
from PIL import Image, ImageFilter
src,out=sys.argv[1],sys.argv[2]
im=Image.open(src).convert("RGBA");sm=im.resize((im.width//2,im.height//2));w,h=sm.size;px=sm.load()
bg=bytearray(w*h);q=deque([(x,y) for x in range(w) for y in (0,h-1)]+[(x,y) for y in range(h) for x in (0,w-1)])
white=lambda p:p[0]>222 and p[1]>222 and p[2]>215
while q:
    x,y=q.popleft();i=y*w+x
    if bg[i] or not white(px[x,y]):continue
    bg[i]=1
    for nx,ny in((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
        if 0<=nx<w and 0<=ny<h and not bg[ny*w+nx]:q.append((nx,ny))
m=Image.frombytes("L",(w,h),bytes(0 if b else 255 for b in bg)).filter(ImageFilter.MinFilter(3)).resize(im.size).filter(ImageFilter.GaussianBlur(1.2))
im.putalpha(m)
names=["koszykowka","siatkowka","plywanie","wyscigowka","wspinaczka","boks","chowany"]
xs=[(60,300),(340,560),(600,840),(880,1115),(1165,1370),(1420,1650),(1690,1935)]
for n,(a,b) in zip(names,xs):
    c=im.crop((int(a*1.36),int(440*1.36),int(b*1.36),int(680*1.36)));bb=c.split()[3].point(lambda v:255 if v>20 else 0).getbbox();c=c.crop(bb)
    c.thumbnail((256,256));c.save(f"{out}/{n}.webp","WEBP",quality=86);print(n,c.size)
