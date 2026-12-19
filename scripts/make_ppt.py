#!/usr/bin/env python3
# 基于“北交红色模板.pptx”生成 14 页汇报 PPT（封面 + 12 页内容 + 结尾）
# 用法（仓库根目录）：python3 scripts/make_ppt.py
import os
import shutil
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEMPLATE = "/Users/zhangjianyu/Desktop/其他文件/杂七杂八/北交红色模板.pptx"
OUT = os.path.join(ROOT, "06_PPT与汇报", "PAS_汇报.pptx")
FIG = os.path.join(ROOT, "figures")
LOGO = os.path.join(ROOT, "06_PPT与汇报", "bjtu_logo.png")
RED = RGBColor(0x86, 0x1B, 0x11)      # 模板顶栏取色 (134,27,17)
DARK = RGBColor(0x1F, 0x23, 0x28)
GREY = RGBColor(0x57, 0x60, 0x6A)
LIGHT = RGBColor(0xFA, 0xF3, 0xF1)
WHITE = RGBColor(255, 255, 255)

prs = Presentation(TEMPLATE)
blank = prs.slide_layouts[6]

# ---- 保留封面(1)和结尾(14)，删除模板中间 2–13 页 ----
xml_slides = prs.slides._sldIdLst
slides = list(xml_slides)
closing_slide = prs.slides[13]  # 原第 14 页对象，先拿到
for sld in slides[1:13]:
    rId = sld.rId
    prs.part.drop_rel(rId)
    xml_slides.remove(sld)
closing = list(xml_slides)[-1]  # 原第 14 页
xml_slides.remove(closing)      # 先摘掉，最后再加回

cover = prs.slides[0]


def iter_shapes(shapes):
    for sh in shapes:
        yield sh
        if sh.shape_type == 6:  # group
            yield from iter_shapes(sh.shapes)


def find_text_shape(slide, needle):
    for sh in iter_shapes(slide.shapes):
        if sh.has_text_frame and needle in sh.text_frame.text:
            return sh
    return None


def set_text_keep_style(shape, text, size=None, bold=None, color=None):
    tf = shape.text_frame
    p = tf.paragraphs[0]
    # 保留第一个 run 的样式，清掉其余 run / 段落
    for extra in list(tf.paragraphs[1:]):
        extra._p.getparent().remove(extra._p)
    runs = list(p.runs)
    if runs:
        r = runs[0]
        for rr in runs[1:]:
            rr._r.getparent().remove(rr._r)
    else:
        r = p.add_run()
    r.text = text
    if size is not None:
        r.font.size = Pt(size)
    if bold is not None:
        r.font.bold = bold
    if color is not None:
        r.font.color.rgb = color


# ---- 封面改字 ----
sh = find_text_shape(cover, "答辩主题")
if sh:
    set_text_keep_style(sh, "PAS：用约 10 个参数校正扩散采样", size=26, bold=True, color=WHITE)
sh = find_text_shape(cover, "北京交通大学答辩用演示模板")
if sh:
    set_text_keep_style(sh, "Diffusion Sampling Correction via Approximately 10 Parameters\nICML 2025 · 机器学习 I 期末大作业", size=13, color=WHITE)
sh = find_text_shape(cover, "20xx/xx/xx")
if sh:
    set_text_keep_style(sh, "2026.12", size=14, color=WHITE)
sh = find_text_shape(cover, "演讲人")
if sh:
    set_text_keep_style(sh, "第6组：张建宇 等", size=12, color=WHITE)

# 去掉模板装饰文字，避免和我们的副标题/感谢重叠
for _sl, _needle in [(cover, "Presentation"), (closing_slide, "Thank you")]:
    _sh = find_text_shape(_sl, _needle)
    if _sh is not None:
        _sh._element.getparent().remove(_sh._element)

# ---- 结尾改字 ----
# closing_slide 已在删除前拿到
sh = find_text_shape(closing_slide, "北京交通大学答辩用演示模板")
if sh:
    set_text_keep_style(sh, "请各位老师批评指正", size=18, color=WHITE)
sh = find_text_shape(closing_slide, "20xx/xx/xx")
if sh:
    set_text_keep_style(sh, "2026.12", size=14, color=WHITE)
sh = find_text_shape(closing_slide, "演讲人")
if sh:
    set_text_keep_style(sh, "第6组 · PAS 复现", size=12, color=WHITE)


