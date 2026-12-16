# Day 1 日志 · 高旻昊

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-16 |
| 成员 | 高旻昊（24281004） |
| 用时 | 约 3 小时 |

## 工作内容

- 安装 WSL2（Ubuntu），在 WSL 里验证 `nvidia-smi`：NVIDIA GeForce RTX 4060 Laptop，8188MiB 显存，驱动 566.07，CUDA Version 12.7。
- 编写 `.wslconfig`（`memory=8GB`、`swap=8GB`），`wsl --shutdown` 重启后 `free -h` 显示 Mem 7.8Gi、Swap 8.0Gi，机器不卡死。
- 在 WSL Ubuntu 里安装 Miniconda（`~/miniconda3`），`conda init bash`，创建 `pas` 环境（Python 3.9.25）。
- 安装 PyTorch：`pip install torch torchvision --index-url https://download.pytorch.org/whl/cu121` → torch 2.5.1+cu121、torchvision 0.20.1+cu121；再装 `pytorch-fid scipy numpy tqdm pillow`。
- 环境验证：`python -c "import torch; print(torch.__version__, torch.cuda.is_available())"` → `2.5.1+cu121 True`；另在 GPU 上做 1000×1000 矩阵乘法成功（CUDA 可用）。
- clone 官方 PAS 到 `03_代码/pas-official/`（本地目录，已被 `.gitignore` 忽略，不提交）；`python -m py_compile *.py` 全部通过，import / GPU 冒烟通过。

## 遇到的问题与解决

| 问题 | 解决 |
|---|---|
| WSL 默认内存过大，16GB 机器容易卡 | 写 `C:\Users\li\.wslconfig` 设 `memory=8GB`、`swap=8GB`，`wsl --shutdown` 后生效 |
| `conda create -n pas python=3.9 -y` 报 `CondaToSNonInteractiveError`（未接受渠道条款） | 按提示执行 `conda tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main` 和 `.../pkgs/r` 两条命令后重建成功 |
| 系统自带 Python 为 3.14，没有 torch | 按 `AGENTS.md` 在 WSL 里用 conda 单独建 Python 3.9 的 `pas` 环境，装 cu121 版 PyTorch |
| WSL 里 `git clone` 官方 PAS 报 `GnuTLS recv error (-110)` / `Connection timed out` | 改用 Windows Git Bash 克隆到 `03_代码/pas-official`，WSL 通过 `/mnt/c/...` 访问使用 |
| pip 下载 scipy 较慢（约 60 kB/s） | 等待下载完成，未中断 |

## 产出 / commit

- `env/wslconfig_gao.txt`
- `logs/day1_gao.md`
- `04_实验与日志/附录C_复现日志_模板.md`（日志表追加 Day 1 一行）
- commit：`feat(gao): add WSL2 config and env notes`（`71fcc0e`）

## 明天（Day 2）计划

- 按 `AGENTS.md` 准备 NFE=5/10/20 的 DDIM vs PAS 对比实验（先 10k 快速检查，再 50k 正式结果）。
- 和组里确认 checkpoint / FID stats 路径与 batch size（8GB 显存先用 batch 16，OOM 改 8）。
