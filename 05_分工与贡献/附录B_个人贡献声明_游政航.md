# 个人贡献声明

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 组号 | 游政航 / 24281210 / 第 6 组 |
| 分工角色 | 核心复现负责人 |

## 我承担的分工任务

- 在 RTX 4060 8GB 上装 WSL2 + CUDA + conda 环境，跑通官方 PAS 代码。
- 复现 DDIM baseline（NFE=10），得到 baseline FID。
- 复现 PAS（NFE=10），得到核心 FID（目标接近 4.37）。
- 记录环境、checkpoint、FID stats、batch、seed、训练/采样时间。
- 维护 `03_代码/README.md` 的运行说明。

## 实际完成工作详述

> 实验完成后，把每条改成“我做了什么 + 产出文件/commit”。

- 【已完成】在 RTX 4060 8GB 上配置 WSL2 + CUDA + conda（torch 2.3.1+cu121），跑通官方 PAS 冒烟；`logs/day1_you.md`、`logs/day2_you.md`；commit `692a0d0`、`4964382`。
- 【已完成】E1 DDIM baseline NFE=10 50k：FID **15.6841（15.68）**；日志 `results/raw_logs/E1_you_baseline_50k.log`；commit `068f76a`。
- 【已完成】E2 PAS NFE=10 50k：FID **4.34921（4.35）**；日志 `results/raw_logs/E2_you_pas_50k.log`；commit `c205905`。
- 【已完成】记录环境/超参/算力到 `env/setup_notes.md`；补充 `solvers.py` stub + `run_cifar10.sh` 的 `PYTHONPATH`/`RUN_STAGE`；更新 `03_代码/README.md`；commit `7866c0d`、`20b135b`。
- 【已完成】生成 baseline/PAS 采样图 `figures/samples*.png`（各 8 张，seeds 0–7）并写差异分析/配置核对文档；commit `6e3d115`、`0cca1e8`。

## 遇到的问题与解决过程

- 问题：官方仓库缺 `solvers.py` 但入口脚本 `import solvers`。
- 解决：新增空 stub `03_代码/our_changes/solvers.py`，`run_cifar10.sh` 自动设置 `PYTHONPATH`，不改官方核心文件。
- 问题：首次下载 checkpoint 后 `model_path=None` 报 `TypeError`。
- 解决：再运行一次（checkpoint 已存在）即可；另外补装 `lpips` 解决 E2 导入问题。

## 自评贡献占比

**20%**（全组合计 100%）

签名：__________　　日期：2026-12-21
