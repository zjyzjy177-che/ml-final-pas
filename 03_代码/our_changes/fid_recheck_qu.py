#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""FID 独立复核（曲慧怡 · feat/qu-method）

目的：官方 fid.py 用的是 EDM 自带的 InceptionV3 实现与 FID stats。
本脚本换一套实现（pytorch-fid 0.3.0 的 InceptionV3），对同一批 50k 采样图片
重算 FID，与官方 fid.py 的结果对照，检验复现数字是否依赖特定实现。

用法（WSL2，pas 环境）：
  python 03_代码/our_changes/fid_recheck_qu.py \
      --images 03_代码/pas-official/out/cifar10/<para_name> \
      --ref    03_代码/pas-official/stats/cifar10-32x32.npz \
      --device cuda

输出：终端打印 FID；同时把统计量存到 --save_stats 指定的 npz（默认不存）。
"""
import argparse
import glob
import os
import time

import numpy as np
import torch
from pytorch_fid.fid_score import (
    calculate_activation_statistics,
    calculate_frechet_distance,
)
from pytorch_fid.inception import InceptionV3


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--images", required=True, help="生成的图片目录（可含子目录）")
    ap.add_argument("--ref", required=True, help="参考统计量 npz（含 mu / sigma）")
    ap.add_argument("--batch", type=int, default=50)
    ap.add_argument("--device", default="cuda" if torch.cuda.is_available() else "cpu")
    ap.add_argument("--save_stats", default="", help="可选：把本实现算出的 mu/sigma 存成 npz")
    args = ap.parse_args()

    files = sorted(glob.glob(os.path.join(args.images, "**", "*.png"), recursive=True))
    if not files:
        raise SystemExit(f"ERROR: 在 {args.images} 下没有找到 png")
    print(f"[1/3] found {len(files)} png under {args.images}")
    print(f"      device={args.device} batch={args.batch}")

    t0 = time.time()
    model = InceptionV3([3], resize_input=True, normalize_input=False).to(args.device).eval()
    mu, sigma = calculate_activation_statistics(
        files, model, batch_size=args.batch, dims=2048, device=args.device, num_workers=2
    )
    print(f"[2/3] activation statistics done in {time.time() - t0:.1f}s")

    ref = dict(np.load(args.ref))
    fid = calculate_frechet_distance(mu, sigma, ref["mu"], ref["sigma"])
    print(f"[3/3] FID (pytorch-fid implementation) = {fid:.5f}")

    if args.save_stats:
        np.savez(args.save_stats, mu=mu, sigma=sigma)
        print(f"      stats saved to {args.save_stats}")


if __name__ == "__main__":
    main()
