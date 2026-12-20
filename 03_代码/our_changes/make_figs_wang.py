# -*- coding: utf-8 -*-
"""汪汝灵洁 Day2 可视化：iPNDM baseline vs PAS 采样对照面板 + PAS 方法流程图。
只用 Pillow；按像素宽度自动折行，避免文字溢出。
"""
import os
from PIL import Image, ImageChops, ImageDraw, ImageFont

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(REPO, "03_代码", "pas-official", "out", "cifar10")
FIG = os.path.join(REPO, "figures")
os.makedirs(FIG, exist_ok=True)

E7 = "e7-cifar10-ipndm-heun-10-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3"
E8 = "e8-cifar10-ipndm-heun-10-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3"
FONT_CANDIDATES = [
    "/mnt/c/Windows/Fonts/msyh.ttc",
    "/System/Library/Fonts/Hiragino Sans GB.ttc",
    "/System/Library/Fonts/STHeiti Medium.ttc",
    "/System/Library/Fonts/Supplemental/Arial Unicode.ttf",
]


def font(size, bold=False):
    for path in FONT_CANDIDATES:
        if not os.path.exists(path):
            continue
        for index in ([1, 0] if bold else [0]):
            try:
                return ImageFont.truetype(path, size, index=index)
            except Exception:
                continue
        try:
            return ImageFont.truetype(path, size)
        except Exception:
            continue
    return ImageFont.load_default()


