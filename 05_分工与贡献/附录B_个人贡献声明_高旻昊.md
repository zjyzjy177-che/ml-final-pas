# 个人贡献声明

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 组号 | 高旻昊 / 24281004 / 第 6 组 |
| 分工角色 | NFE 曲线负责人 |

## 我承担的分工任务

- 在第二台 RTX 4060 8GB 上配置环境（`.wslconfig` 限制内存，避免 16GB 机器卡顿）。
- 跑 NFE=5/10/20 的 DDIM vs PAS 对比（E3–E6），产出 NFE–FID 曲线数据。
- 核对报告/PPT 里的 NFE 表（49.65/17.26、15.68/4.35、6.06/2.64）与图 3。

## 实际完成工作详述

> 实验完成后，把每条改成“我做了什么 + 产出文件/commit”。

- 【已完成】配置第二台 4060 环境，`.wslconfig` 设 memory=8GB、swap=8GB，torch 2.5.1+cu121；`env/wslconfig_gao.txt`、`logs/day1_gao.md`；commit `71fcc0e`。
- 【已完成】E3 NFE=5 baseline **49.6486**、E4 NFE=5 PAS **17.2585**、E5 NFE=20 baseline **6.06416**、E6 NFE=20 PAS **2.6393**；日志 `results/raw_logs/E3–E6`；`results/nfe.csv`；commit `ee015ae`、`2905e03`、`6c39654`、`2cfb566`。
- 【已完成】提供 NFE–FID 数据（`results/nfe.csv`），组长据此重画 `figures/nfe_fid.png`；报告 6.1 已填。
- 【已完成】`logs/day2_gao.md` 记录 10k 快速检查、E3–E6 耗时与问题。

## 遇到的问题与解决过程

- 问题：16GB 内存 + WSL2 容易卡死。
- 解决：`.wslconfig` 设 `memory=8GB`、`swap=8GB`，重启 WSL。
- 问题：首次运行缺 `click` 等依赖、Inception 权重首次下载。
- 解决：`pip install click tqdm requests psutil`；Inception 权重缓存后重跑通过。

## 自评贡献占比

**20%**（全组合计 100%）

签名：__________　　日期：2026-12-21
