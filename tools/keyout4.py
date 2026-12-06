"""Key out a near-white background (flood fill from the border), then save the N largest pieces,
left to right, each masked to its own shape. usage: keyout4.py src outdir name1 name2 ..."""
import sys
from collections import deque
from PIL import Image, ImageFilter, ImageChops

src, out, names = sys.argv[1], sys.argv[2], sys.argv[3:]
im = Image.open(src).convert("RGBA")
sm = im.resize((im.width // 2, im.height // 2))
w, h = sm.size
px = sm.load()
bg = bytearray(w * h)
q = deque([(x, y) for x in range(w) for y in (0, h - 1)] + [(x, y) for y in range(h) for x in (0, w - 1)])
white = lambda p: p[0] > 225 and p[1] > 220 and p[2] > 210
while q:
    x, y = q.popleft()
    i = y * w + x
    if bg[i] or not white(px[x, y]):
        continue
    bg[i] = 1
    for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
        if 0 <= nx < w and 0 <= ny < h and not bg[ny * w + nx]:
            q.append((nx, ny))
mask = Image.frombytes("L", (w, h), bytes(0 if b else 255 for b in bg))
mask = mask.filter(ImageFilter.MinFilter(3)).resize(im.size).filter(ImageFilter.GaussianBlur(1.2))
im.putalpha(mask)

a = im.split()[3].resize((im.width // 4, im.height // 4)).point(lambda v: 255 if v > 60 else 0)
W, H = a.size
p = a.load()
lab = [0] * (W * H)
blobs = []
for y in range(H):
    for x in range(W):
        if p[x, y] and not lab[y * W + x]:
            idx = len(blobs) + 1
            st = [(x, y)]
            lab[y * W + x] = idx
            n = 0
            x0 = x1 = x
            y0 = y1 = y
            while st:
                cx, cy = st.pop()
                n += 1
                x0, x1, y0, y1 = min(x0, cx), max(x1, cx), min(y0, cy), max(y1, cy)
                for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                    if 0 <= nx < W and 0 <= ny < H and p[nx, ny] and not lab[ny * W + nx]:
                        lab[ny * W + nx] = idx
                        st.append((nx, ny))
            blobs.append((n, idx, x0, y0, x1, y1))
big = sorted(sorted(blobs, reverse=True)[: len(names)], key=lambda b: b[2])
print("pieces:", [(b[0], b[2:]) for b in big])
for name, (n, idx, x0, y0, x1, y1) in zip(names, big):
    keep = Image.frombytes("L", (W, H), bytes(255 if v == idx else 0 for v in lab))
    keep = keep.filter(ImageFilter.MaxFilter(5)).resize(im.size)
    piece = im.copy()
    piece.putalpha(ImageChops.multiply(piece.split()[3], keep))
    piece = piece.crop((max(0, x0 * 4 - 4), max(0, y0 * 4 - 4), min(im.width, x1 * 4 + 8), min(im.height, y1 * 4 + 8)))
    piece.thumbnail((420, 420))
    piece.save(f"{out}/{name}.webp", "WEBP", quality=88)
    print(name, piece.size)
