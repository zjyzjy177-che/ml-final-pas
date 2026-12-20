# 个人贡献声明

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 组号 | 张建宇 / 24281213 / 第 6 组 |
| 分工角色 | 组长 / 复现协议、结果汇总与 PPT |

## 我承担的分工任务

- 建 Git 仓库与目录规范，维护 README、环境说明、提交清单、分支管理。
- 制定复现协议：统一环境、seed、checkpoint、FID stats、算力记录。
- 汇总实验结果（日志 → CSV → 报告表/图），写 `summarize.py`、`plot_nfe.py`。
- 在 Mac M4 上做小规模独立复核（1k–5k 张，NFE=10），并用 CPU 独立重算一次 FID。
- **制作 14 页汇报 PPT（16:9，13 页内容 + 感谢页）与 7 分钟串讲安排**。
- 整合报告 Markdown/最终 PDF，统一格式、编号、参考文献。
- 最终打包 zip，核对 8 类提交材料；答辩开场/总结。

## 实际完成工作详述

> 实验完成后，把每条改成“我做了什么 + 产出文件/commit”。

- 【已完成】建立仓库结构、README、环境模板、分支与合并；commit 见 `git log`（如 `23a50ec`、`28c53a5`、`9cc48fa`、`a20fc42`、`f4de328`）。
- 【已完成】编写 `scripts/summarize.py`、`scripts/plot_nfe.py`，生成 `results/summary.csv`、`figures/nfe_fid.png`；commit `a20fc42`、`f4de328`。
- 【已完成】在 Mac M4 上完成 E12 小规模复核（1k 张，DDIM baseline，MPS，3m17s，FID 44.91），结果 `logs/mac_check.md`；commit `6c57497`、`54d810f`。
- 【已完成】E13：收到 E9/E11 统计量后跑 `fid_from_stats.py`，E9 **5.42420**（官方 5.42531）、E11 **4.35079**（官方 4.3516）；日志 `results/raw_logs/E13_zhang_cpu_fid.log`；commit `c93d454`。
- 【已完成】整合报告第 1–8 节与附录：2026-12-18 将曲慧怡的章节底稿（第 1–4 章、6.2 节）并入 `02_报告/报告初稿.md`，清理占位与注释并统一口径；commit `205a972`。最终 docx/PDF 等老师格式。
- 【已完成】14 页 PPT 与 PDF（`06_PPT与汇报/PAS_汇报.pptx`/`.pdf`，北交红模板，封面 + 12 页内容 + 感谢页）。
- 【待完成】最终 zip：`第6组_PAS_张建宇等.zip`。

## 遇到的问题与解决过程

- 问题：5 名成员分布在 4 台 Windows 机器和 1 台 Mac 上，上游仓库缺 `solvers.py` 导致入口脚本直接报错，各人环境版本不一，实验口径难统一。
- 解决：统一 PyTorch 2.3.1+cu121 环境与官方 commit hash（`ea6951b`），提供空 `solvers.py` stub 和 `run_cifar10.sh`；建立 `04_实验与日志/实验结果汇总表.md` 与原始日志规范，所有结果从 `results/raw_logs/` 逐条核对。
- 问题：Mac（MPS）跑官方脚本报 `nccl` 后端不可用；scipy 1.18 移除了 `sqrtm(..., disp=False)` 参数，FID 统计量复算出错。
- 解决：在 `scripts/mac_check.sh` 中把分布式后端改为 `gloo`、设备改为 MPS/CPU；给 `fid_from_stats.py` 加 try/except 兼容新旧 scipy，E13 在 CPU 上复算通过（E9 5.42420、E11 4.35079）。

## 自评贡献占比

**20%**（全组合计 100%）

签名：__________　　日期：2026-12-21
