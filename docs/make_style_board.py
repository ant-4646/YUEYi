from PIL import Image, ImageDraw, ImageFilter, ImageFont
from pathlib import Path

W, H = 1080, 1600
BG = (11, 14, 13)
GOLD = (199, 160, 91)
GOLD_LIGHT = (217, 182, 115)
GOLD_DEEP = (169, 127, 60)
INK_DARK = (244, 238, 225)
SUB_DARK = (155, 149, 138)
CARD_DARK = (20, 25, 23)
CARD_LIGHT = (248, 244, 236)
INK_LIGHT = (35, 35, 32)
SUB_LIGHT = (120, 113, 95)

FONT = r"C:\Windows\Fonts\msyh.ttc"
FONT_BOLD = r"C:\Windows\Fonts\msyhbd.ttc"


def font(size, bold=False):
    path = FONT_BOLD if bold else FONT
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.truetype(FONT, size)


img = Image.new("RGB", (W, H), BG)
draw = ImageDraw.Draw(img)

# warm radial glow top-left
glow = Image.new("RGB", (W, H), BG)
gd = ImageDraw.Draw(glow)
gd.ellipse([-300, -420, 700, 520], fill=(38, 33, 22))
gd.ellipse([W - 500, H - 700, W + 200, H + 100], fill=(18, 24, 21))
glow = glow.filter(ImageFilter.GaussianBlur(180))
img = Image.blend(img, glow, 0.85)
draw = ImageDraw.Draw(img)

# header
draw.text((72, 84), "粤遗", font=font(66, True), fill=GOLD_LIGHT)
draw.text((74, 176), "新轻拟  ×  暗黑奢华", font=font(30), fill=SUB_DARK)
draw.text((74, 222), "A soft-neumorphic surface language on an obsidian, gold-lit base",
          font=font(20), fill=(120, 115, 104))

# thin gold hairline
draw.line([(72, 268), (W - 72, 268)], fill=(60, 52, 34), width=1)


