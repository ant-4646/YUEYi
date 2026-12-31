import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT = Path(r"C:\Users\71872\Documents\deepseek-harness\default-workspace\gpt-yueyi\docs\styles")
OUT.mkdir(parents=True, exist_ok=True)

W, H = 900, 1200
FB = r"C:\Windows\Fonts\msyhbd.ttc"
FR = r"C:\Windows\Fonts\msyh.ttc"
FM = r"C:\Windows\Fonts\consola.ttf"


def font(size, bold=True, mono=False):
    path = FM if mono else (FB if bold else FR)
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.truetype(FR, size)


def hx(c):
    c = c.lstrip("#")
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def bg_gradient(img, top, bottom):
    d = ImageDraw.Draw(img)
    for y in range(img.height):
        d.line([(0, y), (img.width, y)], fill=lerp(top, bottom, y / img.height))


def blobs(img, colors):
    layer = Image.new("RGB", img.size, (0, 0, 0))
    d = ImageDraw.Draw(layer)
    random.seed(7)
    for c in colors:
        for _ in range(3):
            x, y = random.randint(-200, W + 200), random.randint(-200, H + 200)
            r = random.randint(220, 420)
            d.ellipse([x - r, y - r, x + r, y + r], fill=c)
    layer = layer.filter(ImageFilter.GaussianBlur(120))
    return Image.blend(img, layer, 0.55)


def noise_overlay(img, amount=18):
    n = Image.effect_noise((img.width, img.height), amount).convert("L")
    return Image.composite(img, Image.new("RGB", img.size, (0, 0, 0)),
                           n.point(lambda v: 255 if v > 128 else 235))


def rounded(d, box, r, fill, outline=None, width=1):
    d.rounded_rectangle(box, r, fill=fill, outline=outline, width=width)


def shadow(img, box, r, color, blur=18, dy=10):
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    x1, y1, x2, y2 = box
    ImageDraw.Draw(layer).rounded_rectangle([x1 + 2, y1 + dy, x2 + 2, y2 + dy], r, fill=color)
    layer = layer.filter(ImageFilter.GaussianBlur(blur))
    return Image.alpha_composite(img.convert("RGBA"), layer).convert("RGB")


# ---------------------------------------------------------------- style specs
STYLES = [
    dict(id=1, cn="新轻拟", en="NEUMORPHISM", bg=("#E8E6E1", "#DAD7D1"),
         card="#EEECE7", ink="#2B2B28", sub="#7C7A73", accent="#5A6B5D",
         border="#CFCCC5", keywords="柔影 内凹 同色系", radius=30, dark=False),
    dict(id=2, cn="玻璃拟态", en="GLASSMORPHISM", bg=("#2A1E5C", "#0F0A2A"),
         card="#FFFFFF", ink="#F6F4FF", sub="#C9C2F0", accent="#8B7BFF",
         border="#FFFFFF", keywords="毛玻璃 高光 深色渐变", radius=26, dark=True, glass=True),
    dict(id=3, cn="暗黑奢华", en="DARK LUXURY", bg=("#0B0E0D", "#131816"),
         card="#151B18", ink="#F4EEE1", sub="#9B958A", accent="#C7A05B",
         border="#3A3423", keywords="黑曜 香槟金 细描边", radius=18, dark=True),
    dict(id=4, cn="粗犷野性", en="RAW BRUTALISM", bg=("#D9CBB3", "#CBBBA0"),
         card="#EFE6D4", ink="#1B1712", sub="#6B5B45", accent="#A34E2A",
         border="#6B4A2F", keywords="麻纸 手凿边 朱砂", radius=2, dark=False),
    dict(id=5, cn="瑞士极简", en="SWISS MINIMAL", bg=("#FFFFFF", "#F2F2F0"),
         card="#FFFFFF", ink="#111111", sub="#777777", accent="#E23B2E",
         border="#111111", keywords="网格 无衬线 留白", radius=0, dark=False),
    dict(id=6, cn="孟菲斯", en="MEMPHIS", bg=("#FFF3D6", "#FFE6C7"),
         card="#FFFFFF", ink="#1D1B2F", sub="#6B6580", accent="#FF5C8A",
         border="#1D1B2F", keywords="撞色 几何 波点", radius=20, dark=False),
    dict(id=7, cn="赛博朋克", en="CYBERPUNK", bg=("#07010F", "#12002B"),
         card="#0E0320", ink="#EAFBFF", sub="#8F7FD6", accent="#00F0FF",
         border="#FF2E97", keywords="霓虹 扫描线 故障", radius=8, dark=True),
    dict(id=8, cn="酸性设计", en="ACID GRAPHIC", bg=("#B7FF00", "#89E000"),
         card="#111111", ink="#B7FF00", sub="#7BB000", accent="#FF00A8",
         border="#111111", keywords="高饱和 金属 变形字", radius=6, dark=False),
    dict(id=9, cn="复古印刷", en="RETRO PRINT", bg=("#F2E3C6", "#E8D3AE"),
         card="#F8EED8", ink="#2E2418", sub="#7A6446", accent="#C0472C",
         border="#2E2418", keywords="套色 颗粒 油墨错位", radius=4, dark=False),
    dict(id=10, cn="东方水墨", en="INK WASH", bg=("#F4F0E6", "#E9E3D4"),
         card="#FBF7EE", ink="#1C1B19", sub="#6F6A5F", accent="#8C3A2B",
         border="#1C1B19", keywords="留白 墨韵 印章", radius=3, dark=False),
    dict(id=11, cn="经典拟物", en="SKEUOMORPHISM", bg=("#CFC6B4", "#BEB29C"),
         card="#E6DCC6", ink="#2A2118", sub="#6E5B44", accent="#8C6239",
         border="#8C6239", keywords="皮革 缝线 金属", radius=14, dark=False),
    dict(id=12, cn="扁平插画", en="FLAT ILLUSTRATION", bg=("#EAF4FF", "#D6E9FB"),
         card="#FFFFFF", ink="#12324F", sub="#5C7C99", accent="#FF8A3D",
         border="#12324F", keywords="大色块 无阴影 友好", radius=18, dark=False),
    dict(id=13, cn="便当格栅", en="BENTO GRID", bg=("#101314", "#161A1B"),
         card="#1B2022", ink="#F3F5F4", sub="#98A3A1", accent="#7CE3B1",
         border="#2A3234", keywords="分格 模块 圆角", radius=22, dark=True),
    dict(id=14, cn="极光渐层", en="AURORA MESH", bg=("#120B2E", "#05030F"),
         card="#1A1140", ink="#F5F0FF", sub="#B4A8E8", accent="#63E6FF",
         border="#3A2A78", keywords="网格渐变 光晕 未来", radius=28, dark=True, aurora=True),
]

