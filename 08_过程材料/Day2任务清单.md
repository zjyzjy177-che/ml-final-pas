# Day 2 任务清单（2026-12-17）

> 状态：4 条成员分支已合并到 `main`；**核心复现 E1/E2 已完成**。
>
> E1 baseline 50k：**15.68**（原文 15.69）；E2 PAS 50k：**4.35**（原文 4.37）。

## 张建宇（组长）

- [x] 合并 `feat/qu-method`、`feat/you-core`、`feat/gao-extension`、`feat/wang-visual` 到 `main`，解决 `附录C_复现日志_模板.md` 的冲突（保留双方行）
- [x] 写 `scripts/summarize.py`、`scripts/plot_nfe.py`、`scripts/mac_check.sh`
- [x] 报告 5.3 填 E1/E2 实际数字；5.4 差异分析；5.7 复现结论
- [x] 准备 Mac E12 复核脚本（`scripts/mac_check.sh`）；**E12 实际运行放 Day 3**

## 游政航

- [x] E1 baseline 50k（15.68）与 E2 PAS 50k（4.35）已完成并登记
- [ ] 补 baseline vs PAS 采样图各 8 张 → `figures/samples_*.png`
- [ ] 协助高旻昊/汪汝灵洁配置 NFE/iPNDM（`METHOD_list`、`order`、`lpips`）

## 高旻昊

- [ ] NFE=5/10/20 的 DDIM vs PAS（E3–E6），先 10k 检查，再 50k 正式
- [ ] 结果写入结果表 E3–E6 + `logs/day2_gao.md` + 原始日志 `results/raw_logs/`
- 参考：`03_代码/our_changes/run_cifar10.sh`，改 `NFE_list=(5 10 20)`、`get_pas_list=("no" "yes")`

## 曲慧怡

- [ ] FID 独立复核（用已保存 50k 样本重算）
- [ ] PCA_num=2/4 消融（E9/E11）
- [ ] 报告 2–4 节 + 差异分析；更新 `logs/day2_qu.md`

## 汪汝灵洁

- [x] **先修 numpy**：你的环境是 `numpy 2.0.2`，`torch 2.3.1` 与 NumPy 2.x 不兼容（曲慧怡踩过）。先执行：
  ```bash
  pip install numpy==1.26.4
  python -c "import torch, numpy; print(torch.__version__, numpy.__version__)"
  ```
- [x] **改分工描述**：`notes/experiment.md` 已由组长改为“扩展 iPNDM（汪汝灵洁）；NFE 曲线（高旻昊）”，以最新 4 卡分工为准。
- [x] E2b 第二组 50k（换 seeds 区间并在日志记录）；iPNDM E7/E8（参考 `run_cifar10.sh`，改 `METHOD_list=(ipndm)`、`order=3`）
- [x] 采样图/方法流程图/PPT 草稿；结果表/日志（`figures/samples_ipndm_vs_pas.png`、`figures/pas_pipeline.png`、`figures/图注.md`；PPT 第 9/12 页全文 + 第 4/8/11/13 页数字）
- 具体批注见 `logs/day2_wang.md`
