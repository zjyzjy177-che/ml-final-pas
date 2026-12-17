#!/usr/bin/env python3
"""读 results/nfe.csv，画 NFE–FID 曲线到 figures/nfe_fid.png。

results/nfe.csv 格式：
    nfe,ddim_fid,pas_fid
    5,,
    10,15.68,4.35
    20,,

用法（在仓库根目录）：
    python3 scripts/plot_nfe.py
"""
import csv
import os

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CSV_PATH = os.path.join(ROOT, "results", "nfe.csv")
OUT_PNG = os.path.join(ROOT, "figures", "nfe_fid.png")


def load():
    rows = []
    if not os.path.exists(CSV_PATH):
        return rows
    with open(CSV_PATH, newline="", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            try:
                nfe = int(r["nfe"])
            except (KeyError, ValueError):
                continue
            d = r.get("ddim_fid", "").strip()
            p = r.get("pas_fid", "").strip()
            rows.append((nfe, float(d) if d else None, float(p) if p else None))
    return sorted(rows)


def main():
    rows = load()
    ddim = [(n, d) for n, d, p in rows if d is not None]
    pas = [(n, p) for n, d, p in rows if p is not None]
    if len(ddim) + len(pas) < 2:
        print("[plot_nfe] 数据不足（至少要有 2 个点），先跑 E3–E6 并把 FID 填进 results/nfe.csv")
        return
    os.makedirs(os.path.dirname(OUT_PNG), exist_ok=True)
    plt.figure(figsize=(5.2, 3.6))
    if ddim:
        plt.plot([x for x, _ in ddim], [y for _, y in ddim], "o-", label="DDIM")
    if pas:
        plt.plot([x for x, _ in pas], [y for _, y in pas], "s-", label="DDIM + PAS")
    plt.xlabel("NFE")
    plt.ylabel("FID (lower is better)")
    plt.title("CIFAR-10: NFE vs FID")
    plt.legend()
    plt.grid(alpha=0.3)
    plt.tight_layout()
    plt.savefig(OUT_PNG, dpi=200)
    print(f"[plot_nfe] saved {os.path.relpath(OUT_PNG, ROOT)}")


if __name__ == "__main__":
    main()
