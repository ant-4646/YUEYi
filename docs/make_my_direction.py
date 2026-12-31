import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

random.seed(5)
W, H = 1560, 1980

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


INK = hx("#1B1712")
PAPER = hx("#F2ECE0")
PAPER_2 = hx("#E8E1D2")
SUB = hx("#6E6557")
GOLD = hx("#C7A05B")
CINNABAR = hx("#A8452F")

# ---------------------------------------------------------------- backdrop
canvas = Image.new("RGB", (W, H), hx("#E6DFD2"))
d = ImageDraw.Draw(canvas)
for y in range(H):
    d.line([(0, y), (W, y)], fill=lerp(hx("#EDE7DA"), hx("#DED6C6"), y / H))
noise = Image.effect_noise((W, H), 14).convert("L")
canvas = Image.composite(canvas, Image.new("RGB", (W, H), (200, 191, 174)),
                         noise.point(lambda v: 255 if v > 120 else 236))
d = ImageDraw.Draw(canvas)

d.text((80, 74), "我的方案", font=font(46), fill=INK)
d.text((82, 138), "克制的现代主义 + 材质感", font=font(30, False), fill=hx("#6B6153"))
d.text((82, 186), "Swiss grid · paper & ink · one accent · short motion",
       font=font(18, False, True), fill=hx("#8A8072"))
d.line([(82, 226), (W - 80, 226)], fill=GOLD, width=1)


def phone(x, y, w, h, dark=False):
    # shadow
    lay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(lay).rounded_rectangle([x + 6, y + 18, x + w + 6, y + h + 18], 54,
                                          fill=(60, 48, 32, 90))
    lay = lay.filter(ImageFilter.GaussianBlur(26))
    canvas.paste(Image.alpha_composite(canvas.convert("RGBA"), lay).convert("RGB"), (0, 0))
    dd = ImageDraw.Draw(canvas)
    bg = hx("#0F1211") if dark else PAPER
    dd.rounded_rectangle([x, y, x + w, y + h], 54, fill=bg)
    dd.rounded_rectangle([x, y, x + w, y + h], 54, outline=hx("#B9AF9C"), width=2)
    # inner screen
    dd.rounded_rectangle([x + 10, y + 10, x + w - 10, y + h - 10], 46, fill=bg)
    return ImageDraw.Draw(canvas)


def image_block(d, x, y, w, h, tone1, tone2, label=None, dark=True):
    """Suggest a photo with a layered gradient + hairline."""
    block = Image.new("RGB", (w, h), tone1)
    bd = ImageDraw.Draw(block)
    for yy in range(h):
        bd.line([(0, yy), (w, yy)], fill=lerp(tone1, tone2, yy / h))
    # soft shapes to suggest content
    for _ in range(5):
        rx, ry = random.randint(0, w), random.randint(0, h)
        rr = random.randint(int(w * 0.15), int(w * 0.45))
        bd.ellipse([rx - rr, ry - rr, rx + rr, ry + rr],
                   fill=lerp(tone2, (255, 240, 210), random.uniform(0.05, 0.18)))
    block = block.filter(ImageFilter.GaussianBlur(28))
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, w - 1, h - 1], 18, fill=255)
    canvas.paste(block, (x, y), mask)
    d.rectangle([x, y, x + w, y + h], outline=hx("#3A3327") if dark else hx("#CFC4AE"), width=1)
    if label:
        d.text((x + 18, y + h - 40), label, font=font(18, False), fill=(240, 232, 216))


# ---------------------------------------------------------------- left: home (light)
X1, Y1, PW, PH = 92, 300, 620, 1400
d = phone(X1, Y1, PW, PH, dark=False)
SX = X1 + 34
d.text((SX + 4, Y1 + 40), "9:41", font=font(16, False, True), fill=INK)
d.text((SX, Y1 + 86), "粤遗", font=font(40), fill=INK)
d.text((SX + 104, Y1 + 104), "岭南非遗", font=font(15, False), fill=SUB)
d.line([(SX, Y1 + 156), (SX + PW - 68, Y1 + 156)], fill=GOLD, width=1)

image_block(d, SX, Y1 + 180, PW - 68, 330, hx("#2A2C22"), hx("#0F1310"),
            "广彩瓷烧制技艺 · 荔湾", dark=False)

d.text((SX, Y1 + 536), "15 分钟，先玩一次", font=font(30), fill=INK)
d.text((SX, Y1 + 580), "不用先买材料。做完再决定要不要带走。",
       font=font(15, False), fill=SUB)
d.text((SX, Y1 + 614), "¥9.9 起   ·   4.9 分   ·   128 人玩过",
       font=font(14, False, True), fill=hx("#8A8072"))

# primary button (ink filled)
d.rectangle([SX, Y1 + 654, SX + 220, Y1 + 710], fill=INK)
d.text((SX + 30, Y1 + 670), "开始体验", font=font(18, False), fill=(246, 240, 228))

# section
d.text((SX, Y1 + 760), "本周新上", font=font(20), fill=INK)
d.line([(SX, Y1 + 796), (SX + PW - 68, Y1 + 796)], fill=hx("#D8CDB9"), width=1)
rows = [("广彩入门课", "广彩 · 15 min"), ("广绣针法入门", "广绣 · 20 min"),
        ("木雕小件", "潮州 · 25 min")]
