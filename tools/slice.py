"""Cut a parts sheet (transparent PNG) into its 4 largest pieces, ordered left to right.

usage: python3 -I slice.py sheet.png outdir prefix
writes outdir/prefix_head.webp, _torso.webp, _glove.webp, _shoe.webp
"""
import sys
from PIL import Image, ImageFilter

src, outdir, prefix = sys.argv[1], sys.argv[2], sys.argv[3]
img = Image.open(src).convert("RGBA")
alpha = img.split()[3]
small = alpha.resize((img.width // 4, img.height // 4))
mask = small.point(lambda v: 255 if v > 20 else 0).filter(ImageFilter.MaxFilter(5))
w, h = mask.size
px = mask.load()
seen = bytearray(w * h)
blobs = []
for y in range(h):
    for x in range(w):
        i = y * w + x
        if px[x, y] and not seen[i]:
            stack = [(x, y)]
            seen[i] = 1
            x0 = x1 = x
            y0 = y1 = y
            n = 0
            while stack:
                cx, cy = stack.pop()
                n += 1
                x0, x1, y0, y1 = min(x0, cx), max(x1, cx), min(y0, cy), max(y1, cy)
                for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                    if 0 <= nx < w and 0 <= ny < h:
                        j = ny * w + nx
                        if px[nx, ny] and not seen[j]:
                            seen[j] = 1
                            stack.append((nx, ny))
            blobs.append((n, x0, y0, x1, y1))
blobs.sort(reverse=True)
print("blobs:", [(b[0], b[1:]) for b in blobs[:8]])
parts = sorted(blobs[:4], key=lambda b: b[1])
names = ["head", "torso", "glove", "shoe"]
for name, (n, x0, y0, x1, y1) in zip(names, parts):
    box = (max(0, x0 * 4 - 6), max(0, y0 * 4 - 6), min(img.width, x1 * 4 + 10), min(img.height, y1 * 4 + 10))
    piece = img.crop(box)
    bb = piece.split()[3].point(lambda v: 255 if v > 10 else 0).getbbox()
    if bb:
        piece = piece.crop(bb)
    piece.thumbnail((420, 420))
    piece.save(f"{outdir}/{prefix}_{name}.webp", "WEBP", quality=88)
    print(name, piece.size)
