# Day 2 日志 · 汪汝灵洁

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-17 |
| 成员 | 汪汝灵洁（24281020） |
| 分支 | `feat/wang-visual` |
| 机器 | 荣耀 MagicBook Pro 16，RTX 4060 Laptop 8GB |

## 组长批注：先处理这两个问题

1. **numpy 版本不兼容（先修再跑）**
   - 你 Day 1 记录的环境是 `numpy 2.0.2`；PyTorch 2.3.1 是按 NumPy 1.x 编译的，`import torch` / 运行 PAS 可能报：
     `A module that was compiled using NumPy 1.x cannot be run in NumPy 2.x`。
   - 曲慧怡日志里也踩过这个坑，她的解决是降级。
   - 先执行：
     ```bash
     pip install numpy==1.26.4
     python -c "import torch, numpy; print(torch.__version__, numpy.__version__)"
     ```
     期望看到 `2.3.1+cu121 1.26.4`。
2. **分工描述过期（已改，确认一下）**
   - `notes/experiment.md` 里原写“扩展 iPNDM（高旻昊）”，与最新 4 卡分工不一致；
   - 组长已改为：**扩展 iPNDM（汪汝灵洁）；NFE 曲线（高旻昊）**。以这个为准。

## 今日任务（Day 2）

- [ ] 修 numpy 后，先跑 10k 快速检查（DDIM，NFE=10，`get_pas=no`，seeds 0-9999）确认环境能出图、FID 能跑
- [ ] 跑 E2b：DDIM + PAS 第二组 50k（换一组 seeds，日志里记清楚区间；结果表 E2b）
- [ ] 跑 E7/E8：iPNDM（NFE=10）与 iPNDM + PAS（参考 `03_代码/our_changes/run_cifar10.sh`，改 `METHOD_list=(ipndm)`、`order=3`；先 10k 再 50k）
- [ ] 采样图/方法流程图（`figures/`）；PPT 草稿继续
- [ ] 每跑完一个实验：更新 `04_实验与日志/实验结果汇总表.md` + `附录C_复现日志_模板.md` + 原始日志 `results/raw_logs/`

## 遇到的问题与解决（待填）

| 问题 | 解决 |
|---|---|
| 【待填】 | 【待填】 |

## 产出 / commit（待填）

- 【待填】
