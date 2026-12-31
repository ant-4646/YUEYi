from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Inches, Pt, RGBColor

ROOT = Path(r"C:\Users\71872\Documents\deepseek-harness\default-workspace")
SHOTS = ROOT / "docs" / "screenshots"
OUT = ROOT / "docs" / "粤遗-用户手册.docx"

INK = RGBColor(0x2B, 0x26, 0x21)
MUTED = RGBColor(0x7C, 0x72, 0x65)
RED = RGBColor(0xB5, 0x46, 0x2F)
GREEN = RGBColor(0x2F, 0x5D, 0x50)
CREAM = "F7F1E5"
PALE = "FBF6EC"
LINE = "DED3C2"


def set_chinese(run, name="微软雅黑"):
    run.font.name = name
    run._element.rPr.rFonts.set(qn("w:eastAsia"), name)


def shade(cell, color):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:fill"), color)
    tcPr.append(shd)


def cell_text(cell, text, bold=False, color=INK, size=9):
    cell.text = ""
    p = cell.paragraphs[0]
    p.paragraph_format.space_before = Pt(2)
    p.paragraph_format.space_after = Pt(2)
    run = p.add_run(text)
    run.bold = bold
    run.font.size = Pt(size)
    run.font.color.rgb = color
    set_chinese(run)


def add_page_number(paragraph):
    run = paragraph.add_run()
    fld = OxmlElement("w:fldSimple")
    fld.set(qn("w:instr"), "PAGE")
    run._r.addnext(fld)


doc = Document()
sec = doc.sections[0]
sec.page_width = Cm(21.0)
sec.page_height = Cm(29.7)
sec.left_margin = Cm(2.2)
sec.right_margin = Cm(2.2)
sec.top_margin = Cm(2.0)
sec.bottom_margin = Cm(2.0)

normal = doc.styles["Normal"]
normal.font.name = "微软雅黑"
normal.font.size = Pt(10.5)
normal.font.color.rgb = INK
normal.paragraph_format.line_spacing = 1.45
normal.paragraph_format.space_after = Pt(6)

for level, size, color in ((1, 18, RED), (2, 13, GREEN)):
    style = doc.styles[f"Heading {level}"]
    style.font.name = "微软雅黑"
    style.font.size = Pt(size)
    style.font.bold = True
    style.font.color.rgb = color
    style.paragraph_format.space_before = Pt(14 if level == 1 else 10)
    style.paragraph_format.space_after = Pt(6)
    style._element.rPr.rFonts.set(qn("w:eastAsia"), "微软雅黑")

# Header / footer (cover header hidden later).
header = sec.header.paragraphs[0]
header.text = "粤遗 · 广东非遗数字地图    用户手册"
header.alignment = WD_ALIGN_PARAGRAPH.RIGHT
for run in header.runs:
    run.font.size = Pt(8)
    run.font.color.rgb = MUTED
    set_chinese(run)
footer = sec.footer.paragraphs[0]
footer.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = footer.add_run("粤遗用户手册 · 第 ")
run.font.size = Pt(8)
run.font.color.rgb = MUTED
set_chinese(run)
add_page_number(footer)
run = footer.add_run(" 页")
run.font.size = Pt(8)
run.font.color.rgb = MUTED
set_chinese(run)


def body(text, bold_lead=None, color=INK):
    p = doc.add_paragraph()
    if bold_lead:
        r = p.add_run(bold_lead)
        r.bold = True
        r.font.color.rgb = color
        set_chinese(r)
    r = p.add_run(text)
    r.font.color.rgb = color
    set_chinese(r)
    return p


def bullet(text):
    p = doc.add_paragraph(style="List Bullet")
    p.paragraph_format.space_after = Pt(3)
    r = p.add_run(text)
    set_chinese(r)
    return p