# ---- 内容页通用底层 ----
def add_base(title, page, total=14):
    s = prs.slides.add_slide(blank)
    bar = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, 0, 0, prs.slide_width, Inches(1.02))
    bar.fill.solid(); bar.fill.fore_color.rgb = RED; bar.line.fill.background()
    tb = s.shapes.add_textbox(Inches(0.54), Inches(0.2), Inches(10.0), Inches(0.64))
    p = tb.text_frame.paragraphs[0]
    r = p.add_run(); r.text = title
    r.font.size = Pt(25); r.font.bold = True; r.font.color.rgb = WHITE; r.font.name = "Microsoft YaHei"
    if os.path.exists(LOGO):
        s.shapes.add_picture(LOGO, Inches(10.68), Inches(0.2), Inches(2.45), Inches(0.63))
    # 底部分隔线 + 校训/页码
    line = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0.5), Inches(6.78), Inches(12.33), Pt(1))
    line.fill.solid(); line.fill.fore_color.rgb = RGBColor(0xC9, 0xA3, 0xA0); line.line.fill.background()
    ft = s.shapes.add_textbox(Inches(0.5), Inches(6.86), Inches(9.5), Inches(0.3))
    p = ft.text_frame.paragraphs[0]
    r = p.add_run(); r.text = "饮水思源 爱国荣校  ·  PAS（ICML 2025）  ·  第6组"
    r.font.size = Pt(9); r.font.color.rgb = GREY; r.font.name = "Microsoft YaHei"
    pn = s.shapes.add_textbox(Inches(11.6), Inches(6.86), Inches(1.2), Inches(0.3))
    p = pn.text_frame.paragraphs[0]; p.alignment = PP_ALIGN.RIGHT
    r = p.add_run(); r.text = f"{page}/{total}"
    r.font.size = Pt(9); r.font.color.rgb = GREY; r.font.name = "Microsoft YaHei"
    return s


def add_text(s, lines, left=0.7, top=1.3, width=11.9, height=5.2, size=20,
             color=DARK, line_spacing=1.25):
    tb = s.shapes.add_textbox(Inches(left), Inches(top), Inches(width), Inches(height))
    tf = tb.text_frame; tf.word_wrap = True; tf.vertical_anchor = MSO_ANCHOR.TOP
    for i, line in enumerate(lines):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.space_after = Pt(7); p.line_spacing = line_spacing
        r = p.add_run(); r.text = line
        r.font.size = Pt(size); r.font.color.rgb = color; r.font.name = "Microsoft YaHei"
    return tb


def add_image(s, path, left, top, width, height):
    im = Image.open(path); iw, ih = im.size
    scale = min(width / iw, height / ih)
    w, h = iw * scale, ih * scale
    s.shapes.add_picture(path, Inches(left + (width - w) / 2), Inches(top + (height - h) / 2), Inches(w), Inches(h))


def add_table(s, data, left, top, width, height, col_widths=None, font_size=15):
    rows, cols = len(data), len(data[0])
    shape = s.shapes.add_table(rows, cols, Inches(left), Inches(top), Inches(width), Inches(height))
    table = shape.table
    if col_widths:
        tot = sum(col_widths)
        for i, w in enumerate(col_widths):
            table.columns[i].width = Inches(width * w / tot)
    for r in range(rows):
        for c in range(cols):
            cell = table.cell(r, c)
            cell.text = str(data[r][c])
            for p in cell.text_frame.paragraphs:
                p.alignment = PP_ALIGN.CENTER
                for run in p.runs:
                    run.font.size = Pt(font_size); run.font.name = "Microsoft YaHei"
                    run.font.bold = (r == 0)
                    run.font.color.rgb = WHITE if r == 0 else DARK
            cell.fill.solid()
            cell.fill.fore_color.rgb = RED if r == 0 else (LIGHT if r % 2 == 0 else WHITE)
    return table


def add_box(s, text, left, top, width, height, fill=LIGHT, size=20, bold=True, color=RED):
    shp = s.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(left), Inches(top), Inches(width), Inches(height))
    shp.fill.solid(); shp.fill.fore_color.rgb = fill
    shp.line.color.rgb = RED; shp.line.width = Pt(1)
    tf = shp.text_frame; tf.word_wrap = True
    p = tf.paragraphs[0]; p.alignment = PP_ALIGN.CENTER
    r = p.add_run(); r.text = text
    r.font.size = Pt(size); r.font.bold = bold; r.font.color.rgb = color; r.font.name = "Microsoft YaHei"


