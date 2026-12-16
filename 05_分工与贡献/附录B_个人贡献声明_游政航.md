# 个人贡献声明

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 组号 | 游政航 / 24281210 / 第 __ 组 |
| 分工角色 | 核心复现负责人 |

## 我承担的分工任务

- 在 RTX 4060 8GB 上装 WSL2 + CUDA + conda 环境，跑通官方 PAS 代码。
- 复现 DDIM baseline（NFE=10），得到 baseline FID。
- 复现 PAS（NFE=10），得到核心 FID（目标接近 4.37）。
- 记录环境、checkpoint、FID stats、batch、seed、训练/采样时间。
- 维护 `03_代码/README.md` 的运行说明。

## 实际完成工作详述

> 实验完成后，把每条改成“我做了什么 + 产出文件/commit”。

- 【待填】在 RTX 4060 8GB 上配置 WSL2 + CUDA + conda，跑通 `bash run.sh`；commit：`【待填】`。
- 【待填】完成 DDIM baseline NFE=10，FID = **【待填】**；日志 `results/raw_logs/E1.log`；commit：`【待填】`。
- 【待填】完成 PAS NFE=10，FID = **【待填】**；日志 `results/raw_logs/E2.log`；commit：`【待填】`。
- 【待填】记录环境/超参/算力到 `env/setup_notes.md`；commit：`【待填】`。
- 【待填】更新 `03_代码/README.md` 的复现步骤；commit：`【待填】`。

## 遇到的问题与解决过程

- 问题：【待填，例如“environment.yml 的 CUDA 版本和 4060 不匹配”】。
- 解决：【待填，例如“手动装 cu121 版 PyTorch”】。
- 问题：【待填，例如“50k 采样显存 OOM”】。
- 解决：【待填，例如“BATCH_SIZE 16→8，先跑 10k 再跑 50k”】。

## 自评贡献占比

**20%**（全组合计 100%）

签名：__________　　日期：2026-12-__
