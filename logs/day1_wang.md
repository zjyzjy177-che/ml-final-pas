# Day 1 日志 · 汪汝灵洁

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-16 |
| 成员 | 汪汝灵洁 |
| 分支 | `feat/wang-visual` |
| 机器 | 笔记本（RTX 4060 Laptop 8GB，GPU3） |
| 用时 | 约 3 小时 |

## 1. 环境信息（已核实）

| 项目 | 版本 / 值 |
|---|---|
| 操作系统 | Windows 11 家庭版 25H2，build 26200.9711 |
| WSL | WSL 版 2.7.8.0，内核 6.18.33.1-1；Ubuntu 26.04 LTS（WSL2 模式，非 mirrored） |
| GPU | NVIDIA GeForce RTX 4060 Laptop GPU，8188 MiB，compute capability 8.9 |
| Windows 驱动 | 552.46（Windows 侧 `nvidia-smi` 的 CUDA Version 显示 N/A，WDDM 下正常） |
| WSL 内 CUDA 能力 | 12.4（WSL 直接透传 Windows 驱动，不装 Linux 驱动） |
| Python | 3.9.20（Miniconda3-py39_24.9.2-0 的 base 环境） |
| PyTorch | 2.3.1+cu121（cu121 轮子） |
| torchvision | 0.18.1+cu121 |
| 关键依赖 | pytorch-fid 0.3.0、scipy 1.13.1、numpy 2.0.2、pandas 2.3.3、omegaconf 2.3.1 |
| 官方仓库 commit | `ea6951bf815e30852d564e40399bb60d9b3a2ee3`（onefly123/PAS，2025-06-29） |

## 2. 做的事

1. 设 `git config --global user.name "汪汝灵洁"`，克隆小组仓库，切到 `feat/wang-visual`。
2. 确认 WSL2 + GPU 透传：`wsl -d Ubuntu -- nvidia-smi` 能看到 RTX 4060。
3. 在 WSL 里装 Miniconda（py3.9）+ PyTorch 2.3.1（cu121），跑通 `torch.cuda.is_available()` 和一次 2048×2048 的 GPU 矩阵乘。
4. 把官方 PAS 仓库克隆到 `03_代码/pas-official/`（已被 `.gitignore` 忽略，不会推到 GitHub）。
5. 读论文 4.1–4.3，整理实验设置表 → `notes/experiment.md`。
6. 复制 `06_PPT与汇报/PPT大纲.md` → `PPT大纲_草稿.md`，作为后续改稿底本。

## 3. 关键命令

```bash
# Windows 侧
nvidia-smi                                   # Windows 能看到 RTX 4060 Laptop 8GB
wsl -d Ubuntu -- nvidia-smi                  # WSL 内也能看到 → GPU 透传成功

# WSL 内（装环境）
curl -fL -o miniconda.sh https://mirrors.nju.edu.cn/anaconda/miniconda/Miniconda3-py39_24.9.2-0-Linux-x86_64.sh
bash miniconda.sh -b -p ~/miniconda3          # base 就是 python 3.9，免去 conda create
~/miniconda3/bin/python -m pip install torch==2.3.1 torchvision==0.18.1
~/miniconda3/bin/python -m pip install pytorch-fid scipy numpy tqdm pillow

# 验收（结果见第 5 节）
~/miniconda3/bin/python -c "import torch; print(torch.__version__, torch.cuda.is_available())"

# 官方代码
git clone https://github.com/onefly123/PAS.git 03_代码/pas-official
```

## 4. 遇到的问题与解决

| 问题 | 现象 | 解决 |
|---|---|---|
| GitHub SSH 认证失败 | `git@github.com: Permission denied (publickey)`，本机 `id_rsa` 没登记到 GitHub | 改用 HTTPS，走系统已保存的 GitHub 凭据 |
| GitHub 直连 443 超时 | `Failed to connect to github.com port 443`，但 ping 正常、22 端口通 | 走本机代理 `http://127.0.0.1:7897`（Clash）clone |
| WSL 内用不了 localhost 代理 | WSL 报“检测到 localhost 代理配置，但未镜像到 WSL”；NAT 模式下 `172.19.16.1:7897` 也连不上 | 不折腾代理，改为挑快的国内镜像 |
| 镜像速度差 10 倍以上 | 清华 anaconda 镜像 35–340 KB/s，华为云 anaconda 只有 6–11 KB/s | 逐个测速后选：Miniconda 用**南大镜像**（1–4.5 MB/s），pip 用**华为云 PyPI**（1.3–5 MB/s） |
| 断点续传把安装包装坏 | `curl -C -` 续传后 `bash miniconda.sh` 报 `md5sum mismatch`、`tarfile.ReadError: unexpected end of data` | 删掉半成品重下完整包（130 MB），不再续传 |
| 后台安装进程被回收 | `nohup ... &` 放进 `wsl -d Ubuntu -- bash -c` 里，命令返回后 WSL 会话结束，下载停在 66 MB | 改成前台长任务运行（后台 PowerShell 任务托管），保持 WSL 会话存活 |

## 5. 验收结果

| 验收项 | 结果 |
|---|---|
| WSL 内 `nvidia-smi` | 通过：Driver 552.46 / CUDA 12.4，RTX 4060 Laptop GPU，8188 MiB |
| `torch.cuda.is_available()` | **True**（torch 2.3.1+cu121，device_count=1） |
| GPU 实算 | 通过：2048×2048 矩阵乘在 cuda 上跑通，capability (8, 9) |
| 实验设置表能对上论文 | 已对上：数据集/NFE/指标/训练配置逐项核对，见 `notes/experiment.md` 第 1、5 节 |
| 官方代码就位 | `03_代码/pas-official/`，commit `ea6951b` |

## 6. 明天（Day 2）计划

- 找组长要 FID stats（`stats/cifar10-32x32.npz`）和 checkpoint 下载方式。
- 按 `03_代码/README.md` 改 `run.sh`：CIFAR-10 / NFE=10 / `get_pas=no`，先 10k 张冒烟。
- 准备 `results/E2b.csv`（第二 seed）和 `scripts/plot_samples.py`（采样图拼图，PPT 第 9 页用）。