for i, (a, b) in enumerate(rows):
    y = Y1 + 816 + i * 74
    d.text((SX, y), a, font=font(17, False), fill=INK)
    d.text((SX + PW - 200, y), b, font=font(13, False, True), fill=SUB)
    d.line([(SX, y + 52), (SX + PW - 68, y + 52)], fill=hx("#DFD5C2"), width=1)

# tab bar
tab_y = Y1 + PH - 96
d.rectangle([X1 + 10, tab_y, X1 + PW - 10, Y1 + PH - 10], fill=hx("#F7F1E5"))
d.line([(X1 + 10, tab_y), (X1 + PW - 10, tab_y)], fill=GOLD, width=1)
tabs = ["首页", "地图", "打卡", "消息", "我的"]
for i, t in enumerate(tabs):
    cx = X1 + 62 + i * 120
    active = i == 0
    d.ellipse([cx - 5, tab_y + 26, cx + 5, tab_y + 36], fill=GOLD if active else hx("#B9AF9C"))
    d.text((cx - 18, tab_y + 46), t, font=font(12, False), fill=INK if active else hx("#8E8475"))

d.text((X1 + PW - 70, Y1 + 40), "01", font=font(15, False, True), fill=hx("#A89C88"))
d.text((X1 + PW - 70, Y1 + 62), "HOME", font=font(11, False, True), fill=hx("#A89C88"))

# ---------------------------------------------------------------- right: detail (dark)
X2 = X1 + PW + 60
d = phone(X2, Y1, PW, PH, dark=True)
DX = X2 + 34
DINK = hx("#F3EDDF")
DSUB = hx("#9C9484")
d.text((DX + 4, Y1 + 40), "9:41", font=font(16, False, True), fill=DINK)
d.text((DX, Y1 + 78), "‹", font=font(30), fill=DINK)

image_block(d, X2 + 10, Y1 + 130, PW - 20, 380, hx("#3A2F1E"), hx("#0A0C0B"),
            None, dark=True)

d.text((DX, Y1 + 540), "广彩瓷烧制技艺", font=font(28), fill=DINK)
d.text((DX, Y1 + 584), "国家级 · 传统技艺 · 广州荔湾", font=font(14, False), fill=DSUB)
d.line([(DX, Y1 + 620), (DX + 60, Y1 + 620)], fill=GOLD, width=2)

body = ["以织金彩瓷为底，描金勾线，", "入窑二次烧成，色彩百年不褪。"]
for i, line in enumerate(body):
    d.text((DX, Y1 + 646 + i * 30), line, font=font(16, False), fill=hx("#CFC6B4"))

# gold data strip
d.rounded_rectangle([DX, Y1 + 720, DX + PW - 68, Y1 + 806], 12,
                    fill=hx("#151A17"), outline=hx("#4A4029"), width=1)
d.text((DX + 18, Y1 + 734), "在册项目", font=font(12, False), fill=DSUB)
d.text((DX + 18, Y1 + 754), "128", font=font(30), fill=hx("#E3C489"))
d.text((DX + 120, Y1 + 766), "项 · 21 地市", font=font(12, False), fill=DSUB)

# rows
for i, (k, v) in enumerate([("体验时长", "15 分钟"), ("材料", "含绷布、颜料")]):
    y = Y1 + 836 + i * 44
    d.text((DX, y), k, font=font(14, False), fill=DSUB)
    d.text((DX + 220, y), v, font=font(14, False), fill=DINK)

# gold button
d.rounded_rectangle([DX, Y1 + 940, DX + PW - 68, Y1 + 1000], 6,
                    fill=hx("#C7A05B"))
d.text((DX + 76, Y1 + 956), "预约体验", font=font(18), fill=(28, 22, 12))

# seal
d.rectangle([DX + PW - 138, Y1 + 940, DX + PW - 78, Y1 + 1000], fill=CINNABAR)
d.text((DX + PW - 124, Y1 + 952), "粤", font=font(24), fill=(240, 228, 208))

# tab bar
d.rectangle([X2 + 10, tab_y, X2 + PW - 10, Y1 + PH - 10], fill=hx("#0C0F0E"))
d.line([(X2 + 10, tab_y), (X2 + PW - 10, tab_y)], fill=hx("#2A322C"), width=1)
for i, t in enumerate(tabs):
    cx = X2 + 62 + i * 120
    active = i == 0
    d.ellipse([cx - 5, tab_y + 26, cx + 5, tab_y + 36],
              fill=GOLD if active else hx("#4A5148"))
    d.text((cx - 18, tab_y + 46), t, font=font(12, False),
           fill=DINK if active else hx("#6E756B"))

d.text((X2 + PW - 76, Y1 + 40), "02", font=font(15, False, True), fill=hx("#6E6557"))
d.text((X2 + PW - 76, Y1 + 62), "DETAIL", font=font(11, False, True), fill=hx("#6E6557"))

# ---------------------------------------------------------------- notes
notes = [
    "同一套网格：标题左对齐，正文只降一级",
    "朱砂只出现在印章，金只出现在分隔线",
    "按钮只有一种：墨底白字 / 暗底金字",
]
for i, n in enumerate(notes):
    d.text((92, 1760 + i * 34), "·  " + n, font=font(18, False), fill=hx("#5F5648"))

out = Path(r"C:\Users\71872\Documents\deepseek-harness\default-workspace\gpt-yueyi\docs\my-direction.png")
out.parent.mkdir(parents=True, exist_ok=True)
canvas.save(out, "PNG")
print(out, out.stat().st_size)
