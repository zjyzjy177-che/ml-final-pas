# Day 3 日志 · 张建宇（组长）

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-18 |
| 成员 | 张建宇（24281213） |
| 用时 | 约 1.5 小时 |

## 工作内容

- 合并 4 条成员分支到 `main`：
  - `feat/qu-method`（E9–E11、FID 复核、报告 2–4 / 6.2 节）
  - `feat/you-core`（采样图、差异分析、NFE/iPNDM 配置核对）
  - `feat/gao-extension`（E3–E6 NFE 曲线）
  - `feat/wang-visual`（E2b、E7/E8、图、PPT）
- 解决合并冲突：
  - `03_代码/README.md`：保留曲慧怡与游政航新增的文件行；
  - `04_实验与日志/附录C_复现日志_模板.md`：保留曲慧怡、高旻昊、汪汝灵洁各自的日志行。
- 核对 E3–E11、E2b 的原始日志 FID（均与结果表一致）：
  - E3 49.6486，E4 17.2585，E5 6.06416，E6 2.6393；
  - E2b 4.41942，E7 3.69289，E8 2.82699；
  - E9 5.42531，E10 5.09282，E11 4.3516。
- 更新 `scripts/summarize.py` 的 ID 识别（E3–E13），重跑生成 `results/summary.csv`。
- 重跑 `scripts/plot_nfe.py`，用 `results/nfe.csv` 生成完整 `figures/nfe_fid.png`。
- 报告 `02_报告/报告初稿.md`：
  - 6.1 NFE 表（5: 49.65/17.26；10: 15.68/4.35；20: 6.06/2.64）与图 3；
  - 6.2 方案 B PCA 维数消融（2/3/4 → 5.43/5.09/4.35）；
  - 6.3 分析（NFE、iPNDM、PCA 维数）；
  - 摘要、结论去掉扩展实验占位符。

## 还没完成的

- **E13**：曲慧怡的交接说明已合并，但 33.6MB 的 `E9_PCA2_official_inception_stats.npz` 还没发到 Mac；拿到后跑
  `python 03_代码/our_changes/fid_from_stats.py --stats <路径> --ref 03_代码/pas-official/stats/cifar10-32x32.npz`。
- 游政航的 `配置核对_NFE与iPNDM_游政航.md` 写在高/汪 push 之前，需补 5 分钟复核（高/汪的脚本现在已在 main）。
- 报告 Markdown 还需通读、补图表/参考文献格式（等老师格式再套 docx/PDF）。
