# Day 2 日志 · 张建宇（组长）

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-17 |
| 成员 | 张建宇（24281213） |
| 用时 | 约 1.5 小时 |

## 工作内容

- 合并成员分支到 `main`：
  - `feat/qu-method`（fc5608c）
  - `feat/you-core`（983d5cc）
  - `feat/gao-extension`（f13bb05）
  - `feat/wang-visual`（edeac3c）
  - 解决了 `04_实验与日志/附录C_复现日志_模板.md` 的冲突（保留曲慧怡、汪汝灵洁两人的行）。
- 核对核心实验结果：
  - E1 baseline 50k：**15.6841（15.68）**，原文 15.69；
  - E2 PAS 50k：**4.34921（4.35）**，原文 4.37；
  - 原始日志 `results/raw_logs/E1_you_baseline_50k.log`、`E2_you_pas_50k.log`。
- 写 `08_过程材料/Day2任务清单.md`、`logs/day2_wang.md`（两个问题：numpy 2.0.2、分工描述过期）。
- 写 `scripts/summarize.py`、`scripts/plot_nfe.py`、`scripts/mac_check.sh`。
- 报告 5.3 填 E1/E2 实际数字；5.4 差异分析初稿。

## 产出 / commit

- 合并 commit：`merge(qu)`、`merge(you)`、`merge(gao)`、`merge(wang)`
- 脚本：`scripts/summarize.py`、`scripts/plot_nfe.py`、`scripts/mac_check.sh`
- 结果：`results/summary.csv`（由 summarize.py 生成）
- 文档：`08_过程材料/Day2任务清单.md`、`logs/day2_wang.md`、本文件

## 明天（Day 3）计划

- Mac M4 跑 E12（1k–5k，NFE=10），写 `logs/mac_check.md`；
- 汇总 E3–E6（NFE 曲线）与 E9/E11（PCA 消融），画 `figures/nfe_fid.png`；
- 检查 E2b / E7 / E8 是否完成。
