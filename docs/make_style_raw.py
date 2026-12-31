import random
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from pathlib import Path

random.seed(9)

W, H = 1080, 1600
INK = (20, 17, 13)
EARTH = (58, 44, 32)
CLAY = (107, 74, 47)
OCHRE = (163, 78, 42)
LINEN = (217, 203, 179)
MOSS = (74, 90, 58)
STONE = (140, 133, 120)

FB = r"C:\Windows\Fonts\msyhbd.ttc"
FR = r"C:\Windows\Fonts\msyh.ttc"


def font(size, bold=True):
    try:
        return ImageFont.truetype(FB if bold else FR, size)
    except Exception:
        return ImageFont.truetype(FR, size)


img = Image.new("RGB", (W, H), INK)
draw = ImageDraw.Draw(img)

# coarse grain
noise = Image.effect_noise((W, H), 28).convert("L")
img = Image.composite(Image.new("RGB", (W, H), (72, 60, 46)), img,
                      noise.point(lambda v: int(v * 0.35)))
img = img.filter(ImageFilter.GaussianBlur(0.4))
draw = ImageDraw.Draw(img)


def jitter_rect(x, y, w, h, color, width=3, amp=5):
    pts = []
    steps = 14
    for i in range(steps + 1):  # top
        pts.append((x + w * i / steps + random.randint(-amp, amp), y + random.randint(-amp, amp)))
    for i in range(steps + 1):  # right
        pts.append((x + w + random.randint(-amp, amp), y + h * i / steps + random.randint(-amp, amp)))
    for i in range(steps + 1):  # bottom
        pts.append((x + w - w * i / steps + random.randint(-amp, amp), y + h + random.randint(-amp, amp)))
    for i in range(steps + 1):  # left
        pts.append((x + random.randint(-amp, amp), y + h - h * i / steps + random.randint(-amp, amp)))
    draw.line(pts + [pts[0]], fill=color, width=width, joint="curve")


def brush_line(x1, y, x2, color, thickness=7):
    """A rough, tapering stroke."""
    pts = []
    n = 40
    for i in range(n + 1):
        t = i / n
        pts.append((x1 + (x2 - x1) * t, y + random.randint(-3, 3)))
    draw.line(pts, fill=color, width=thickness)
    # dry-brush gaps
    for _ in range(22):
        gx = random.randint(x1, x2)
        draw.line([(gx, y - 6), (gx + random.randint(2, 8), y + 6)],
                  fill=(38, 30, 22), width=random.randint(1, 3))


def paper_panel(x, y, w, h, fill, border, text_col, sub_col, title, sub, lines, stamp=None):
    # rough paper fill with torn edge feel
    draw.rectangle([x, y, x + w, y + h], fill=fill)
    for _ in range(2600):  # paper speckles
        px = random.randint(x, x + w)
        py = random.randint(y, y + h)
        c = random.choice([(0, 0, 0, 12), (255, 255, 255, 16)])
        draw.point((px, py), fill=c[0] if c[3] == 12 else (255, 255, 255) if fill[0] > 120 else (0, 0, 0))
    jitter_rect(x, y, w, h, border, width=4, amp=4)
    draw.text((x + 36, y + 34), title, font=font(30), fill=text_col)
    draw.text((x + 36, y + 82), sub, font=font(18, False), fill=sub_col)
    for i, line in enumerate(lines):
        draw.text((x + 36, y + 132 + i * 36), "— " + line, font=font(19, False), fill=text_col)
    if stamp:
        sx, sy = x + w - 108, y + h - 108
        draw.rectangle([sx, sy, sx + 72, sy + 72], fill=(150, 46, 34))
        draw.text((sx + 20, sy + 16), stamp, font=font(30), fill=(240, 226, 205))


# header
draw.text((72, 78), "粗犷野性", font=font(68), fill=LINEN)
brush_line(78, 172, 470, OCHRE, 9)
draw.text((78, 196), "碑刻笔意  ·  麻布拓片  ·  土陶赭石", font=font(26, False), fill=(176, 162, 140))
draw.text((78, 240), "RAW & WILD  /  hand-hewn, ink-worn, earth-fired",
          font=font(19, False), fill=(132, 121, 104))

# left panel: dark earth
paper_panel(72, 306, 452, 470, EARTH, CLAY, (232, 216, 192), (166, 146, 120),
            "土陶夜烧", "粗麻底 / 赭石线 / 手凿边",
            ["不规则的边，像凿出来的", "纹理压过装饰", "朱砂只做印记"],
            "野")

# right panel: linen paper
paper_panel(556, 306, 452, 470, LINEN, (150, 124, 92), (48, 38, 28), (104, 88, 68),
            "麻纸拓本", "宣纸纤维 / 拓片颗粒 / 碑刻字",
            ["纸要看得见纤维", "墨色有飞白", "印章压右下角"],
            "拓")

# divider
brush_line(72, 830, 1008, CLAY, 5)

# palette
draw.text((72, 862), "色板 · 土与墨", font=font(26), fill=LINEN)
chips = [("#14110D", "墨"), ("#3A2C20", "土褐"), ("#6B4A2F", "陶土"),
         ("#A34E2A", "赭石"), ("#D9CBB3", "麻布"), ("#4A5A3A", "苔绿")]
for i, (hexv, name) in enumerate(chips):
    x = 72 + i * 158
    fill = tuple(int(hexv[j:j + 2], 16) for j in (1, 3, 5))
    draw.rectangle([x, 912, x + 122, 1034], fill=fill)
    jitter_rect(x, 912, 122, 1034 - 912, (120, 100, 74), width=2, amp=3)
    draw.text((x, 1050), name, font=font(18), fill=(190, 176, 154))
    draw.text((x, 1078), hexv, font=font(15, False), fill=(128, 118, 102))

# asset notes
draw.text((72, 1136), "这套风格需要的图片", font=font(26), fill=LINEN)
notes = [
    "拓片纹理 3–5 张（碑刻、瓦当、木版）",
    "麻布 / 粗陶 / 石纹 各 2 张，平铺用",
    "飞白笔触 6–8 条，做标题下划线与分隔",
    "印章 3 枚（朱砂、白文、残边）",
    "手绘线性图标 30 个，笔锋要抖",
]
for i, n in enumerate(notes):
    draw.text((72, 1186 + i * 36), "·  " + n, font=font(19, False), fill=(186, 172, 150))

# bottom stamp strip
press = Image.new("RGB", (W, 90), (26, 21, 16))
img.paste(press, (0, H - 90))
draw.rectangle([0, H - 90, W, H - 90], fill=CLAY)
draw.text((72, H - 66), "粗犷不是脏：留白要狠，线条要少，材质要真。",
          font=font(21, False), fill=(206, 190, 166))

out = Path(r"C:\Users\71872\Documents\deepseek-harness\default-workspace\gpt-yueyi\docs\style-board-raw.png")
out.parent.mkdir(parents=True, exist_ok=True)
img.save(out, "PNG")
print(out, out.stat().st_size)
