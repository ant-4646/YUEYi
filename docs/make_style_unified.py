import random
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from pathlib import Path

random.seed(33)

W, H = 1080, 1660
INK = (26, 22, 17)
PAPER = (236, 227, 210)
PAPER_CARD = (245, 238, 224)
OBSIDIAN = (17, 20, 19)
OBSIDIAN_CARD = (26, 31, 28)
GOLD = (199, 160, 91)
GOLD_LIGHT = (226, 198, 140)
CINNABAR = (168, 69, 47)
CLAY = (107, 74, 47)
MOSS = (74, 90, 58)

FB = r"C:\Windows\Fonts\msyhbd.ttc"
FR = r"C:\Windows\Fonts\msyh.ttc"


def font(size, bold=True):
    try:
        return ImageFont.truetype(FB if bold else FR, size)
    except Exception:
        return ImageFont.truetype(FR, size)


img = Image.new("RGB", (W, H), PAPER)
noise = Image.effect_noise((W, H), 14).convert("L")
tex = Image.new("RGB", (W, H), (219, 208, 189))
img = Image.composite(tex, img, noise.point(lambda v: int(v * 0.5)))
draw = ImageDraw.Draw(img)

vig = Image.new("RGB", (W, H), PAPER)
ImageDraw.Draw(vig).ellipse([-240, -260, 720, 560], fill=(247, 240, 226))
vig = vig.filter(ImageFilter.GaussianBlur(150))
img = Image.blend(img, vig, 0.55)
draw = ImageDraw.Draw(img)


def soft_shadow(x, y, w, h, r, alpha=52, blur=16, dy=8):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle([x + 2, y + dy, x + w + 2, y + h + dy],
                                            r, fill=(60, 44, 26, alpha))
    layer = layer.filter(ImageFilter.GaussianBlur(blur))
    img.paste(Image.alpha_composite(img.convert("RGBA"), layer).convert("RGB"), (0, 0))


def jitter(x, y, w, h, color, width=2, amp=3):
    pts, steps = [], 14
    for i in range(steps + 1):
        pts.append((x + w * i / steps + random.randint(-amp, amp), y + random.randint(-amp, amp)))
    for i in range(steps + 1):
        pts.append((x + w + random.randint(-amp, amp), y + h * i / steps + random.randint(-amp, amp)))
    for i in range(steps + 1):
        pts.append((x + w - w * i / steps + random.randint(-amp, amp), y + h + random.randint(-amp, amp)))
    for i in range(steps + 1):
        pts.append((x + random.randint(-amp, amp), y + h - h * i / steps + random.randint(-amp, amp)))
    ImageDraw.Draw(img).line(pts + [pts[0]], fill=color, width=width, joint="curve")


def gold_rule(x1, y, x2, w=2):
    d = ImageDraw.Draw(img)
    d.line([(x1, y), (x2, y)], fill=GOLD, width=w)
    d.line([(x1, y + 3), (x2, y + 3)], fill=(216, 203, 178), width=1)


d = ImageDraw.Draw(img)
d.text((72, 70), "粤遗", font=font(64), fill=INK)
d.text((74, 154), "野纸 · 金线 · 轻浮雕", font=font(28, False), fill=CLAY)
d.text((74, 196), "三套风格的优点，各管一段", font=font(20, False), fill=(110, 96, 76))
gold_rule(74, 236, 560, 2)

# HERO card: paper + soft emboss + gold hairline
soft_shadow(72, 274, 936, 360, 28)
d.rounded_rectangle([72, 274, 1008, 634], 28, fill=PAPER_CARD)
d.rounded_rectangle([72, 274, 1008, 634], 28, outline=(214, 200, 176), width=1)
d.rounded_rectangle([96, 298, 984, 610], 20, outline=GOLD, width=1)
d.text((128, 322), "广彩瓷烧制技艺", font=font(32), fill=INK)
d.text((128, 372), "十五分钟先玩一次，喜欢再造一件。", font=font(18, False), fill=(96, 82, 62))

# neumorphic pill button
soft_shadow(128, 448, 300, 62, 31, alpha=60, blur=10, dy=5)
d.rounded_rectangle([128, 448, 428, 510], 31, fill=(240, 232, 216), outline=(206, 191, 166), width=1)
d.text((160, 464), "开始体验  ›", font=font(21), fill=CLAY)

# dark data inlay (luxury)
d.rounded_rectangle([470, 430, 950, 560], 18, fill=OBSIDIAN_CARD, outline=(74, 62, 40), width=1)
d.text((498, 450), "在册非遗", font=font(16, False), fill=(150, 138, 118))
d.text((498, 480), "128", font=font(52), fill=GOLD_LIGHT)
d.text((620, 508), "项 · 覆盖 21 地市", font=font(15, False), fill=(146, 134, 114))
d.rectangle([880, 452, 932, 504], fill=CINNABAR)
d.text((894, 464), "粤", font=font(26), fill=(240, 228, 208))

