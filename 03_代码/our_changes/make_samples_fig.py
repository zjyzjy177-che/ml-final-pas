#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""生成图 2 采样对比图（真实 E1/E2 50k 输出，seeds 0–7）。

取图口径（写入 logs/day2_you.md）：
- baseline 来自 E1: out/cifar10/cifar10-euler-heun-10-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3
- PAS      来自 E2: out/cifar10/cifar10-euler-heun-10-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3
- 每组固定取 seeds 0–7 共 8 张（文件 <seed//1000:06d>/<seed:06d>.png），不挑选、不重采样；
  两组同 seed 对应同初始噪声，可逐列对照。展示时 32×32 原图以最近邻放大 5 倍（160×160）。
输出：figures/samples.png（2×8 对比）、figures/samples_baseline.png、figures/samples_pas.png。
依赖：Pillow；中文字体使用 C:/Windows/Fonts/msyh.ttc（Windows）。
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

REPO = Path(__file__).resolve().parents[2]
OUT = REPO / "03_代码" / "pas-official" / "out" / "cifar10"
FIG = REPO / "figures"
PREFIX = "cifar10-euler-heun-10-yes-"
SUFFIX = "-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3"
RUNS = [
    ("DDIM baseline", "no", "15.68", "samples_baseline.png"),
    ("DDIM + PAS", "yes", "4.35", "samples_pas.png"),
]
SEEDS = list(range(8))
SCALE = 5
IMG = 32 * SCALE          # 160
GAP = 14
LEFT = 300
RIGHT = 32
FONT_REG = Path("C:/Windows/Fonts/msyh.ttc")
FONT_BOLD = Path("C:/Windows/Fonts/msyhbd.ttc")


def load_font(size, bold=False):
    for p in ([FONT_BOLD] if bold else []) + [FONT_REG, Path("C:/Windows/Fonts/simhei.ttf")]:
        try:
            return ImageFont.truetype(str(p), size)
        except Exception:
            continue
    return ImageFont.load_default()


def run_dir(get_pas):
    return OUT / f"{PREFIX}{get_pas}{SUFFIX}"


def load_samples(get_pas):
    d = run_dir(get_pas)
    samples = []
    for s in SEEDS:
        p = d / f"{s // 1000:06d}" / f"{s:06d}.png"
        if not p.is_file():
            raise FileNotFoundError(f"missing sample: {p}")
        im = Image.open(p).convert("RGB")
        if im.size != (32, 32):
            raise ValueError(f"expected 32x32, got {im.size}: {p}")
        samples.append((p, im))
    return samples


def paste_cell(canvas, draw, x, y, im):
    up = im.resize((IMG, IMG), Image.Resampling.NEAREST)
    canvas.paste(up, (x, y))
    draw.rectangle((x - 1, y - 1, x + IMG, y + IMG), outline="#888888", width=2)


def make_combined():
    w = LEFT + len(SEEDS) * IMG + (len(SEEDS) - 1) * GAP + RIGHT
    h = 556
    canvas = Image.new("RGB", (w, h), "white")
    draw = ImageDraw.Draw(canvas)
    title = "CIFAR-10 采样对比：DDIM baseline vs DDIM + PAS（NFE=10，seed 0–7）"
    draw.text((w // 2, 16), title, font=load_font(30, True), fill="#111111", anchor="ma")
    for i, s in enumerate(SEEDS):
        x = LEFT + i * (IMG + GAP)
        draw.text((x + IMG // 2, 66), f"seed {s}", font=load_font(19), fill="#333333", anchor="ma")
    for (name, get_pas, fid, _), y in zip(RUNS, (104, 338)):
        draw.text((22, y + 44), name, font=load_font(26, True), fill="#111111")
        draw.text((22, y + 84), f"FID {fid} · NFE=10", font=load_font(20), fill="#444444")
        draw.text((22, y + 116), "CIFAR-10 · 50k run", font=load_font(17), fill="#666666")
        for i, (_, im) in enumerate(load_samples(get_pas)):
            paste_cell(canvas, draw, LEFT + i * (IMG + GAP), y, im)
    footer = "来源：E1 / E2 真实 50k 采样输出（各取 seeds 0–7，未挑选）；32×32 原图以最近邻放大 5 倍显示"
    draw.text((w // 2, h - 36), footer, font=load_font(17), fill="#555555", anchor="ma")
    out = FIG / "samples.png"
    canvas.save(out)
    return out


def make_single(name, get_pas, fid, filename):
    left = 40
    w = left + len(SEEDS) * IMG + (len(SEEDS) - 1) * GAP + 40
    h = 300
    canvas = Image.new("RGB", (w, h), "white")
    draw = ImageDraw.Draw(canvas)
    title = f"{name} · CIFAR-10 · NFE=10 · FID {fid} · seeds 0–7"
    draw.text((w // 2, 14), title, font=load_font(27, True), fill="#111111", anchor="ma")
    y = 70
    for i, (_, im) in enumerate(load_samples(get_pas)):
        x = left + i * (IMG + GAP)
        paste_cell(canvas, draw, x, y, im)
        draw.text((x + IMG // 2, y + IMG + 8), f"seed {SEEDS[i]}", font=load_font(17), fill="#333333", anchor="ma")
    footer = "真实 50k 采样输出（未挑选）；32×32 原图以最近邻放大 5 倍显示"
    draw.text((w // 2, h - 28), footer, font=load_font(16), fill="#555555", anchor="ma")
    out = FIG / filename
    canvas.save(out)
    return out


def main():
    FIG.mkdir(parents=True, exist_ok=True)
    outputs = []
    for name, get_pas, fid, filename in RUNS:
        outputs.append(make_single(name, get_pas, fid, filename))
    outputs.insert(0, make_combined())
    for out in outputs:
        print(f"{out} ({out.stat().st_size} bytes)")
    for name, get_pas, _, _ in RUNS:
        print(f"source [{name}]: {run_dir(get_pas)}")
        for p, _ in load_samples(get_pas):
            print(f"  {p}")


if __name__ == "__main__":
    main()