def steps(rows):
    table = doc.add_table(rows=0, cols=2)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = True
    for i, (head, text) in enumerate(rows, 1):
        row = table.add_row()
        cell_text(row.cells[0], str(i), bold=True, color=RED, size=10)
        cell_text(row.cells[1], text, size=9.5)
        shade(row.cells[0], PALE)
        for cell in row.cells:
            cell.vertical_alignment = 1
    doc.add_paragraph().paragraph_format.space_after = Pt(2)


def picture(path, caption, width=5.6):
    if not path.exists():
        return
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run().add_picture(str(path), width=Inches(width))
    c = doc.add_paragraph()
    c.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = c.add_run(caption)
    r.font.size = Pt(8.5)
    r.font.color.rgb = MUTED
    set_chinese(r)


def note(text):
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = table.rows[0].cells[0]
    shade(cell, PALE)
    cell_text(cell, text, size=9, color=GREEN)
    doc.add_paragraph().paragraph_format.space_after = Pt(2)


# Cover
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(80)
r = p.add_run("粤  遗")
r.bold = True
r.font.size = Pt(42)
r.font.color.rgb = RED
set_chinese(r)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("广东非遗数字地图")
r.font.size = Pt(20)
r.font.color.rgb = INK
set_chinese(r)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(30)
r = p.add_run("用 户 手 册")
r.bold = True
r.font.size = Pt(28)
r.font.color.rgb = GREEN
set_chinese(r)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("看见岭南，也看见手艺背后的日子")
r.font.size = Pt(11)
r.font.color.rgb = MUTED
set_chinese(r)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
p.paragraph_format.space_before = Pt(90)
r = p.add_run("版本 1.0    ·    2026 年 12 月")
r.font.size = Pt(9)
r.font.color.rgb = MUTED
set_chinese(r)

p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
r = p.add_run("适用：HarmonyOS NEXT 手机端")
r.font.size = Pt(9)
r.font.color.rgb = MUTED
set_chinese(r)
doc.add_page_break()

# Contents
doc.add_heading("目录", level=1)
contents = [
    ("01", "产品简介", "粤遗是什么、适合谁"),
    ("02", "安装与启动", "安装 HAP、首次打开"),
    ("03", "登录与账号", "验证码登录、密码登录、测试账号"),
    ("04", "首页", "推荐、我的关注、商城"),
    ("05", "搜索", "非遗搜索、关注搜索、商城搜索"),
    ("06", "地图", "四格分类、地点卡片、定位"),
    ("07", "短视频", "上下滑、关注、评论、关联入口"),
    ("08", "商城与购票", "筛选、商品详情、活动门票、购物车"),
    ("09", "我的", "证书、创作者中心、关怀模式"),
    ("10", "常见问题", "登录、网络、证书未解锁等"),
]
for num, title, desc in contents:
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(4)
    r = p.add_run(num + "  ")
    r.bold = True
    r.font.color.rgb = RED
    r.font.size = Pt(11)
    set_chinese(r)
    r = p.add_run(title)
    r.bold = True
    r.font.size = Pt(11)
    set_chinese(r)
    r = p.add_run("    " + desc)
    r.font.size = Pt(9)
    r.font.color.rgb = MUTED
    set_chinese(r)
doc.add_page_break()

# 01
doc.add_heading("01  产品简介", level=1)
body("粤遗是一款面向广东非遗的公益数字地图应用。它把非遗项目、工坊、活动、课程和短视频放在同一个入口里，帮助用户从“看见”走到“动手试一次”。")
body("你可以用它：")
for item in ["按地图寻找附近的非遗工坊和活动；", "看短视频，了解一项手艺的工序和故事；",
             "报名公益课程，记录学习进度；", "在商城查看成品、半成品、工具共享和材料；",
             "预约活动门票，查看入场码；", "把学习记录整理成纪念证书。"]:
    bullet(item)
note("粤遗是公益学习工具，不设考试、不排名，也不替代工坊的专业教学。")