random.seed(3)

for s in STYLES:
    bgc = (hx(s["bg"][0]), hx(s["bg"][1]))
    img = Image.new("RGB", (W, H), bgc[0])
    bg_gradient(img, bgc[0], bgc[1])

    if s.get("aurora"):
        img = blobs(img, [hx("#6A3BFF"), hx("#00D4FF"), hx("#FF3D9A")])
    if s["id"] == 7:
        d = ImageDraw.Draw(img)
        for y in range(0, H, 6):
            d.line([(0, y), (W, y)], fill=(20, 0, 40), width=1)
    if s["id"] == 8:
        d = ImageDraw.Draw(img)
        for i in range(-H, W, 46):
            d.line([(i, 0), (i + H, H)], fill=(140, 200, 0), width=2)
    if s["id"] == 9:
        img = noise_overlay(img, 26)
    if s["id"] == 10:
        d = ImageDraw.Draw(img)
        for _ in range(7):
            x, y = random.randint(0, W), random.randint(0, H)
            r = random.randint(60, 150)
            d.ellipse([x - r, y - r // 2, x + r, y + r // 2],
                      fill=(210, 205, 192))
        img = img.filter(ImageFilter.GaussianBlur(9))
    if s["id"] == 6:
        d = ImageDraw.Draw(img)
        for gx in range(0, W, 34):
            for gy in range(0, H, 34):
                d.ellipse([gx, gy, gx + 4, gy + 4], fill=(255, 190, 120))
    if s["id"] == 5:
        d = ImageDraw.Draw(img)
        for gx in range(0, W, 60):
            d.line([(gx, 0), (gx, H)], fill=(232, 232, 230), width=1)
        for gy in range(0, H, 60):
            d.line([(0, gy), (W, gy)], fill=(232, 232, 230), width=1)

    draw = ImageDraw.Draw(img)
    ink, sub, accent = hx(s["ink"]), hx(s["sub"]), hx(s["accent"])
    card_c = hx(s["card"])
    border = hx(s["border"])

    # header
    draw.text((56, 52), f"{s['id']:02d}", font=font(28, mono=True), fill=accent)
    draw.text((56, 92), s["cn"], font=font(58), fill=ink)
    draw.text((58, 168), s["en"], font=font(22, mono=True), fill=sub)
    draw.text((58, 206), s["keywords"], font=font(19, False), fill=sub)

    # card
    box = (56, 268, W - 56, 760)
    r = s["radius"]
    if s.get("glass"):
        gl = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        ImageDraw.Draw(gl).rounded_rectangle(box, r, fill=(255, 255, 255, 38),
                                             outline=(255, 255, 255, 120), width=2)
        img = Image.alpha_composite(img.convert("RGBA"), gl).convert("RGB")
        draw = ImageDraw.Draw(img)
    elif s["dark"]:
        img = shadow(img, box, r, (0, 0, 0, 190), blur=26, dy=14)
        draw = ImageDraw.Draw(img)
        rounded(draw, box, r, card_c, (border[0], border[1], border[2]), 1)
    else:
        img = shadow(img, box, r, (70, 60, 45, 60), blur=20, dy=10)
        draw = ImageDraw.Draw(img)
        rounded(draw, box, r, card_c, border if s["id"] in (4, 5, 6, 7, 9, 10, 11, 12) else None,
                2 if s["id"] in (4, 5, 9) else 1)

    # inner content
    draw.text((92, 306), "岭南非遗数字馆", font=font(30), fill=ink)
    draw.text((92, 352), "十五分钟，先玩一次；喜欢，再造一件。", font=font(16, False), fill=sub)
    draw.line([(92, 402), (W - 92, 402)], fill=(border if not s["dark"] else border), width=2)

    for i in range(3):
        y = 442 + i * 62
        draw.ellipse([92, y + 6, 108, y + 22], fill=accent)
        draw.text((124, y), f"0{i + 1}  广彩瓷烧制技艺 · 微体验", font=font(18, False), fill=ink)
        draw.text((W - 140, y), "15 min", font=font(15, mono=True), fill=sub)

    # button
    bx1, by1, bx2, by2 = 92, 664, 332, 722
    if s["id"] == 5:
        draw.rectangle([bx1, by1, bx2, by2], outline=accent, width=2)
        draw.text((bx1 + 28, by1 + 16), "开始体验", font=font(20), fill=accent)
    elif s["id"] == 4:
        draw.rectangle([bx1, by1, bx2, by2], fill=accent)
        draw.text((bx1 + 28, by1 + 16), "开始体验", font=font(20), fill=(244, 236, 220))
    elif s.get("glass"):
        draw.rounded_rectangle([bx1, by1, bx2, by2], 24, fill=(255, 255, 255, 255),
                               outline=(255, 255, 255, 255), width=1)
        draw.text((bx1 + 28, by1 + 16), "开始体验", font=font(20), fill=(40, 24, 90))
    else:
        draw.rounded_rectangle([bx1, by1, bx2, by2], min(24, r + 8), fill=accent)
        draw.text((bx1 + 28, by1 + 16), "开始体验", font=font(20),
                  fill=(20, 20, 20) if s["id"] in (8, 14, 6) else (250, 248, 242))

    # palette
    colors = [s["bg"][0], s["card"], s["ink"], s["accent"], s["border"]]
    for i, c in enumerate(colors):
        x = 56 + i * 160
        draw.rectangle([x, 812, x + 140, 900], fill=hx(c))
        draw.rectangle([x, 812, x + 140, 900], outline=(120, 110, 96), width=1)
        draw.text((x, 912), c.upper(), font=font(14, mono=True), fill=sub)

    draw.text((56, 984), "适用于", font=font(18), fill=sub)
    use = {
        1: "工具型后台 / 设置面板 / 健康类",
        2: "品牌官网 / 音乐 / 3D 产品页",
        3: "奢侈品 / 收藏 / 高端会员",
        4: "文创 / 展览 / 手作品牌",
        5: "企业官网 / 文档 / 数据看板",
        6: "活动页 / 创意工作室",
        7: "游戏 / 科技 / 直播",
        8: "潮流品牌 / 音乐节 / 海报站",
        9: "咖啡 / 出版 / 老字号",
        10: "文化馆 / 博物馆 / 茶品牌",
        11: "手作 / 家具 / 复古电商",
        12: "教育 / 公益 / 亲子",
        13: "SaaS 首页 / 个人主页",
        14: "AI 产品 / Web3 / 发布会",
    }[s["id"]]
    draw.text((56, 1016), use, font=font(20, False), fill=ink)

    draw.text((56, 1116), "粤遗 · Web 前端风格样本", font=font(14, False), fill=sub)
    draw.text((W - 120, 1116), f"{s['id']}/14", font=font(14, mono=True), fill=sub)

    img.save(OUT / f"{s['id']:02d}-{s['en'].lower().replace(' ', '-')}.png", "PNG")
    print("saved", s["id"], s["en"])
