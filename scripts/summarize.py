#!/usr/bin/env python3
"""从 results/raw_logs/*.log 提取 FID，生成 results/summary.csv 并打印表格。

用法（在仓库根目录）：
    python3 scripts/summarize.py
"""
import csv
import glob
import os
import re
from datetime import datetime

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOG_DIR = os.path.join(ROOT, "results", "raw_logs")
OUT_CSV = os.path.join(ROOT, "results", "summary.csv")

FID_PATTERNS = [
    r"Calculating FID\.\.\.\s*\n\s*([0-9]+(?:\.[0-9]+)?)",
    r"FID\s*:\s*([0-9]+(?:\.[0-9]+)?)",
    r"FID\s*=\s*([0-9]+(?:\.[0-9]+)?)",
]
START_RE = re.compile(r"start\s+(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})")
END_RE = re.compile(r"end\s+(\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2})")


def guess_id(filename: str) -> str:
    base = os.path.basename(filename)
    if "E1" in base:
        return "E1"
    if "E2b" in base:
        return "E2b"
    if "E2" in base:
        return "E2"
    if "10k" in base:
        return "Q1"
    return os.path.splitext(base)[0]


def parse_log(path: str):
    text = open(path, "r", encoding="utf-8", errors="ignore").read().replace("\r", "\n")
    fid = ""
    for pat in FID_PATTERNS:
        vals = re.findall(pat, text)
        if vals:
            fid = vals[-1]
            break
    start = START_RE.search(text)
    end = END_RE.search(text)
    elapsed_min = ""
    if start and end:
        try:
            t0 = datetime.strptime(start.group(1), "%Y-%m-%d %H:%M:%S")
            t1 = datetime.strptime(end.group(1), "%Y-%m-%d %H:%M:%S")
            elapsed_min = f"{(t1 - t0).total_seconds() / 60:.1f}"
        except ValueError:
            pass
    return {
        "id": guess_id(path),
        "log_file": os.path.relpath(path, ROOT),
        "fid": fid,
        "fid_2dp": f"{float(fid):.2f}" if fid else "",
        "start": start.group(1) if start else "",
        "end": end.group(1) if end else "",
        "elapsed_min": elapsed_min,
        "status": "OK" if fid else "NO_FID",
    }


def main():
    if not os.path.isdir(LOG_DIR):
        print(f"[summarize] 找不到日志目录：{LOG_DIR}")
        return
    paths = sorted(glob.glob(os.path.join(LOG_DIR, "*.log")))
    rows = [parse_log(p) for p in paths]
    os.makedirs(os.path.dirname(OUT_CSV), exist_ok=True)
    fields = ["id", "log_file", "fid", "fid_2dp", "start", "end", "elapsed_min", "status"]
    with open(OUT_CSV, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(rows)

    print(f"[summarize] {len(rows)} logs -> {os.path.relpath(OUT_CSV, ROOT)}")
    print("| ID | FID | 2dp | 耗时(min) | 日志 | 状态 |")
    print("|---|---|---|---|---|---|")
    for r in rows:
        print(f"| {r['id']} | {r['fid']} | {r['fid_2dp']} | {r['elapsed_min']} | {r['log_file']} | {r['status']} |")


if __name__ == "__main__":
    main()