# ---- 2 问题 ----
s = add_base("问题：扩散模型采样慢", 2)
add_text(s, ["• 扩散模型从纯噪声开始，一步步去噪生成图像",
             "• 每去噪一次 = 1 步（NFE）",
             "• 传统几百到上千步；少步（NFE=10）时误差累积，FID 变差",
             "• 例：CIFAR-10 上 DDIM 10 步 FID = 15.69，比较差"], size=21)
add_box(s, "想快，但快了就糊", 3.0, 5.55, 7.3, 0.8, size=23)

# ---- 3 相关方法与定位 ----
s = add_base("现有方法与 PAS 的定位", 3)
add_box(s, "Training-free\nDDIM / DPM-Solver / iPNDM\n不训练；低 NFE 误差大", 0.7, 1.5, 5.4, 2.4, fill=LIGHT, size=17, bold=False, color=DARK)
add_box(s, "Training-based\n蒸馏 / Consistency\n效果好；训练贵、参数多", 7.2, 1.5, 5.4, 2.4, fill=LIGHT, size=17, bold=False, color=DARK)
add_box(s, "PAS：只学约 10 个参数，不改模型", 2.5, 4.55, 8.3, 0.95, size=22)
add_text(s, ["不改模型，只在快速采样器旁边加一个小方向盘"], left=1.2, top=5.75, width=11.0, height=0.6, size=18, color=GREY)

# ---- 4 方法总览 ----
s = add_base("方法总览：PCA 找方向 → 学坐标 → 弯道修正", 4)
add_image(s, os.path.join(FIG, "pas_pipeline.png"), 0.5, 1.2, 7.5, 5.4)
add_text(s, ["• 预训练扩散模型",
             "• 采样轨迹 → PCA 低维基 U",
             "• 只学坐标 C（约 10 个）",
             "• 修正方向 d = U C^T",
             "• 只在 S 形高曲率区间修正",
             "• 不改模型、不改 solver，即插即用"], left=8.2, top=1.35, width=4.7, height=5.2, size=18)

# ---- 5 PCA + 坐标 ----
s = add_base("PCA 低维 + 坐标学习", 5)
add_text(s, ["• 一条完整采样轨迹：前 3 个主成分 ≈ 100% 方差",
             "• 不同样本子空间不同，但轨迹几何形状高度一致",
             "• 方向 d = U C^T：U 是 PCA 基（固定），C 是可学坐标",
             "• 只学 C，不学高维网络 → 参数少、训练快"], size=21)
add_box(s, "高维图片，低维轨迹", 3.3, 5.6, 6.7, 0.8, size=23)

# ---- 6 自适应搜索 ----
s = add_base("自适应搜索：为什么只有约 10 个参数", 6)
add_text(s, ["• 累积误差是 S 形：开头/结尾直，中间弯",
             "• 只在曲率大的区间修正；直线区间不修",
             "• 参数量从 4N 压到约 10–12 个",
             "• 消融：去掉 adaptive search（PAS-AS）FID 甚至比 DDIM 差"], size=21)
add_box(s, "直路不打方向盘，弯道才打", 3.0, 5.55, 7.3, 0.8, size=23)

# ---- 7 实验设置 ----
s = add_base("实验设置", 7)
data = [["项目", "设置"],
        ["数据集", "CIFAR-10 32×32"],
        ["采样器", "DDIM"],
        ["NFE", "10（主结果）；5/10/20（曲线）"],
        ["采样数", "50,000（FID 正式）"],
        ["Teacher", "Heun，100 NFE，5k 条轨迹"],
        ["训练", "L1 loss，lr=1e-2，tol=1e-4"],
        ["硬件", "RTX 4060 Laptop 8GB（主实验）"]]
add_table(s, data, 1.4, 1.35, 10.5, 4.9, col_widths=[3, 7], font_size=17)

# ---- 8 核心结果 ----
s = add_base("核心结果：CIFAR-10，DDIM，NFE=10", 8)
data = [["方法", "NFE", "原文 FID", "我们 FID", "差异"],
        ["DDIM baseline", "10", "15.69", "15.68", "−0.01"],
        ["DDIM + PAS", "10", "4.37", "4.35", "−0.02"]]
