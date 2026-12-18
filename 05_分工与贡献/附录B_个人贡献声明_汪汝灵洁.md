# 个人贡献声明

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 组号 | 汪汝灵洁 / 24281020 / 第 __ 组 |
| 分工角色 | GPU3 扩展 / 可视化 / 日志 |

## 我承担的分工任务

- 在 RTX 4060 8GB 上配置 WSL2 + CUDA + PAS 环境（GPU3）。
- 跑 PAS NFE=10 第二组 50k（E2b），验证结果稳定性。
- 跑 iPNDM / iPNDM+PAS（E7/E8），验证 PAS 可套到另一个 solver。
- 整理采样图、方法流程图、NFE–FID 曲线排版与图注。
- 提供 PPT 图/图注/讲稿素材；汇总复现日志与附录。最终 PPT 由张建宇制作。

## 实际完成工作详述

> 实验完成后，把每条改成“我做了什么 + 产出文件/commit”。

- 【已完成】配置 GPU3 的 WSL2 + CUDA + PAS 环境；`logs/day1_wang.md`、`logs/day2_wang.md`；commit `9fbcfec`、`edeac3c`。
- 【已完成】E2b 第二组 50k，FID **4.42**（原始 4.41942）；`results/raw_logs/E2b_wang_pas_50k_seed2.log`；commit `a095285`。
- 【已完成】E7 iPNDM **3.69**、E8 iPNDM+PAS **2.83**；`results/raw_logs/E7_*.log`、`E8_*.log`；commit `3a45a9a`、`55bb0eb`。
- 【已完成】`figures/samples_ipndm_vs_pas.png`、`figures/pas_pipeline.png`、`figures/图注.md`；commit `69f4682`、`c57e200`。
- 【已完成】提供 PPT 第 4/8/9/11/12/13 页图/数字/讲稿素材；commit `c57e200`、`406e75c`。
- 【已完成】汇总复现日志与附录 A–D 相关行。

## 遇到的问题与解决过程

- 问题：【待填，例如“采样图尺寸/排版不统一”】。
- 解决：【待填，例如“统一 4×2 网格、同一分辨率”】。
- 问题：【待填，例如“PPT 7 分钟讲不完”】。
- 解决：【待填，例如“删掉背景细节，每页只留 1 个结论”】。

## 自评贡献占比

**20%**（全组合计 100%）

签名：__________　　日期：2026-12-__