# three strength cards
titles = [("轻拟", "柔光浮雕", "按钮、输入、可点区域", (236, 227, 210)),
          ("金线", "精确描边", "卡片框、分割、数据强调", (245, 238, 224)),
          ("野纸", "材质与笔触", "背景、标题、印章", (240, 231, 214))]
for i, (tag, name, use, fillc) in enumerate(titles):
    x = 72 + i * 316
    soft_shadow(x, 672, 292, 250, 22, alpha=44, blur=14, dy=7)
    d.rounded_rectangle([x, 672, x + 292, 922], 22, fill=fillc, outline=(210, 196, 172), width=1)
    jitter(x, 672, 292, 250, (198, 180, 152), width=1, amp=2)
    d.text((x + 24, 696), tag, font=font(15, False), fill=CINNABAR)
    d.text((x + 24, 726), name, font=font(26), fill=INK)
    d.text((x + 24, 772), use, font=font(15, False), fill=(104, 90, 70), spacing=6)
    # small sample
    if i == 0:
        soft_shadow(x + 24, 824, 160, 52, 26, alpha=52, blur=9, dy=4)
        d.rounded_rectangle([x + 24, 824, x + 184, 876], 26, fill=(242, 234, 219),
                            outline=(206, 191, 166), width=1)
        d.text((x + 48, 838), "按钮", font=font(17), fill=CLAY)
    elif i == 1:
        d.rectangle([x + 24, 824, x + 260, 900], outline=GOLD, width=1)
        d.rectangle([x + 30, 830, x + 254, 894], outline=(222, 208, 184), width=1)
        d.text((x + 48, 848), "金线卡", font=font(17), fill=INK)
    else:
        d.rectangle([x + 24, 824, x + 260, 900], fill=(232, 222, 205))
        jitter(x + 24, 824, 236, 76, CLAY, width=2, amp=3)
        d.text((x + 48, 848), "麻纸", font=font(17), fill=CLAY)

# palette
d.text((72, 968), "统一色板", font=font(24), fill=INK)
chips = [("#ECE3D2", "纸"), ("#F5EEE0", "纸卡"), ("#1B1712", "墨"),
         ("#C7A05B", "金"), ("#A8452F", "朱砂"), ("#111413", "黑曜"),
         ("#4A5A3A", "苔绿")]
for i, (hexv, name) in enumerate(chips):
    x = 72 + i * 134
    fillc = tuple(int(hexv[j:j + 2], 16) for j in (1, 3, 5))
    d.rectangle([x, 1014, x + 108, 1110], fill=fillc)
    d.rectangle([x, 1014, x + 108, 1110], outline=(178, 160, 132), width=1)
    d.text((x, 1124), name, font=font(16), fill=(96, 82, 62))
    d.text((x, 1148), hexv, font=font(13, False), fill=(128, 114, 94))

gold_rule(72, 1196, 1008, 2)

# rules
d.text((72, 1220), "谁负责什么", font=font(24), fill=INK)
rules = [
    ("背景 · 标题 · 印章", "野纸：纹理、抖边、飞白、朱砂印", (232, 222, 205)),
    ("信息层级 · 强调", "金线：1px 描边、细下划线、数字用金", PAPER_CARD),
    ("可点 · 可压", "轻拟：双层柔影、按下内凹", PAPER),
    ("数据 · 对比", "黑曜：关键数字用黑底金字的“暗衬”", (30, 35, 32)),
]
for i, (left, right, fillc) in enumerate(rules):
    y = 1266 + i * 74
    d.rounded_rectangle([72, y, 1008, y + 62], 14, fill=fillc,
                        outline=(206, 192, 168), width=1)
    d.text((96, y + 18), left, font=font(19), fill=INK if fillc != (30, 35, 32) else GOLD_LIGHT)
    d.text((360, y + 20), right, font=font(16, False),
           fill=(96, 82, 62) if fillc != (30, 35, 32) else (156, 144, 124))

d.text((72, 1596), "不新增摄影图：纸纹 1、印章 3、飞白 6，其余代码画。",
       font=font(17, False), fill=(112, 98, 76))

out = Path(r"C:\Users\71872\Documents\deepseek-harness\default-workspace\gpt-yueyi\docs\style-board-unified.png")
out.parent.mkdir(parents=True, exist_ok=True)
img.save(out, "PNG")
print(out, out.stat().st_size)