add_table(s, data, 0.9, 1.45, 11.5, 2.2, col_widths=[3.5, 1.2, 2.0, 2.0, 1.5], font_size=20)
add_text(s, ["• 50,000 张采样、seed 0、官方 fid.py + 官方 stats",
             "• E1 baseline：15.6841；E2 PAS：4.34921",
             "• PAS 仅需 12 个参数；单张 RTX 4060：E1 1h0m11s，E2 1h46m33s"], left=0.9, top=4.15, width=11.5, height=2.0, size=18)
add_box(s, "10 步采样，FID 从 15.69 降到 4.37", 2.2, 6.0, 8.9, 0.7, size=20)

# ---- 9 采样图 ----
s = add_base("采样图：baseline vs PAS（各 8 张，seeds 0–7）", 9)
add_image(s, os.path.join(FIG, "samples.png"), 0.5, 1.2, 8.5, 5.3)
add_text(s, ["• 同一 seed 对应同一初始噪声",
             "• 上行 DDIM，下行 DDIM+PAS",
             "• 肉眼差别小，但 FID 15.68→4.35",
             "• 固定 seeds 未挑选"], left=9.15, top=1.5, width=3.8, height=4.8, size=17)

# ---- 10 NFE 曲线 ----
s = add_base("NFE–FID 曲线：NFE 越小，提升越大", 10)
add_image(s, os.path.join(FIG, "nfe_fid.png"), 0.5, 1.2, 6.8, 5.4)
add_text(s, ["• NFE=5：49.65 → 17.26",
             "• NFE=10：15.68 → 4.35",
             "• NFE=20：6.06 → 2.64",
             "• 不是靠增加步数，是修少步方向误差"], left=7.55, top=1.6, width=5.3, height=4.6, size=19)

# ---- 11 扩展实验 ----
s = add_base("扩展实验：iPNDM + PAS 与 PCA 维数消融", 11)
data = [["方法", "原文 FID", "我们 FID", "差异"],
        ["iPNDM", "3.69", "3.69", "−0.003"],
        ["iPNDM + PAS", "2.84", "2.83", "−0.013"]]
add_table(s, data, 0.8, 1.4, 6.0, 1.8, col_widths=[2.4, 1.5, 1.5, 1.2], font_size=16)
data2 = [["PCA_num", "NFE=10 FID"],
         ["2", "5.43"],
         ["3", "5.09"],
         ["4", "4.35"]]
add_table(s, data2, 7.1, 1.4, 5.3, 2.3, col_widths=[2, 3], font_size=16)
add_text(s, ["• iPNDM 只修正时间点 6、8（DDIM 为 4、6、8）",
             "• baseline 越强，可纠正的误差越少",
             "• PCA 2→3→4 单调下降，4 个基最好",
             "• E11 与 E2 差 0.0024，说明给定 seed 下稳定"], top=4.1, height=2.5, size=18)

# ---- 12 差异与局限 ----
s = add_base("差异分析与局限", 12)
add_text(s, ["• 原文 vs 我们：15.69→15.68（−0.01）；4.37→4.35（−0.02）",
             "• 换一组 50k seeds（E2b）PAS = 4.42，波动 +0.07 → ±0.02 在噪声内",
             "• 局限 1：理论是启发式，不是严格证明",
             "• 局限 2：主要指标 FID，缺人工评价/下游任务",
             "• 局限 3：坐标对数据集有依赖，换数据集要重训",
             "• 局限 4：FID 本身有方差，单 seed 需谨慎"],
         size=19, line_spacing=1.35)

# ---- 13 结论 + 分工 ----
s = add_base("结论 + 分工", 13)
add_text(s, ["• PAS 用 PCA 找低维子空间，只学约 10 个参数",
             "• 在弯道修正快速采样器，即插即用",
             "• CIFAR-10 10 步 FID：15.69 → 4.37；我们复现 15.68 → 4.35",
             "• 分工：曲慧怡（方法+PCA 消融）/ 游政航（核心复现）/",
             "   高旻昊（NFE 曲线）/ 汪汝灵洁（iPNDM+可视化+PPT 素材）/",
             "   张建宇（整合 + Mac 复核 + PPT）",
             "• 反思：最大困难是环境与 FID 对齐，不是算法"], size=18, line_spacing=1.3)

# 把结尾页加回最后
xml_slides.append(closing)

os.makedirs(os.path.dirname(OUT), exist_ok=True)
prs.save(OUT)
print("saved", OUT, "slides", len(prs.slides))