def soft_card(x, y, w, h, radius, fill, border, shadow_alpha=170):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    ld.rounded_rectangle([x + 6, y + 14, x + w + 6, y + h + 14], radius,
                         fill=(0, 0, 0, shadow_alpha))
    layer = layer.filter(ImageFilter.GaussianBlur(22))
    img.paste(Image.alpha_composite(img.convert("RGBA"), layer).convert("RGB"), (0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([x, y, x + w, y + h], radius, fill=fill, outline=border, width=2)
    # top highlight
    d.line([(x + radius, y + 2), (x + w - radius, y + 2)], fill=(255, 255, 255, 26), width=1)


# left: dark luxury card
soft_card(72, 306, 452, 470, 34, CARD_DARK, (58, 50, 32))
draw.text((108, 348), "暗黑奢华", font=font(30, True), fill=GOLD_LIGHT)
draw.text((108, 398), "黑曜石底 / 香槟金边", font=font(18), fill=SUB_DARK)
for i, line in enumerate(["深墨背景压住画面", "1px 金色描边 + 柔和外投影", "主按钮金箔渐变"]):
    draw.text((108, 444 + i * 34), "·  " + line, font=font(19), fill=(196, 190, 176))

draw.rounded_rectangle([108, 590, 400, 646], 28, fill=(35, 31, 20), outline=(90, 74, 40), width=1)
draw.text((130, 605), "开始体验", font=font(22, True), fill=GOLD_LIGHT)

draw.text((108, 690), "DARK  /  0B0E0D", font=font(17), fill=(96, 90, 78))

# right: light neumorphic card
soft_card(556, 306, 452, 470, 34, CARD_LIGHT, (222, 213, 195), 90)
draw.text((592, 348), "新轻拟", font=font(30, True), fill=INK_LIGHT)
draw.text((592, 398), "瓷白层叠 / 低对比浮雕", font=font(18), fill=SUB_LIGHT)
for i, line in enumerate(["同色系明暗，边界靠光影", "内外双阴影，轻压即凹", "朱砂仅用于关键动作"]):
    draw.text((592, 444 + i * 34), "·  " + line, font=font(19), fill=(88, 82, 70))

draw.rounded_rectangle([592, 590, 884, 646], 28, fill=(168, 69, 47))
draw.text((614, 605), "开始体验", font=font(22, True), fill=(255, 250, 242))
draw.text((592, 690), "LIGHT  /  EDE8DE", font=font(17), fill=(140, 132, 116))

# palette
draw.text((72, 840), "色板", font=font(26, True), fill=INK_DARK)
chips = [
    ("#0B0E0D", "黑曜"),
    ("#141917", "暗卡"),
    ("#C7A05B", "香槟金"),
    ("#EDE8DE", "瓷白"),
    ("#F8F4EC", "浅卡"),
    ("#A8452F", "朱砂"),
]
for i, (hexv, name) in enumerate(chips):
    x = 72 + i * 158
    fill = tuple(int(hexv[j:j + 2], 16) for j in (1, 3, 5))
    draw.rounded_rectangle([x, 892, x + 122, 1014], 22, fill=fill,
                           outline=(60, 54, 40), width=1)
    draw.text((x, 1030), name, font=font(18), fill=SUB_DARK)
    draw.text((x, 1058), hexv, font=font(15), fill=(110, 105, 94))

# icon row
draw.text((72, 1112), "图标语汇（金色线性）", font=font(26, True), fill=INK_DARK)
icons_y = 1200
cx = 132
for idx in range(5):
    x = 72 + idx * 190
    # icon plate
    draw.rounded_rectangle([x, icons_y - 46, x + 110, icons_y + 64], 26,
                           fill=(23, 30, 26), outline=(52, 46, 32), width=1)
    c = GOLD if idx == 2 else (150, 126, 82)
    if idx == 0:  # home
        draw.polygon([(x + 55, icons_y - 18), (x + 26, icons_y + 12), (x + 84, icons_y + 12)],
                     outline=c, width=2)
    elif idx == 1:  # pin
        draw.ellipse([x + 38, icons_y - 26, x + 72, icons_y + 8], outline=c, width=2)
        draw.line([(x + 55, icons_y + 34), (x + 55, icons_y + 10)], fill=c, width=2)
    elif idx == 2:  # camera
        draw.rounded_rectangle([x + 28, icons_y - 20, x + 82, icons_y + 26], 8,
                               outline=c, width=2)
        draw.ellipse([x + 45, icons_y - 6, x + 65, icons_y + 14], outline=c, width=2)
    elif idx == 3:  # chat
        draw.rounded_rectangle([x + 28, icons_y - 22, x + 82, icons_y + 18], 10,
                               outline=c, width=2)
        draw.polygon([(x + 44, icons_y + 18), (x + 44, icons_y + 32), (x + 60, icons_y + 18)],
                     fill=c)
    else:  # user
        draw.ellipse([x + 44, icons_y - 26, x + 66, icons_y - 4], outline=c, width=2)
        draw.arc([x + 34, icons_y - 2, x + 76, icons_y + 38], 200, 340, fill=c, width=2)

# footer notes
draw.text((72, 1352), "需要新增的图片资产", font=font(24, True), fill=INK_DARK)
notes = [
    "Tab 图标 5×2 态 · 功能图标 30 · 启动页 1",
    "主视觉 3–5 · 分类徽章 6 · 空状态线稿 4",
    "头像框 3 · 大漆/织锦纹理 2 · 引导页 3",
]
for i, n in enumerate(notes):
    draw.text((72, 1400 + i * 32), n, font=font(18), fill=SUB_DARK)
draw.text((72, 1512), "其余质感（投影/描边/渐变）全部由代码渲染", font=font(17), fill=(122, 116, 104))

out = Path(r"C:\Users\71872\Documents\deepseek-harness\default-workspace\gpt-yueyi\docs\style-board.png")
out.parent.mkdir(parents=True, exist_ok=True)
img.save(out, "PNG")
print(out, out.stat().st_size)