# 02
doc.add_heading("02  安装与启动", level=1)
body("准备一台 HarmonyOS NEXT 手机，以及项目的 HAP 安装包。")
steps([
    ("安装", "把 entry-default-unsigned.hap 安装到手机。开发阶段可使用 DevEco Studio 或 hdc install 安装。"),
    ("启动", "在桌面找到“粤遗”图标，点击打开。首次启动会初始化本地数据，可能需要几秒。"),
    ("权限", "按提示允许相机、麦克风等权限。拒绝麦克风权限不影响文字浏览和地图使用。"),
])
note("如果使用模拟器：地图底图需要网络；实时语音识别在模拟器上不可用，请使用键盘语音或文字输入。")

# 03
doc.add_heading("03  登录与账号", level=1)
body("点击右上角“登录”，进入登录 / 注册页。页面支持两种方式：")
table = doc.add_table(rows=1, cols=2)
table.alignment = WD_TABLE_ALIGNMENT.CENTER
hdr = table.rows[0].cells
cell_text(hdr[0], "登录方式", bold=True, color=RGBColor(0xFF, 0xFF, 0xFF))
cell_text(hdr[1], "操作", bold=True, color=RGBColor(0xFF, 0xFF, 0xFF))
shade(hdr[0], "B5462F")
shade(hdr[1], "B5462F")
for mode, how in [("验证码登录", "输入手机号，点“获取验证码”，演示验证码为 123456。"),
                  ("密码登录", "输入手机号和密码，演示密码为 123456。")]:
    row = table.add_row()
    cell_text(row.cells[0], mode, bold=True)
    cell_text(row.cells[1], how)
doc.add_paragraph()
body("测试账号：")
note("手机号 13800138000    验证码 / 密码 123456")
body("未注册的手机号会自动创建新用户。登录后可以同步评论、打卡、群聊和创作者申请。")

# 04
doc.add_heading("04  首页", level=1)
body("首页分为三个二级栏：商城、我的关注、推荐。启动默认显示推荐。")
for item in ["推荐：轮播图、今天玩什么、AI 短剧、近期活动、附近工坊；",
             "我的关注：查看你关注的非遗项目，右侧显示关注数量；",
             "商城：购票、成品、半成品、工具共享和材料。"]:
    bullet(item)
picture(SHOTS / "173-home-sync.jpeg", "图 1  首页推荐", 5.5)
body("首页顶部搜索框会随当前二级栏变化：推荐显示“非遗搜索”，我的关注显示“搜索我的关注”，商城显示“搜索商品或工具”。")

# 05
doc.add_heading("05  搜索", level=1)
body("点击顶部搜索框进入搜索页。推荐页搜索非遗项目、工坊、活动和地点；我的关注只搜索已关注内容；商城只搜索当前分类的商品或活动。")
steps([
    ("输入", "在搜索框输入关键词，或点热点标题。"),
    ("查看", "搜索结果按“相关非遗 / 相关工坊 / 相关活动”分组。"),
    ("补充", "找不到时，可点“找到一处非遗的地点？快来补充”，提交新的非遗线索。"),
])
note("搜索框不会自动回填上一次的关键词，避免误搜。")

# 06
doc.add_heading("06  地图", level=1)
body("底部点“地图”。地图页顶部是演示底图，底部有搜索框和四格分类。")
for item in ["附近景点：永庆坊、陈家祠、沙面等；", "食宿：茶馆、民宿、餐饮；",
             "交通：地铁站、高铁站；", "游玩：晒莨场、砚坊、陈皮村等。"]:
    bullet(item)
body("点击地图上的圆点或分类地点，会弹出地点卡片；点“去这里”可把位置带到地图中心。点“搜索地点或工坊”可输入关键词定位。")
picture(SHOTS / "165-map-categories.jpeg", "图 2  地图与四格分类", 5.5)
note("当前底图为演示底图，不接正式地图 Key；定位精度仅用于功能展示。")

