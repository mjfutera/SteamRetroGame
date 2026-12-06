"""Make near-white background transparent (flood fill from the border), split into left/right halves,
keep the largest blob in each half, crop, optionally mirror. usage: keyout.py src outdir"""
import sys
from collections import deque
from PIL import Image, ImageFilter, ImageOps
src, out = sys.argv[1], sys.argv[2]
names = (sys.argv[3], sys.argv[4]) if len(sys.argv) > 4 else ("rudy_daze", "kuba_daze")
mirror_right = (sys.argv[5] == "1") if len(sys.argv) > 5 else True
im = Image.open(src).convert("RGBA")
sm = im.resize((im.width // 2, im.height // 2))
w, h = sm.size
px = sm.load()
bg = bytearray(w * h)
q = deque([(x, y) for x in range(w) for y in (0, h - 1)] + [(x, y) for y in range(h) for x in (0, w - 1)])
def white(p): return p[0] > 225 and p[1] > 220 and p[2] > 210
while q:
    x, y = q.popleft(); i = y * w + x
    if bg[i] or not white(px[x, y]): continue
    bg[i] = 1
    for nx, ny in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
        if 0 <= nx < w and 0 <= ny < h and not bg[ny*w+nx]: q.append((nx, ny))
mask = Image.frombytes("L", (w, h), bytes(0 if b else 255 for b in bg))
mask = mask.filter(ImageFilter.MinFilter(3)).resize(im.size).filter(ImageFilter.GaussianBlur(1.2))
im.putalpha(mask)
def largest(region):
    a = region.split()[3].resize((region.width//4, region.height//4)).point(lambda v: 255 if v > 60 else 0)
    W, Hh = a.size; p = a.load(); seen = bytearray(W*Hh); best = None
    for y in range(Hh):
        for x in range(W):
            if p[x,y] and not seen[y*W+x]:
                st=[(x,y)]; seen[y*W+x]=1; n=0; x0=x1=x; y0=y1=y
                while st:
                    cx,cy=st.pop(); n+=1; x0,x1,y0,y1=min(x0,cx),max(x1,cx),min(y0,cy),max(y1,cy)
                    for nx,ny in ((cx+1,cy),(cx-1,cy),(cx,cy+1),(cx,cy-1)):
                        if 0<=nx<W and 0<=ny<Hh and p[nx,ny] and not seen[ny*W+nx]: seen[ny*W+nx]=1; st.append((nx,ny))
                if not best or n > best[0]: best=(n,x0,y0,x1,y1,x,y)
    _,x0,y0,x1,y1,sx,sy=best
    keep=Image.new("L",(W,Hh),0); kp=keep.load(); st=[(sx,sy)]; kp[sx,sy]=255
    while st:
        cx,cy=st.pop()
        for nx,ny in ((cx+1,cy),(cx-1,cy),(cx,cy+1),(cx,cy-1)):
            if 0<=nx<W and 0<=ny<Hh and p[nx,ny] and not kp[nx,ny]: kp[nx,ny]=255; st.append((nx,ny))
    keep=keep.filter(ImageFilter.MaxFilter(5)).resize(region.size)
    from PIL import ImageChops
    region=region.copy(); region.putalpha(ImageChops.multiply(region.split()[3],keep))
    return region.crop((max(0,x0*4-4),max(0,y0*4-4),min(region.width,x1*4+8),min(region.height,y1*4+8)))
mid = im.width // 2
left = largest(im.crop((0, 0, mid, im.height)))
right = largest(im.crop((mid, 0, im.width, im.height)))
if mirror_right: right = ImageOps.mirror(right)
for name, piece in ((names[0], left), (names[1], right)):
    piece.thumbnail((420, 420)); piece.save(f"{out}/{name}.webp", "WEBP", quality=88); print(name, piece.size)
