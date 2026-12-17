# Day 1 日志 · 曲慧怡

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-16 |
| 成员 | 曲慧怡（24281014） |
| 分支 | `feat/qu-method` |
| 用时 | 约 3.5 小时 |
| 机器 | HP 暗影精灵 10（RTX 4060 Laptop 8GB） |

## 工作内容

### 1. 环境（WSL2 + CUDA）

| 项目 | 值 |
|---|---|
| 系统 | Windows 11 专业版 + WSL2 Ubuntu（内核 6.18.33.2-microsoft-standard-WSL2） |
| Windows 驱动 | 610.91 |
| WSL 内 `nvidia-smi` | NVIDIA-SMI 610.59，CUDA UMD Version 13.3 |
| GPU | NVIDIA GeForce RTX 4060 Laptop GPU，8188 MiB，compute capability 8.9 |
| conda | Miniconda，conda 26.7.1，环境名 `pas` |
| Python | 3.9.25 |
| PyTorch | 2.3.1+cu121（torchvision 0.18.1+cu121） |
| numpy | 1.26.4 |

验证命令与输出：

```text
$ nvidia-smi
| NVIDIA GeForce RTX 4060 ... | 0MiB / 8188MiB | 0% | Default |

$ python -c "import torch; print(torch.__version__, torch.cuda.is_available())"
2.3.1+cu121 True

$ python -c "print(torch.cuda.get_device_name(0), torch.cuda.get_device_capability(0))"
NVIDIA GeForce RTX 4060 Laptop GPU (8, 9)
```

GPU 实算冒烟：4096×4096 随机矩阵自乘，`0.05 s` 完成，显存占用 136 MB。

### 2. 官方代码

- clone `https://github.com/onefly123/PAS.git` 到 `03_代码/pas-official/`（已在 `.gitignore` 中忽略）。
- 记录 commit：`ea6951bf815e30852d564e40399bb60d9b3a2ee3`。
- 冒烟：`import pas_solvers, solver_utils, tea_solvers, models, torch_utils` 全部通过。

### 3. 论文与方法

- 精读论文 3.1–3.3（低维子空间观察、S 形累积截断误差、PCA 坐标校正），写成 `notes/method.md`，约 1 页。
- 起笔报告第 1 章引言草稿：`02_报告/sections/01_引言_曲慧怡.md`。

## 遇到的问题与解决

| 问题 | 解决 |
|---|---|
| Windows 上 git 已安装但不在 PATH，`git` 命令不可用 | 把 `C:\Program Files\Git\cmd` 加入用户 PATH |
| 机器上没有 Python（只有 IDE 自带的运行时） | `winget install Python.Python.3.12` 装到用户目录（写笔记、跑本地脚本用） |
| WSL 里默认 Python 是 3.14，PyTorch 尚无对应 wheel | 装 Miniconda，建 `pas` 环境固定 Python 3.9.25 |
| `conda create` 报 CondaToSNonInteractiveError | 执行 `conda tos accept` 接受 pkgs/main、pkgs/r 两个通道条款 |
| 清华 conda 镜像下载大包时速度掉到 229 kB/s，cudnn 731MB 用了 24 分钟 | 改为只给 `--index-url https://download.pytorch.org/whl/cu121`，nvidia-* 依赖自动走 pypi.nvidia.com（14 MB/s） |
| `pip install numpy` 默认装了 2.0.2，与 torch 2.3.1 的编译版本不兼容 | 降到 `numpy==1.26.4` |
| `git push --dry-run` 走 HTTPS 可用；SSH 22 端口在本机被拒 | 本次用 HTTPS 远端；SSH key 已生成（`~/.ssh/id_ed25519`），备用 |

## 产出 / commit

- `notes/method.md`：方法笔记（3.1–3.3 + “为什么 10 个参数够”的答辩口径）。
- `02_报告/sections/01_引言_曲慧怡.md`：报告第 1 章引言草稿。
- `logs/day1_qu.md`：本文件。
- commit：`feat(qu): add WSL2 env notes and method notes`（`git log --oneline -1` 可查）

## 明天的计划（Day 2）

- 下载 CIFAR-10 的 FID stats（`stats/cifar10-32x32.npz`）与 EDM checkpoint，确认 `run.sh` 的 `ref_path` 对得上。
- 与游政航确认 `run.sh` 的 4 处改动（DATASET_list / get_pas_list / NFE_list / GPU_INDEX），把我这台 4060 也纳入 baseline 复算。
- 继续写报告第 2 章（相关工作与创新点）。