def sample_path(root, idx):
    return os.path.join(OUT, root, "%06d" % (idx // 1000 * 1000), "%06d.png" % idx)


def wrap(d, text, f, max_w):
    """按像素宽度折行（中文按字断，英文按词断）。"""
    lines, cur = [], ""
    for ch in text:
        if ch == "\n":
            lines.append(cur); cur = ""; continue
        trial = cur + ch
        if d.textlength(trial, font=f) <= max_w:
            cur = trial
        else:
            # 英文单词尽量不拆
            if ch.isalnum() and cur and cur[-1].isalnum():
                cut = cur.rfind(" ")
                if cut > len(cur) * 0.5:
                    lines.append(cur[:cut]); cur = cur[cut + 1:] + ch; continue
            lines.append(cur); cur = ch
    if cur:
        lines.append(cur)
    # 避免标点单独占一行
    if len(lines) > 1 and len(lines[-1]) <= 2 and not lines[-1][0].isalnum():
        lines[-2] += lines[-1]
        lines.pop()
    return lines


def make_panel(seeds, up=6, name="samples_ipndm_vs_pas.png"):
    tile = 32 * up
    pad, top, left = 16, 150, 340
    row_h = tile + 44
    w = left + len(seeds) * (tile + pad) + pad
    h = top + 3 * row_h + 150
    canvas = Image.new("RGB", (w, h), "white")
    d = ImageDraw.Draw(canvas)

    f_title, f_row, f_note = font(38, True), font(26, True), font(21)
    d.text((pad, 24), "CIFAR-10 采样对照：iPNDM baseline vs iPNDM + PAS", font=f_title, fill=(20, 20, 20))
    d.text((pad, 80), "NFE=10，50k 样本，同一 checkpoint、同一组 seed（0-49999）；每格 7× 最近邻放大",
           font=f_note, fill=(95, 95, 95))

    rows = [(E7, "iPNDM baseline", "FID 3.69", (45, 45, 45)),
            (E8, "iPNDM + PAS", "FID 2.83", (10, 120, 80))]

    for r, (root, label, sub, color) in enumerate(rows):
        y = top + r * row_h
        d.text((pad, y + tile // 2 - 34), label, font=f_row, fill=color)
        d.text((pad, y + tile // 2 + 2), sub, font=font(24), fill=(110, 110, 110))
        for c, s in enumerate(seeds):
            p = sample_path(root, s)
            if not os.path.exists(p):
                continue
            img = Image.open(p).convert("RGB").resize((tile, tile), Image.NEAREST)
            x = left + c * (tile + pad)
            canvas.paste(img, (x, y))
            d.rectangle([x - 1, y - 1, x + tile, y + tile], outline=(208, 208, 208))
            d.text((x + tile // 2 - 7, y + tile + 8), str(s), font=f_note, fill=(130, 130, 130))

    # 第三行：同一 seed 下的像素差异（按各图自身最大值归一化后放大），说明 PAS 改动落在哪里
    y = top + 2 * row_h
    d.text((pad, y + tile // 2 - 34), "修正量", font=f_row, fill=(150, 90, 20))
    d.text((pad, y + tile // 2 + 2), "|PAS − baseline| 归一化", font=font(20), fill=(130, 130, 130))
    stats = []
    for c, s in enumerate(seeds):
        pa, pb = sample_path(E7, s), sample_path(E8, s)
        if not (os.path.exists(pa) and os.path.exists(pb)):
            continue
        a = Image.open(pa).convert("RGB")
        b = Image.open(pb).convert("RGB")
        diff = ImageChops.difference(a, b)
        lo, hi = diff.getextrema()[0][0], max(ch[1] for ch in diff.getextrema())
        stats.append((s, lo, hi))
        k = 255.0 / max(1, hi)          # 归一到各自最大值，结构才看得见
        diff = diff.point(lambda v: min(255, int(v * k)))
        diff = diff.resize((tile, tile), Image.NEAREST)
        x = left + c * (tile + pad)
        canvas.paste(diff, (x, y))
        d.rectangle([x - 1, y - 1, x + tile, y + tile], outline=(208, 208, 208))
    print("diff max per seed:", stats)

    _cap = wrap(d, "读图提示：同 seed 上下配对只为隔离方法差异。实测 PAS 只改时间点 6、8（都在低噪声段），改动是低幅度、全图的：平均每像素 |Δ|≈1.4/255、97% 像素有微小变化、最大 Δ≤11/255；第三行已按各图自身最大值归一化，看的是“改在哪”不是“改多少”。", f_note, w - 2 * pad - 10)
    d.multiline_text((pad, h - 108), "\n".join(_cap), font=f_note, fill=(95, 95, 95), spacing=8)
    _unused = ()
    out = os.path.join(FIG, name)
    canvas.save(out)
    print("saved", out, canvas.size)


def make_flow(name="pas_pipeline.png"):
    BW, BH = 860, 132
    x0, pad = 36, 36
    W = 1560
    canvas_h = 130 + 6 * (BH + 34) + 70
    canvas = Image.new("RGB", (W, canvas_h), "white")
    d = ImageDraw.Draw(canvas)

    d.text((pad, 26), "PAS 复现流程（我们实际跑的链路）", font=font(40, True), fill=(20, 20, 20))
    d.text((pad, 82), "DDIM 与 iPNDM 只是采样器不同，前四步完全共用；E8 直接复用 E2b 的 teacher 轨迹，省 41 分钟",
           font=font(22), fill=(95, 95, 95))

    steps = [
        ((40, 70, 170), "① 预训练扩散模型（EDM CIFAR-10 VP）",
         "固定 checkpoint edm-cifar10-32x32-uncond-vp.pkl（212.8 MB），全程不训练模型。"),
        ((40, 70, 170), "② Teacher 轨迹（Heun，100 步 × 5000 条）",
         "高精度求解器给出的参考轨迹，作为离散化误差的“真值”；产物 705 MB，按 数据集-NFE-方法-种子 落盘。"),
        ((190, 60, 60), "③ 自适应搜索：逐时间点试修 + 阈值判定",
         "对每个时间点试修方向，比较不修与修正后的 L1 loss；改善超过阈值 τ=1e-4 才保留该点（DDIM 筛出 4/6/8，iPNDM 6/8）。"),
        ((120, 60, 190), "④ PCA 取方向基（k=4）",
         "对当前及历史输出方向 d 做 PCA（首基为当前归一化方向，再 Schmidt 正交化），得到低维正交基 U。"),
        ((170, 95, 40), "⑤ 搜索修正坐标（L1，Adam lr=1e-2，early stop）",
         "在通过判定的时间点优化 4 维坐标：L1 loss（学生一步后 vs teacher 对应状态），τ=1e-4。"),
        ((40, 115, 95), "⑥ 注入修正后采样 → 算 FID",
         "50k 张 32×32 PNG；官方 fid.py + cifar10-32x32.npz，与原文同口径。"),
    ]

    f_t, f_d = font(28, True), font(21)
    y = 130
    for accent, title, desc in steps:
        d.rounded_rectangle([x0, y, x0 + BW, y + BH], radius=14, fill=(250, 250, 253), outline=accent, width=3)
        d.text((x0 + 22, y + 14), title, font=f_t, fill=accent)
        lines = wrap(d, desc, f_d, BW - 44)
        d.multiline_text((x0 + 22, y + 60), "\n".join(lines[:2]), font=f_d, fill=(72, 72, 72), spacing=6)
        if y + BH + 34 < canvas_h - 150:
            ay = y + BH
            d.line([x0 + BW // 2, ay + 4, x0 + BW // 2, ay + 22], fill=(150, 150, 150), width=3)
            d.polygon([(x0 + BW // 2 - 9, ay + 22), (x0 + BW // 2 + 9, ay + 22), (x0 + BW // 2, ay + 32)],
                      fill=(150, 150, 150))
        y += BH + 34

    rx, ry, rw = 940, 130, 560
    d.rounded_rectangle([rx, ry, rx + rw, ry + 470], radius=16, fill=(247, 252, 249), outline=(10, 130, 90), width=3)
    d.text((rx + 24, ry + 16), "实测结果（RTX 4060 8GB，50k）", font=font(28, True), fill=(10, 130, 90))
    lines = [("DDIM baseline", "15.68", "原文 15.69"),
             ("DDIM + PAS", "4.35", "原文 4.37"),
             ("iPNDM baseline", "3.69", "原文 3.69"),
             ("iPNDM + PAS", "2.83", "原文 2.84")]
    yy = ry + 74
    for tag, val, ref in lines:
        d.text((rx + 24, yy + 6), tag, font=font(23), fill=(60, 60, 60))
        d.text((rx + 250, yy), val, font=font(34, True), fill=(20, 20, 20))
        d.text((rx + 370, yy + 10), ref, font=font(19), fill=(125, 125, 125))
        yy += 74
    d.text((rx + 24, ry + 386), "修正点：DDIM 4/6/8；iPNDM 6/8", font=font(20), fill=(90, 90, 90))
    d.text((rx + 24, ry + 416), "换一组 seed 波动 0.07 ＞ 与原文差 0.02", font=font(20), fill=(90, 90, 90))

    d.text((pad, canvas_h - 66),
           "注：①② 同一数据集/NFE 只需做一次；③④⑤ 是自适应搜索阶段，每个实验配置重跑；⑥ 为 50k 采样 + FID。",
           font=font(21), fill=(95, 95, 95))
    out = os.path.join(FIG, name)
    canvas.save(out)
    print("saved", out, canvas.size)


if __name__ == "__main__":
    make_panel([0, 1, 2, 3, 4, 5, 6, 7], up=7)
    make_flow()