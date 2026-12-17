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

## E12 试跑记录（2026-12-17）

- 已 clone 官方 PAS、生成 Mac 版 `sample_by_pca_mac.py`、patched `torch_utils/distributed.py` 为 gloo。
- checkpoint 下载：先单线程 30–70 KB/s 失败；改 8 线程分段并行（修了脚本里一个串行 bug）后成功，223,173,327 B，pickle 校验通过。
- **采样完成**：DDIM baseline（`get_pas=no`），1k 张，NFE=10，MPS，3m17s（125 batch，1.58s/batch）。
- **FID**：1k 张，`pytorch-fid` CPU（scipy 1.18 sqrtm 兼容 patch），**44.906383（约 44.91）**；1k 有限样本偏差大，不能与 50k 的 15.69/15.68 直接比。
- 备注：E12 是 **DDIM baseline**，不是 PAS；PAS 的 Mac 复核需另跑 teacher trajectory + 坐标搜索，暂未做。详见 `logs/mac_check.md`。

## 产出 / commit

- 合并 commit：`merge(qu)`、`merge(you)`、`merge(gao)`、`merge(wang)`
- 脚本：`scripts/summarize.py`、`scripts/plot_nfe.py`、`scripts/mac_check.sh`
- 结果：`results/summary.csv`（由 summarize.py 生成）
- 文档：`08_过程材料/Day2任务清单.md`、`logs/day2_wang.md`、本文件

## 明天（Day 3）计划

- Mac M4 跑 E12（1k–5k，NFE=10），写 `logs/mac_check.md`；
- 汇总 E3–E6（NFE 曲线）与 E9/E11（PCA 消融），画 `figures/nfe_fid.png`；
- 检查 E2b / E7 / E8 是否完成。
