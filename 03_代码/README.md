# PAS 复现代码说明

> 官方仓库：<https://github.com/onefly123/PAS>
>
> 本目录只放**我们修改过的脚本/配置**和运行说明；完整代码请 clone 官方仓库到本目录：
>
> ```bash
> git clone https://github.com/onefly123/PAS.git pas-official
> ```
>
> 在报告中如实说明：**基于官方代码复现**，我们只修改了 `run.sh` 的 dataset/NFE/batch 等配置，没有改核心算法。

---

## 1. 环境

### 1.1 推荐方式：WSL2 + conda

```bash
# Windows 上先装 WSL2 + Ubuntu 22.04 + NVIDIA 驱动
nvidia-smi

git clone https://github.com/onefly123/PAS.git
cd PAS
conda env create -f environment.yml
conda activate pas
```

如果 `environment.yml` 装不上：

```bash
conda create -n pas python=3.9 -y
conda activate pas
pip install torch torchvision --index-url https://download.pytorch.org/whl/cu121
pip install pytorch-fid scipy numpy tqdm pillow
```

验证：

```bash
python -c "import torch; print(torch.__version__, torch.cuda.is_available())"
```

### 1.2 环境记录

把以下信息写进 `env/environment.yml` 或 `env/setup_notes.md`：

- GPU 型号 / 显存
- Windows 版本 / WSL2 版本 / Ubuntu 版本
- NVIDIA 驱动版本、CUDA 版本
- Python / PyTorch / torchvision 版本
- 官方仓库 commit hash
- 下载的 checkpoint 名称、FID stats 文件名

---

## 2. 数据与权重

| 文件 | 来源 | 放哪里 |
|---|---|---|
| CIFAR-10 预训练 checkpoint | 代码自动下载（EDM） | 按代码默认路径 |
| `cifar10-32x32.npz` | README 的 Google Drive 链接 | `./stats/` |

如果 checkpoint 下载失败，看 `run.sh` / `README` 里的链接手动下载；路径和文件名要与代码一致。

---

## 3. 运行

### 3.1 修改 `run.sh`

| 变量 | 改成 | 说明 |
|---|---|---|
| `DATASET_list` | `("cifar10")` | 只跑 CIFAR-10 |
| `get_pas_list` | `("no" "yes")` | 先 baseline，再 PAS |
| `NFE_list` | `(10)` | 先主结果；之后 `(5 10 20)` |
| `GPU_INDEX` | `0` | 单卡 |
| CIFAR 的 `BATCH_SIZE` | `16` | 8GB 显存；OOM 改 8 |

### 3.2 跑

```bash
bash run.sh
```

脚本会依次：

1. 生成 teacher trajectory（Heun，100 NFE，5k 条）；
2. 训练约 12 个坐标参数；
3. 采样 50k 张；
4. 算 FID。

输出在 `out/cifar10/<para_name>/`，FID 在日志最后。

### 3.3 快速检查（不要一上来跑 50k）

先改小采样数/少 seed 跑通流程，再跑正式 50k：

- 快速：10k 张，确认能出图、FID 脚本能跑；
- 正式：50k 张，写进报告。

### 3.4 我们的运行方式（游政航，feat/you-core）

上游 `ea6951b` 的 5 个入口脚本（`sample_by_pca.py`、`sample_by_pca_deis.py`、`search_by_pca.py`、`search_by_pca_deis.py`、`get_tea_traj.py`）第 11 行都有 `import solvers`，但官方仓库没有 `solvers.py`，直接运行会报 `ModuleNotFoundError: No module named 'solvers'`。CIFAR-10 路径实际使用的是 `pas_solvers` / `tea_solvers` / `plug_solvers`，`solvers` 这个名字在入口脚本中未被使用。因此我们新增空占位模块 `03_代码/our_changes/solvers.py`，不改官方仓库任何文件。

在 WSL2 的 `pas` 环境（`~/miniconda3/envs/pas`）下：

```bash
cd 03_代码/pas-official
bash ../our_changes/run_cifar10.sh              # 正式：baseline + PAS，各 50k，NFE=10，batch=16
RUN_STAGE=baseline bash ../our_changes/run_cifar10.sh  # 正式：只跑 E1 baseline（50k，get_pas=no）
RUN_STAGE=pas bash ../our_changes/run_cifar10.sh       # 正式：只跑 E2 PAS（50k，get_pas=yes）
QUICK_10K=1 bash ../our_changes/run_cifar10.sh  # 10k 快速检查：只跑 baseline（seeds 0-9999），输出到 out/cifar10/quick10k-*
```

