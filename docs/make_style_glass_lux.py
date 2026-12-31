import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

random.seed(11)
W, H = 1000, 1500

FB = r"C:\Windows\Fonts\msyhbd.ttc"
FR = r"C:\Windows\Fonts\msyh.ttc"
FM = r"C:\Windows\Fonts\consola.ttf"


def font(size, bold=True, mono=False):
    p = FM if mono else (FB if bold else FR)
    try:
        return ImageFont.truetype(p, size)
    except Exception:
        return ImageFont.truetype(FR, size)


def hx(c):
    c = c.lstrip("#")
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


# ---------------------------------------------------------------- background
img = Image.new("RGB", (W, H), hx("#07090C"))
d = ImageDraw.Draw(img)
for y in range(H):
    d.line([(0, y), (W, y)], fill=lerp(hx("#07090C"), hx("#121A1E"), y / H))

glow = Image.new("RGB", (W, H), (0, 0, 0))
gd = ImageDraw.Draw(glow)
gd.ellipse([-260, -320, 520, 420], fill=hx("#3A2E12"))     # warm gold top-left
gd.ellipse([560, 120, 1240, 760], fill=hx("#0E3B3F"))      # teal right
gd.ellipse([-200, 980, 560, 1620], fill=hx("#241A45"))     # violet bottom
glow = glow.filter(ImageFilter.GaussianBlur(160))
img = Image.blend(img, glow, 0.75)

# fine grain
noise = Image.effect_noise((W, H), 12).convert("L")
img = Image.composite(img, Image.new("RGB", (W, H), (4, 6, 8)),
                      noise.point(lambda v: 255 if v > 110 else 226))

GOLD = hx("#C7A05B")
GOLD_LIGHT = hx("#E3C489")
INK = hx("#F4EEE1")
SUB = hx("#9AA3A2")


def glass(box, radius=30, blur=34, alpha=26, border=48):
    """Frosted panel: blur the region behind, then tint + edge light."""
    x1, y1, x2, y2 = box
    region = img.crop(box).filter(ImageFilter.GaussianBlur(blur))
    region = Image.blend(region, Image.new("RGB", region.size, (255, 255, 255)), 0.06)
    mask = Image.new("L", region.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, region.size[0] - 1, region.size[1] - 1],
                                           radius, fill=255)
    img.paste(region, (x1, y1), mask)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    ld.rounded_rectangle(box, radius, fill=(255, 255, 255, alpha))
    ld.rounded_rectangle(box, radius, outline=(255, 255, 255, border), width=1)
    global img2
    img2 = Image.alpha_composite(img.convert("RGBA"), layer).convert("RGB")
    img.paste(img2)


draw = ImageDraw.Draw(img)

# ---------------------------------------------------------------- header
draw.text((64, 56), "粤遗", font=font(64), fill=INK)
draw.text((66, 148), "黑曜 · 玻璃 · 轻拟", font=font(30, False), fill=GOLD_LIGHT)
draw.text((66, 194), "OBSIDIAN / FROSTED GLASS / SOFT EMBOSS",
          font=font(17, False, True), fill=SUB)

# gold hairline
draw.line([(64, 236), (W - 64, 236)], fill=(70, 58, 34), width=1)
draw.line([(64, 237), (W - 64, 237)], fill=GOLD, width=1)

# ---------------------------------------------------------------- hero glass card
hero = (64, 276, W - 64, 700)
glass(hero, radius=34, blur=40, alpha=24, border=52)
draw = ImageDraw.Draw(img)
# gold inner frame
draw.rounded_rectangle([88, 300, W - 88, 676], 26, outline=(120, 96, 50), width=1)
draw.text((116, 324), "广彩瓷烧制技艺", font=font(32), fill=INK)
draw.text((116, 372), "十五分钟，先玩一次；喜欢，再造一件。", font=font(17, False), fill=SUB)

