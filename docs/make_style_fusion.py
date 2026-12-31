import random
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from pathlib import Path

random.seed(21)

W, H = 1080, 1600
INK = (27, 23, 18)
PAPER = (233, 223, 203)
PAPER_DEEP = (222, 209, 186)
GOLD = (199, 160, 91)
GOLD_LIGHT = (224, 194, 133)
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

# paper fibre texture
noise = Image.effect_noise((W, H), 16).convert("L")
tex = Image.new("RGB", (W, H), (214, 201, 178))
img = Image.composite(tex, img, noise.point(lambda v: int(v * 0.55)))
draw = ImageDraw.Draw(img)

# warm vignette
vig = Image.new("RGB", (W, H), PAPER)
vd = ImageDraw.Draw(vig)
vd.ellipse([-260, -300, 760, 620], fill=(244, 236, 220))
vig = vig.filter(ImageFilter.GaussianBlur(150))
img = Image.blend(img, vig, 0.6)
draw = ImageDraw.Draw(img)


def torn_panel(x, y, w, h, fill, edge, width=3, amp=4):
    draw.rectangle([x, y, x + w, y + h], fill=fill)
    for _ in range(int(w * h / 220)):
        px, py = random.randint(x, x + w), random.randint(y, y + h)
        v = random.randint(-10, 10)
        base = fill
        draw.point((px, py), fill=(max(0, min(255, base[0] + v)),
                                   max(0, min(255, base[1] + v)),
                                   max(0, min(255, base[2] + v))))
    pts = []
    steps = 16
    for i in range(steps + 1):
        pts.append((x + w * i / steps + random.randint(-amp, amp), y + random.randint(-amp, amp)))
    for i in range(steps + 1):
        pts.append((x + w + random.randint(-amp, amp), y + h * i / steps + random.randint(-amp, amp)))
    for i in range(steps + 1):
        pts.append((x + w - w * i / steps + random.randint(-amp, amp), y + h + random.randint(-amp, amp)))
    for i in range(steps + 1):
        pts.append((x + random.randint(-amp, amp), y + h - h * i / steps + random.randint(-amp, amp)))
    draw.line(pts + [pts[0]], fill=edge, width=width, joint="curve")


def gold_rule(x1, y, x2, thickness=2):
    draw.line([(x1, y), (x2, y)], fill=GOLD, width=thickness)
    draw.line([(x1, y + 3), (x2, y + 3)], fill=(220, 205, 175), width=1)


# header
draw.text((72, 76), "粤遗", font=font(70), fill=INK)
draw.text((74, 168), "野纸 · 金线", font=font(34, False), fill=CLAY)
gold_rule(74, 216, 520, 3)
draw.text((74, 234), "粗粝的纸，压着精细的金", font=font(22, False), fill=(96, 82, 64))

# hero: paper panel with gold frame
torn_panel(72, 306, 936, 400, (240, 231, 214), CLAY, width=3, amp=5)
# inner gold hairline
draw.rectangle([96, 330, 984, 682], outline=GOLD, width=1)
draw.rectangle([102, 336, 978, 676], outline=(226, 212, 186), width=1)

draw.text((130, 356), "非遗 · 广彩瓷烧制技艺", font=font(30), fill=INK)
draw.text((130, 402), "十五分钟，先玩一次；喜欢，再造一件。",
          font=font(19, False), fill=(92, 78, 60))

# gold foil button on paper
draw.rectangle([130, 470, 360, 528], fill=(58, 46, 32))
draw.rectangle([130, 470, 360, 528], outline=GOLD_LIGHT, width=1)
draw.text((158, 483), "开始体验", font=font(22), fill=GOLD_LIGHT)

# seal
draw.rectangle([860, 560, 950, 650], fill=CINNABAR)
draw.text((880, 578), "粤", font=font(40), fill=(240, 228, 208))
draw.text((884, 622), "遗", font=font(24, False), fill=(240, 228, 208))

# two inset cards
torn_panel(72, 740, 452, 250, (31, 27, 21), GOLD, width=2, amp=3)
draw.text((104, 770), "奢华内衬", font=font(26), fill=GOLD_LIGHT)
draw.text((104, 812), "黑底金线，放关键数据", font=font(17, False), fill=(158, 146, 126))
draw.text((104, 852), "128 件", font=font(44), fill=GOLD_LIGHT)
draw.text((104, 910), "在册非遗项目", font=font(16, False), fill=(140, 130, 112))

torn_panel(556, 740, 452, 250, (238, 228, 210), CLAY, width=2, amp=3)
draw.text((588, 770), "野纸底", font=font(26), fill=INK)
draw.text((588, 812), "麻纸纤维，承载内容", font=font(17, False), fill=(104, 90, 70))
draw.text((588, 852), "拓 · 印 · 凿", font=font(30), fill=CLAY)
draw.text((588, 904), "三招做旧，不加滤镜", font=font(16, False), fill=(116, 102, 82))

# palette
draw.text((72, 1024), "融合色板", font=font(26), fill=INK)
chips = [("#E9DFCB", "麻纸"), ("#1B1712", "墨"), ("#C7A05B", "香槟金"),
         ("#A8452F", "朱砂"), ("#6B4A2F", "陶土"), ("#4A5A3A", "苔绿")]
for i, (hexv, name) in enumerate(chips):
    x = 72 + i * 158
    fill = tuple(int(hexv[j:j + 2], 16) for j in (1, 3, 5))
    draw.rectangle([x, 1074, x + 122, 1196], fill=fill)
    torn_panel(x, 1074, 122, 122, fill, (150, 128, 96), width=1, amp=2)
    draw.text((x, 1212), name, font=font(18), fill=(92, 80, 62))
    draw.text((x, 1240), hexv, font=font(15, False), fill=(126, 112, 92))

# rule
gold_rule(72, 1296, 1008, 2)

draw.text((72, 1320), "落地方式", font=font(24), fill=INK)
rows = [
    "底色/卡片：麻纸纹理图 1 张平铺，代码加噪点",
    "边框：手抖线（代码抖动绘制），关键卡再加 1px 金线",
    "标题：墨字 + 金色细下划线；印章用 PNG 叠加",
    "数据块：黑底金字的“奢华内衬”卡",
]
for i, r in enumerate(rows):
    draw.text((72, 1366 + i * 34), "·  " + r, font=font(18, False), fill=(88, 76, 58))

draw.text((72, 1512), "不新增摄影图，只加：纸纹 1、印章 3、飞白 6。",
          font=font(19, False), fill=(112, 96, 74))

out = Path(r"C:\Users\71872\Documents\deepseek-harness\default-workspace\gpt-yueyi\docs\style-board-fusion.png")
out.parent.mkdir(parents=True, exist_ok=True)
img.save(out, "PNG")
print(out, out.stat().st_size)
