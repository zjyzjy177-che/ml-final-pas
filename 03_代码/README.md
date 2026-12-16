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

---

## 4. 我们修改/新增的文件

| 文件 | 说明 | 负责人 |
|---|---|---|
| `run.sh` | 改 dataset/NFE/batch/GPU | 游政航 |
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