# 07
doc.add_heading("07  短视频", level=1)
body("在首页再次点击底部“首页 / 短视频”，进入竖屏短视频；再点一次回到首页。上下滑切换视频。")
for item in ["头像、昵称、关注、发送、评论在文案上方；", "点评论，视频缩到上半屏，下半屏显示评论列表；",
             "评论列表可上下滑，输入框在底部 TabBar 位置；", "每条视频只显示创作者留下的一个关联入口：位置、课程、购票或购物。"]:
    bullet(item)
picture(SHOTS / "162-video-chips-above.jpeg", "图 3  短视频与创作者关联入口", 5.5)
body("关联入口的文字最多显示 12 个字，超出以“...”结尾。点位置会带经纬度跳地图；点课程进入对应课程；点购票进入活动门票；点购物进入商品详情。")

# 08
doc.add_heading("08  商城与购票", level=1)
body("商城顶部有分类下拉：全部、购票、成品、半成品、工具共享、材料。选择后列表只显示对应类型。")
steps([
    ("购票", "在“购票活动”里点活动卡片，进入活动门票详情。选择免费 / ¥30 / ¥50，点“立即预约”。"),
    ("商品", "点成品或半成品卡片，进入商品详情；选择数量后点“加入购物车”或“立即购买”。"),
    ("购物车", "在商城点“购物车”，查看已加入的商品，点“移除”删除。"),
])
picture(SHOTS / "144-ticket-detail.jpeg", "图 4  活动门票详情：时间、地点与票价", 5.3)
note("预约成功后会生成入场码，在“我的 → 门票”查看。演示版不接真实支付。")

# 09
doc.add_heading("09  我的", level=1)
body("“我的”包含语言、信息提醒、关怀模式、门票、购物车、金额、物流、学习档案、我的证书、创作者中心、补充非遗、设置和退出登录。")
doc.add_heading("关怀模式", level=2)
body("开启后字体放大、简化提示，并可使用语音播报。适合长辈使用。顶部“关怀模式”可随时关闭。")
doc.add_heading("我的证书", level=2)
body("证书需要先完成课程学习，再提交课程作业。后台审核通过后，证书从灰色“学习中”恢复彩色并可查看。")
body("证书列表会显示：课程名 · 非遗工艺证书，以及毕业日期。")
doc.add_heading("创作者中心", level=2)
body("点“创作者中心”，填写创作方向并提交申请；后台审核通过后开放发布入口和创作数据。未通过时显示“未开放 / 审核中”。")
note("当前证书审核与创作者审核为演示流程；正式版需由后台管理员审核。")

# 10
doc.add_heading("10  常见问题", level=1)
faqs = [
    ("登录不上怎么办？", "确认手机号 11 位；验证码或密码为 123456；网络异常时可稍后重试。"),
    ("地图空白怎么办？", "地图底图需要网络，首次进入可能加载几秒；切到其他 Tab 再回来可重试。"),
    ("语音识别没反应？", "模拟器不支持实时语音，请使用真机或键盘麦克风；真机需要允许麦克风权限。"),
    ("证书为什么是灰的？", "证书需要完成课程学习、提交作业并通过审核；未完成时显示进度条。"),
    ("购物车商品对不上？", "请使用最新版本，商品 ID 已统一为后端 1–6；旧购物车会在升级后重置。"),
    ("为什么有些内容显示演示？", "项目为竞赛演示版，支付、短信、地图 Key、ASR 尚未接入正式服务。"),
]
for q, a in faqs:
    p = doc.add_paragraph()
    r = p.add_run("Q  " + q)
    r.bold = True
    r.font.color.rgb = RED
    set_chinese(r)
    p2 = doc.add_paragraph()
    r = p2.add_run("A  " + a)
    set_chinese(r)

doc.add_heading("使用建议", level=1)
for item in ["第一次使用，先在首页看一条短视频，再去地图找最近的工坊；",
             "给长辈使用时，先打开“关怀模式”；",
             "学习证书不是考试证书，重点是把课程和作业走完；",
             "遇到问题，优先检查网络和后端是否启动。"]:
    bullet(item)

# Save
doc.save(OUT)
print("saved", OUT, OUT.stat().st_size)
