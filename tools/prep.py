import sys
from PIL import Image
dl, out = sys.argv[1], sys.argv[2]
h = Image.open(f"{dl}/hoop.png").convert("RGBA")
a = h.split()[3]
print("alpha extrema", a.getextrema())
bbox = a.point(lambda v: 255 if v > 10 else 0).getbbox()
print("bbox", bbox)
h = h.crop(bbox)
h.thumbnail((360, 520))
h.save(f"{out}/hoop.webp", "WEBP", quality=85)
print("hoop", h.size)
b = Image.open(f"{dl}/bg.png").convert("RGB")
b = b.resize((1280, 720))
b.save(f"{out}/bg.webp", "WEBP", quality=80)