- `run_cifar10.sh` 开头会自动把 `03_代码/our_changes` 加入 `PYTHONPATH`（无论脚本在 `our_changes/` 下运行，还是被复制到 `pas-official/` 后运行；找不到 `solvers.py` 会直接报错退出），不依赖临时目录。
- `RUN_STAGE=baseline|pas` 分阶段跑正式 50k（默认 `both`：先 baseline 后 PAS）；E1、E2 各自的 `para_name` 已包含 `get_pas` 标记，输出目录互不覆盖。
- `QUICK_10K=1` 只用于快速检查：只跑 `get_pas=no`（baseline），`seeds=0-9999`，`para_name` 加 `quick10k-` 前缀、输出目录单独，不会覆盖 50k 正式结果；**10k 结果不得当作正式结果写进报告**。
- 本机环境与实测记录见 `logs/day1_you.md`、`logs/day2_you.md`；首次运行会自动下载 checkpoint 到 `./src/cifar10/`，FID stats 在 `./stats/cifar10-32x32.npz`（都在被 `.gitignore` 忽略的 `pas-official/` 内，不进仓库）。

---

## 4. 我们修改/新增的文件

| 文件 | 说明 | 负责人 |
|---|---|---|
| `our_changes/solvers.py` | 空占位模块：上游 `ea6951b` 缺 `solvers.py` 但 5 个入口脚本 `import solvers`，由 `PYTHONPATH` 注入解决，不改官方仓库 | 游政航 |
| `our_changes/run_cifar10.sh` | 官方 `run.sh` 副本：`DATASET_list=("cifar10")`、`get_pas_list=("no" "yes")`、`NFE_list=(10)`、`GPU_INDEX=0`、CIFAR-10 `BATCH_SIZE=16`；开头固定 `PYTHONPATH=03_代码/our_changes`；`QUICK_10K=1` 切 10k baseline 快速检查 | 游政航 |
| `our_changes/run_pca_ablation.sh` | PCA 维数消融驱动脚本（E9/E11）：`PCA_NUM_LIST` 循环 PCA_num；`SKIP_TEACHER=1` 复用 teacher 轨迹（轨迹目录与 PCA_num 无关）；其余超参与 E1/E2 完全一致，保证可比；缺 `stats/cifar10-32x32.npz` 时给出下载命令 | 曲慧怡 |
| `our_changes/fid_recheck_qu.py` | FID 独立复核：用 `pytorch-fid 0.3.0` 的 InceptionV3 实现（区别于官方 `fid.py`）对同一批 50k 图片重算 FID，与官方实现对照，检验结果是否依赖特定实现 | 曲慧怡 |
| `our_changes/fid_from_stats.py` | 用 Inception 统计量（`mu`/`sigma` 的 `.npz`）复算 FID，只依赖 numpy 与 scipy，不需要 GPU 与图片，供 E13 的 CPU 复核使用；与官方 `fid.py` 在同一批样本上相差 0.0011 | 曲慧怡 |
| `our_changes/make_samples_fig.py` | 从 E1/E2 真实 50k 输出取固定 seeds 0–7 各 8 张，生成 `figures/samples.png`（2×8 对比）、`figures/samples_baseline.png`、`figures/samples_pas.png`（Pillow，中文用微软雅黑） | 游政航 |
| `scripts/summarize.py` | 读日志 → CSV → 表 | 张建宇 |
| `scripts/plot_nfe.py` | 画 NFE–FID 曲线 | 张建宇 |
| `scripts/plot_samples.py` | 拼采样图 | 汪汝灵洁 |
| `env/environment.yml` | 导出环境 | 张建宇 |
| `logs/` | 每人运行日志 | 全员 |

---

## 5. Git 规范

- 每人在自己的分支 `feat/<姓名>-<任务>` 上提交。
- commit message 格式：`feat(you): baseline DDIM NFE=10`。
- 每天至少 1 次 commit；报告/PPT/日志也要 commit。
- 最终 `git log --pretty=format:"%h %an %ad %s" --date=short > appendix/git_log.txt`。

---

## 6. 常见问题

| 问题 | 处理 |
|---|---|
| `CUDA out of memory` | `BATCH_SIZE=8`；先跑 10k 张 |
| `CUDA_VISIBLE_DEVICES` 不生效 | 用 WSL2；或在 PowerShell 设 `$env:CUDA_VISIBLE_DEVICES=0` |
| checkpoint 下载失败 | 手动下载到代码默认路径 |
| FID 和原文差很多 | 检查 stats 版本、checkpoint、NFE、采样数、seed |
| `environment.yml` 装不上 | 手动装 PyTorch + pytorch-fid |
