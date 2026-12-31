import zipfile
from pathlib import Path

from PIL import Image

SRC = Path(r"C:\Users\71872\Documents\deepseek-harness\default-workspace\gpt-yueyi\docs\styles")
files = sorted(SRC.glob("*.png"))
print("images", len(files))

cols, rows = 4, 4
tw, th = 420, 560
gap = 14
W = cols * tw + (cols + 1) * gap
H = rows * th + (rows + 1) * gap

sheet = Image.new("RGB", (W, H), (18, 18, 18))
for i, f in enumerate(files[:16]):
    im = Image.open(f).convert("RGB").resize((tw, th), Image.LANCZOS)
    c, r = i % cols, i // cols
    x = gap + c * (tw + gap)
    y = gap + r * (th + gap)
    sheet.paste(im, (x, y))

out = SRC / "00-contact-sheet.png"
sheet.save(out, "PNG")
print("sheet", out, out.stat().st_size)

zpath = Path(r"C:\Users\71872\Documents\deepseek-harness\default-workspace\gpt-yueyi\docs\web-styles-14.zip")
with zipfile.ZipFile(zpath, "w", zipfile.ZIP_DEFLATED) as z:
    for f in files:
        z.write(f, f.name)
    z.write(out, out.name)
print("zip", zpath, zpath.stat().st_size)
