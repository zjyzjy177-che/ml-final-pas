# 附录 C · 复现日志 / 实验记录

> 老师要求：每人每周/每次工作记录，写清“做了什么、用时多少、遇到什么问题、怎么解决”，日志须有日期/时间戳。
>
> **从 Day 1 开始记，不要最后补。** 每天至少一行；有 commit 的填 commit hash。

## 日志表

| 日期 | 成员 | 工作内容 | 用时 | 遇到的问题 | 解决方法 | 产出（文件 / commit） |
|---|---|---|---|---|---|---|
| 12/16 | 游政航 | Day1：检查 WSL2/CUDA、clone 官方 PAS、Windows 原生 GPU 冒烟（2 张，NFE=10） | 约 0.5h（WSL2 待重启后继续） | WSL 虚拟化未启用且无管理员；上游仓库缺 `solvers.py`；首次下载 checkpoint 后 `model_path=None` 报 `TypeError` | `wsl --install --no-distribution` 返回成功、待重启；仓库外临时空 stub 注入 `PYTHONPATH`；重跑一次用已下载的 checkpoint | `logs/day1_you.md`、`03_代码/our_changes/run_cifar10.sh` / （commit 待回填） |
| 12/16 | 高旻昊 | 装 WSL2 + 配 `.wslconfig` | 4h | 16GB 内存紧张 | 限制 WSL 内存 8GB | `logs/day1_gao.md` / `b2c3d4` |
| 12/16 | 张建宇 | 建 Git 仓库、README、日志模板 | 3h | — | — | `README.md` / `c3d4e5` |
| 12/16 | 曲慧怡 | 精读 3.1–3.3，写方法笔记 | 3h | PCA 基向量不理解 | 查教程 + 问组长 | `notes/method.md` / `d4e5f6` |
| 12/16 | 汪汝灵洁 | 装 WSL2 + CUDA（GPU3）；读 4.1–4.3，整理实验设置表 | 5h | — | — | `logs/day1_wang.md` / `e5f6a7` |
| 12/17 | 游政航 | 跑 DDIM baseline NFE=10 | 3h | 显存 OOM | batch 16→8 | `results/E1.csv` / `f6a7b8` |
| 12/17 | 高旻昊 | 跑 NFE=5 baseline | 2h | FID stats 路径不对 | 改 `ref_path` | `results/E3.csv` / `a7b8c9` |
| … | … | … | … | … | … | … |

## 填写说明

- **日期**：写实际日期，精确到天；同一天多次工作可写多行。
- **用时**：小时，粗估即可。
- **问题/解决**：写真实遇到的问题；没有问题写“—”。
- **产出**：文件路径、commit hash、图表名、报告章节。
- 每周日由组长检查一次，缺记录的提醒补。

## 统计（最后填）

| 成员 | 总用时 | 主要产出 | commit 数 |
|---|---|---|---|
| 张建宇 | 【待填】 | 【待填】 | 【待填】 |
| 曲慧怡 | 【待填】 | 【待填】 | 【待填】 |
| 游政航 | 【待填】 | 【待填】 | 【待填】 |
| 高旻昊 | 【待填】 | 【待填】 | 【待填】 |
| 汪汝灵洁 | 【待填】 | 【待填】 | 【待填】 |
