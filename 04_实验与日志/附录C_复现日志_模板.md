# 附录 C · 复现日志 / 实验记录

> 老师要求：每人每周/每次工作记录，写清“做了什么、用时多少、遇到什么问题、怎么解决”，日志须有日期/时间戳。
>
> **从 Day 1 开始记，不要最后补。** 每天至少一行；有 commit 的填 commit hash。

## 日志表

| 日期 | 成员 | 工作内容 | 用时 | 遇到的问题 | 解决方法 | 产出（文件 / commit） |
|---|---|---|---|---|---|---|
| 12/16 | 游政航 | Day1：检查 WSL2/CUDA、clone 官方 PAS、Windows 原生 GPU 冒烟（2 张，NFE=10） | 约 0.5h（WSL2 待重启后继续） | WSL 虚拟化未启用且无管理员；上游仓库缺 `solvers.py`；首次下载 checkpoint 后 `model_path=None` 报 `TypeError` | `wsl --install --no-distribution` 返回成功、待重启；仓库外临时空 stub 注入 `PYTHONPATH`；重跑一次用已下载的 checkpoint | `logs/day1_you.md`、`03_代码/our_changes/run_cifar10.sh` / `692a0d0` |
| 12/16 | 游政航 | Day1 续：WSL2（Ubuntu 22.04）建 `pas` 环境（torch 2.3.1+cu121，CUDA 可用）；下载 FID stats；torchrun GPU 冒烟（2 张，NFE=10）；pytorch-fid 2 图冒烟 | 约 1h | WSL 直连下载约 250 KB/s 且访问不到 Windows 代理；官方 `environment.yml` 受 defaults 频道 ToS 阻断，且本机无 nvcc（flash-attn 需编译） | Windows 临时本机中继 18080→7890 仅作下载；按 AGENTS fallback 建 Python 3.9 环境；Linux wheel 在 Windows 预下载后 WSL 离线安装；冒烟 11.148s 出 2 张 32×32 图 | `logs/day1_you.md`、`03_代码/pas-official/stats/cifar10-32x32.npz`（本地忽略） / `4964382` |
| 12/16 | 游政航 | 固定 `solvers.py` 空占位到仓库、`run_cifar10.sh` 加 `PYTHONPATH` 与 `QUICK_10K=1` 开关、补 README；跑 10k baseline 快速检查（DDIM，NFE=10，batch=16，seeds 0-9999） | 约 0.5h（10k 实测 12m42s） | 全局 git 配的 127.0.0.1:7890 代理已关闭，首次 push 失败 | 用 `git -c http.proxy= -c https.proxy=` 直连 push 成功（未改全局配置）；WSL 下脚本直接跑通，RUN_RC=0 | `logs/day2_you.md`、`results/raw_logs/day2_you_10k_baseline.log`（10000 张，FID 17.6124，快速检查）/ `7866c0d`、`e8093dc` |
| 12/16 | 游政航 | 跑 E1 baseline 50k 正式结果（DDIM，NFE=10，get_pas=no，seeds 0-49999，batch=16，GPU 0） | 1h0m11s（采样 57m38s） | 无（仅 Pillow DeprecationWarning） | — | `results/raw_logs/E1_you_baseline_50k.log`（50000 张 32×32 PNG，FID 15.6841）/ `068f76a` |
| 12/16 | 游政航 | 跑 E2 PAS 50k 正式结果（DDIM，NFE=10，get_pas=yes，seeds 0-49999，batch=16，GPU 0；teacher trajectory + search_by_pca + PAS 采样 + fid.py） | 1h46m33s（teacher 38m24s + 采样 59m37s） | 首轮 import 缺 `lpips`；无其他报错 | 在 pas 环境 `pip install lpips`（0.1.4）后 E2 导入通过；官方代码未改 | `results/raw_logs/E2_you_pas_50k.log`（50000 张 32×32 PNG，FID 4.34921）/ `c205905` |
| 12/16 | 高旻昊 | 装 WSL2 + 配 `.wslconfig` | 4h | 16GB 内存紧张 | 限制 WSL 内存 8GB | `logs/day1_gao.md` / `b2c3d4` |
| 12/16 | 张建宇 | 建 Git 仓库、README、日志模板 | 3h | — | — | `README.md` / `c3d4e5` |
| 12/16 | 曲慧怡 | 精读 3.1–3.3，写方法笔记 | 3h | PCA 基向量不理解 | 查教程 + 问组长 | `notes/method.md` / `d4e5f6` |
| 12/16 | 曲慧怡 | 配 WSL2 + CUDA + PyTorch，clone PAS，写引言 | 3.5h | 清华镜像下大包限速 229 kB/s | 改用 pytorch 官方索引走 pypi.nvidia.com | `logs/day1_qu.md`、`notes/method.md`、`02_报告/sections/01_引言_曲慧怡.md` / `feat(qu): add WSL2 env notes and method notes` |
| 12/16 | 汪汝灵洁 | 装 WSL2 + CUDA（GPU3）；clone PAS；读 4.1–4.3，整理实验设置表；PPT 大纲草稿 | 3h | 镜像只有 35KB/s、断点续传把安装包下坏、WSL 内用不了 localhost 代理 | 换南大（conda）+ 华为云（pip）镜像；删半成品重下；放弃代理走镜像 | `logs/day1_wang.md`、`notes/experiment.md`、`PPT大纲_草稿.md` / `9fbcfec` |
| 12/17 | 游政航 | 跑 DDIM baseline NFE=10 | 3h | 显存 OOM | batch 16→8 | `results/E1.csv` / `f6a7b8` |
| 12/17 | 高旻昊 | 跑 NFE=5 baseline | 2h | FID stats 路径不对 | 改 `ref_path` | `results/E3.csv` / `a7b8c9` |
| 12/16 | 高旻昊 | 装 WSL2 + 配 `.wslconfig`（8GB 内存）；建 `pas` 环境（torch 2.5.1+cu121）；clone PAS 并跑通 import/GPU 冒烟 | 约3h | WSL 里 clone PAS 报 TLS 超时；conda 未接受条款 | 改用 Git Bash 克隆；`conda tos accept` 后重建环境 | `env/wslconfig_gao.txt`、`logs/day1_gao.md` / `71fcc0e` |
| 12/17 | 高旻昊 | Day2：按组长 E3–E6 分工写 `run_nfe_gao.sh`（NFE 5/20 × DDIM baseline/PAS 开关、10k 快速检查开关、环境/数据预检）；补装 `click` 等依赖；跑通 10k 快速检查并完成 E3（NFE=5 DDIM baseline 50k，FID 49.6486） | 约4h（E3 实测 41m31s） | 首次运行报 `ModuleNotFoundError: No module named 'click'`；FID 首次自动下载 Inception 权重约 95MB | `pip install click tqdm requests psutil` 后重跑通过；Inception 权重已缓存 `~/.cache/dnnlib`，无需手动下载 | `logs/day2_gao.md`、`03_代码/our_changes/run_nfe_gao.sh`、`results/raw_logs/E3_gao_baseline_50k.log`、`results/nfe.csv` / `ee015ae` |
| 12/17 | 高旻昊 | Day2：跑 E4（NFE=5 DDIM + PAS，50k，seeds 0-49999，batch 16）：teacher 轨迹（tea_NFE=100, tea_seeds=0-4999）→ `search_by_pca` → PAS 采样 → FID | 1h33m15s | 无报错（仅 NCCL/Pillow 无害警告） | — | `logs/day2_gao.md`、`results/raw_logs/E4_gao_pas_nfe5_50k.log`（50000 张，FID 17.2585）、`results/nfe.csv` / `2905e03` |
| 12/17 | 高旻昊 | Day2：跑 E6（NFE=20 DDIM + PAS，50k，seeds 0-49999，batch 32，RTX 4090 24GB）：teacher 轨迹（tea_NFE=100, tea_seeds=0-4999）→ `search_by_pca` → PAS 采样 → FID | 29m30s | 无报错（仅 NCCL/Pillow 无害警告） | — | `logs/day2_gao.md`、`results/raw_logs/E6_gao_pas_nfe20_50k.log`（50000 张，FID 2.6393）、`results/nfe.csv` / `2cfb566` |
| 12/17 | 高旻昊 | Day2：跑 E5（NFE=20 DDIM baseline，50k，seeds 0-49999，batch 32，RTX 4090 24GB）：`get_pas=no` 直接采样 → FID | 16m00s（采样 15m06s） | 无报错（仅 NCCL 进程组未 destroy 无害提示） | — | `logs/day2_gao.md`、`results/raw_logs/E5_gao_baseline_nfe20_50k.log`（50000 张，FID 6.06416）、`results/nfe.csv` / 6c39654 |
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