# neumorphic pill on glass
pill = (116, 438, 396, 502)
draw.rounded_rectangle(pill, 32, fill=(255, 255, 255, 20), outline=(255, 255, 255, 46), width=1)
draw.arc([116, 438, 396, 502], 180, 360, fill=(255, 255, 255), width=1)  # top highlight
draw.text((148, 454), "开始体验  ›", font=font(21), fill=GOLD_LIGHT)

# gold data chip
draw.rounded_rectangle([432, 438, W - 116, 566], 20, fill=(10, 12, 12),
                       outline=(96, 78, 40), width=1)
draw.text((460, 456), "在册非遗", font=font(15, False), fill=SUB)
draw.text((460, 480), "128", font=font(46), fill=GOLD_LIGHT)
draw.text((560, 508), "项 · 21 地市", font=font(14, False), fill=SUB)

# ---------------------------------------------------------------- three glass tiles
tiles = [
    ("玻璃拟态", "模糊背景\n透出底层光晕", "#0E3B3F"),
    ("新轻拟", "内高光\n外柔影", "#3A2E12"),
    ("暗黑奢华", "金线\n黑曜底", "#241A45"),
]
for i, (title, desc, tint) in enumerate(tiles):
    x = 64 + i * 296
    box = (x, 748, x + 272, 986)
    # tinted glass
    region = img.crop(box).filter(ImageFilter.GaussianBlur(30))
    region = Image.blend(region, Image.new("RGB", region.size, hx(tint)), 0.25)
    mask = Image.new("L", region.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, region.size[0] - 1, region.size[1] - 1], 24, fill=255)
    img.paste(region, (x, 748), mask)
    lay = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).rounded_rectangle(box, 24, fill=(255, 255, 255, 18),
                                          outline=(255, 255, 255, 40), width=1)
    img = Image.alpha_composite(img.convert("RGBA"), lay).convert("RGB")
    draw = ImageDraw.Draw(img)
    draw.text((x + 24, 774), title, font=font(22), fill=INK)
    draw.multiline_text((x + 24, 816), desc, font=font(15, False), fill=SUB, spacing=8)
    draw.line([(x + 24, 920), (x + 120, 920)], fill=GOLD, width=2)

# ---------------------------------------------------------------- palette
draw.text((64, 1032), "融合色板", font=font(24), fill=INK)
chips = [("#07090C", "黑曜"), ("#121A1E", "深底"), ("#FFFFFF", "玻璃"),
         ("#C7A05B", "金"), ("#E3C489", "浅金"), ("#0E3B3F", "青")]
for i, (c, name) in enumerate(chips):
    x = 64 + i * 150
    draw.rounded_rectangle([x, 1080, x + 124, 1196], 18, fill=hx(c),
                           outline=(255, 255, 255, 40), width=1)
    draw.text((x, 1212), name, font=font(16), fill=SUB)
    draw.text((x, 1238), c.upper(), font=font(13, False, True), fill=(120, 126, 124))

# ---------------------------------------------------------------- rules
draw.line([(64, 1290), (W - 64, 1290)], fill=(70, 58, 34), width=1)
draw.text((64, 1312), "三条规则", font=font(22), fill=INK)
rules = [
    ("玻璃只做容器", "大面板才模糊，小控件别糊"),
    ("轻拟只做可点", "按钮/输入框：内高光 + 外柔影"),
    ("金只做层级", "1px 线、数字、选中态；别大面积铺"),
]
for i, (a, b) in enumerate(rules):
    y = 1356 + i * 44
    draw.text((64, y), "0" + str(i + 1), font=font(16, False, True), fill=GOLD)
    draw.text((110, y - 2), a, font=font(17), fill=INK)
    draw.text((300, y - 1), b, font=font(15, False), fill=SUB)

out = Path(r"C:\Users\71872\Documents\deepseek-harness\default-workspace\gpt-yueyi\docs\style-board-glass-lux.png")
out.parent.mkdir(parents=True, exist_ok=True)
img.save(out, "PNG")
print(out, out.stat().st_size)
