# 环境与复现协议（env/setup_notes.md）

> 所有实验都按这份记录：硬件、系统、CUDA/PyTorch、checkpoint、FID stats、seed、batch、时间。
> 跑实验前先看这份；跑完把版本填进自己的复现日志。

## 1. 我们的机器

| 成员 | 机器 | GPU | 系统 / 环境 | PyTorch | 状态 |
|---|---|---|---|---|---|
| 张建宇 | MacBook Air M4，24GB | Apple M4（MPS） | macOS / conda | 2.13.0，MPS=True | 可用 |
| 曲慧怡 | HP 暗影精灵 10 | RTX 4060 Laptop 8GB | Windows 11 + WSL2（Ubuntu，Python 3.9.25） | 2.3.1+cu121，CUDA=True，sm_89 | 可用（2026-12-16） |
| 游政航 | i7-13650HX，24GB | RTX 4060 Laptop 8GB | Windows 11 + WSL2 Ubuntu 22.04 | 2.3.1+cu121，CUDA=True | 可用 |
| 高旻昊 | 华硕天选 5 Pro | RTX 4060 Laptop 8GB | Windows 11 + WSL2（内存 8GB 限制） | 2.5.1+cu121，CUDA=True | 可用 |
| 汪汝灵洁 | 荣耀 MagicBook Pro 16 | RTX 4060 Laptop 8GB | Windows 11 + WSL2 Ubuntu 26.04 | 2.3.1+cu121，CUDA=True | 可用 |

## 2. 统一环境（Windows / WSL2，GPU 机器）

```bash
# 1) WSL2 里确认能看见 GPU
nvidia-smi

# 2) clone 官方代码
git clone https://github.com/onefly123/PAS.git 03_代码/pas-official
cd 03_代码/pas-official

# 3) 官方环境
conda env create -f environment.yml
conda activate pas

# 4) 验证
python -c "import torch; print(torch.__version__, torch.cuda.is_available())"
```

如果 `environment.yml` 失败：

```bash
conda create -n pas python=3.9 -y
conda activate pas
pip install torch torchvision --index-url https://download.pytorch.org/whl/cu121
pip install pytorch-fid scipy numpy tqdm pillow
```

### 2.1 已验证的一键脚本（4 台 4060 通用，推荐）

> 2026-12-16 曲慧怡在 GPU4（HP 暗影精灵 10，RTX 4060 Laptop 8GB）实测通过：torch 2.3.1+cu121，`torch.cuda.is_available()=True`，compute capability 8.9。

```bash
# 在 WSL2 里，仓库根目录执行
bash env/setup_wsl_pas.sh
```

脚本会自动处理三个已知坑：

| 坑 | 现象 | 处理 |
|---|---|---|
| conda 通道条款 | `CondaToSNonInteractiveError`，`conda create` 直接退出 | 先 `conda tos accept` pkgs/main、pkgs/r 两个通道 |
| 清华镜像限速 | cudnn 731MB 跑 24 分钟（229 kB/s） | torch 组只给 `--index-url .../whl/cu121`，nvidia-* 自动走 pypi.nvidia.com（14 MB/s） |
| numpy 2.x 不兼容 | `import torch` 报 “compiled using NumPy 1.x cannot be run in NumPy 2.x” | 钉 `numpy==1.26.4` |

固定清单：`env/requirements-pas-py39-cu121.txt`（45 个包，可直接 `pip install -r`）。

## 3. 官方代码与版本（跑完填）

| 项目 | 值 |
|---|---|
| 官方仓库 | <https://github.com/onefly123/PAS> |
| 我们用的 commit | `ea6951bf815e30852d564e40399bb60d9b3a2ee3` |
| CIFAR-10 checkpoint | 代码自动下载（EDM CIFAR-10） |
| FID stats | `stats/cifar10-32x32.npz` |
| Python / PyTorch / CUDA | Python 3.9.x；torch 2.3.1+cu121（主）/2.5.1+cu121（高旻昊）；CUDA 12.1 runtime |

## 4. 复现协议（所有实验必须记录）

| 项目 | 主结果设置 | 快速检查 |
|---|---|---|
| 数据集 | CIFAR-10 32×32 | 同 |
| Solver | DDIM | 同 |
| NFE | 10（主）；5/10/20（曲线） | 同 |
| 采样数 | 50,000 | 10,000 |
| Batch size | 16（8GB 显存；OOM 改 8） | 16 |
| Teacher | Heun，100 NFE，5k 条轨迹 | 同 |
| Loss / lr / tol | L1 / 1e-2 / 1e-4 | 同 |
| Seed | 至少 1 个；核心结果建议 2 个 | 0 |
| 训练/采样时间 | 【每次实验记录】 | 【记录】 |
| 算力 | 【记录 GPU 小时】 | 【记录】 |

> **规则**：50k 才算正式结果；10k 只能标“快速检查”。失败/中断的运行也要记进结果表。

## 5. Mac 端说明（张建宇）

- 已验证：`python3 -c "import torch; print(torch.__version__, torch.backends.mps.is_available())"` → `2.13.0 True`。
- Mac 不跑 50k 主结果；负责：
  - E12：MPS/CPU 小规模复核（1k–5k 张，NFE=10）；
  - E13：CPU 独立重算已保存 50k 样本的 FID；
  - 结果汇总脚本、报告、打包。
- 如果 MPS 算子报错，设 `PYTORCH_ENABLE_MPS_FALLBACK=1` 回退 CPU。

## 6. 记录检查清单

- [ ] 每个实验记录了：方法、NFE、采样数、seed、硬件、时间、FID、日志路径
- [ ] checkpoint / FID stats 版本与主实验一致
- [ ] 环境版本（Python/PyTorch/CUDA）记录在 `env/`
- [ ] 原始日志保存在 `results/raw_logs/`
