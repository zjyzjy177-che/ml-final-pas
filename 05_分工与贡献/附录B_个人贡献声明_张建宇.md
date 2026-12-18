# 个人贡献声明

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 组号 | 张建宇 / 24281213 / 第 __ 组 |
| 分工角色 | 组长 / 复现协议、结果汇总与 PPT |

## 我承担的分工任务

- 建 Git 仓库与目录规范，维护 README、环境说明、提交清单、分支管理。
- 制定复现协议：统一环境、seed、checkpoint、FID stats、算力记录。
- 汇总实验结果（日志 → CSV → 报告表/图），写 `summarize.py`、`plot_nfe.py`。
- 在 Mac M4 上做小规模独立复核（1k–5k 张，NFE=10），并用 CPU 独立重算一次 FID。
- **制作 13 页汇报 PPT（16:9）与 7 分钟串讲安排**。
- 整合报告 Markdown/最终 PDF，统一格式、编号、参考文献。
- 最终打包 zip，核对 8 类提交材料；答辩开场/总结。

## 实际完成工作详述

> 实验完成后，把每条改成“我做了什么 + 产出文件/commit”。

- 【已完成】建立仓库结构、README、环境模板、分支与合并；commit 见 `git log`（如 `23a50ec`、`28c53a5`、`9cc48fa`、`a20fc42`、`f4de328`）。
- 【已完成】编写 `scripts/summarize.py`、`scripts/plot_nfe.py`，生成 `results/summary.csv`、`figures/nfe_fid.png`；commit `a20fc42`、`f4de328`。
- 【已完成】在 Mac M4 上完成 E12 小规模复核（1k 张，DDIM baseline，MPS，3m17s，FID 44.91），结果 `logs/mac_check.md`；commit `6c57497`、`54d810f`。
- 【待曲慧怡发统计量】E13：收到 `E9_PCA2_official_inception_stats.npz` 后跑 `fid_from_stats.py`，预期 FID ≈ 5.42420。
- 【已完成】整合报告第 1–8 节与附录（Markdown 初稿）；最终 docx/PDF 等老师格式。
- 【进行中】13 页 PPT 制作（`06_PPT与汇报/PAS_汇报.pptx`）。
- 【待完成】最终 zip：`第X组_PAS_张建宇等.zip`。

## 遇到的问题与解决过程

- 问题：【待填，例如“组员环境版本不一致，结果对不上”】。
- 解决：【待填，例如“统一 environment.yml + commit hash，重跑 baseline”】。
- 问题：【待填】。
- 解决：【待填】。

## 自评贡献占比

**20%**（全组合计 100%）

签名：__________　　日期：2026-12-__
