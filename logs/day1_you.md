# Day 1 日志 · 游政航

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-16 |
| 成员 | 游政航（分支 `feat/you-core`） |
| 用时 | 约 0.5 小时（agent 实测执行约 5 分钟；WSL2 安装待重启后继续） |

## 1. 环境实测（Windows 原生）

| 项目 | 值 |
|---|---|
| 系统 | Windows 11，`wsl --version` 报告的 Windows 版本 `10.0.26300.10251` |
| GPU | NVIDIA GeForce RTX 4060 Laptop GPU，8188 MiB，算力 8.9 |
| NVIDIA 驱动 / CUDA | 560.94 / 12.6（`nvidia-smi` 显示 `CUDA Version: 12.6`） |
| Python | 3.13.9（`D:\Anaconda\python.exe`） |
| PyTorch / torchvision | 2.14.1+cu126 / 0.29.1+cu126 |
| `torch.cuda.is_available()` | True（`torch.version.cuda` 12.6，cuDNN 91002） |
| conda 环境 | 只有 `base`（D:\Anaconda），没有官方 `pas` 环境 |

命令与结果：

```text
> nvidia-smi
NVIDIA-SMI 560.94     Driver Version: 560.94     CUDA Version: 12.6
| 0  NVIDIA GeForce RTX 4060 ... WDDM | 00000000:01:00.0 Off | 8188MiB |

> D:\Anaconda\python.exe -c "import sys, torch; print('python', sys.version.split()[0]); print('torch', torch.__version__, 'cuda_available', torch.cuda.is_available()); print('cuda', torch.version.cuda, 'cudnn', torch.backends.cudnn.version()); print('device', torch.cuda.get_device_name(0) if torch.cuda.is_available() else 'none')"
python 3.13.9
torch 2.14.1+cu126 cuda_available True
cuda 12.6 cudnn 91002
device NVIDIA GeForce RTX 4060 Laptop GPU
```

base 环境包探测：`numpy 2.3.5`、`scipy 1.16.3`、`click 8.2.1`、`PIL 12.0.0`、`tqdm 4.67.1`、`requests 2.32.5`、`psutil 7.0.0`、`pandas 2.3.3`、`imageio 2.37.2`、`torchvision 0.29.1+cu126` 可用；`einops`、`pytorch_fid`、`lpips`、`omegaconf`、`cv2` **未安装**（`ModuleNotFoundError`）。

## 2. WSL2：已提交启用请求，卡在“待重启 + 无发行版”

- `wsl --version`：WSL 2.7.11.0；内核 6.18.33.2-2；WSLg 1.0.73.2；MSRDC 1.2.7214；Direct3D 1.611.1-81528511；DXCore 10.0.26100.1-240331-1435.ge-release；Windows 10.0.26300.10251。
- 当前用户 `灵\youzh`，`IsAdmin=False`。
- `wsl --status` 原文：

```text
默认版本: 2
当前计算机配置不支持 WSL1。
若要使用 WSL1，请启用“Windows Subsystem for Linux”可选组件。
WSL2 无法启动，因为此计算机上未启用虚拟化。
请确保计算机固件设置中“虚拟机平台”可选组件已启用，且虚拟化已开启。
启用“虚拟机平台”通过运行: wsl.exe --install --no-distribution
```

- `wsl -l -v`：`适用于 Linux 的 Windows 子系统没有已安装的分发。`
- `Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Windows-Subsystem-Linux` 报错 `The requested operation requires elevation.`（非管理员，无法直接查/改可选功能）。
- 运行 `wsl --install --no-distribution`：

```text
请求的操作成功。直到重新启动系统前更改将不会生效。
```

  exit=0；注册表 `HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending` 为 `True`。
- 结论：启用请求已被系统接受、等待重启生效；重启前 WSL 仍不可用、没有任何发行版。重启后还要安装 Ubuntu 并创建 Linux 用户。未重启前，已用 Windows 原生 torch 完成冒烟（见第 4 节）。

### 需要用户本人操作的步骤

1. **重启 Windows**（必须；不重启 `wsl --status` 不会变）。
2. 重启后在 PowerShell 执行 `wsl --status`，再执行 `wsl --install -d Ubuntu-22.04`；若弹 UAC 点“是”。
3. Ubuntu 首次启动按提示输入 **Linux 用户名与密码**（只在本地终端输入，不写进任何文件、不发给 agent）。
4. 进 Ubuntu 后执行 `nvidia-smi`，看到 RTX 4060 即 GPU 透传正常；把结果告诉我，我接着装 Miniconda 和官方 `environment.yml`（失败则用 AGENTS.md 里的 cu121 fallback）。

## 3. 官方 PAS 仓库

- 克隆命令：`git -c http.proxy=http://127.0.0.1:7890 clone --depth 1 https://github.com/onefly123/PAS.git 03_代码/pas-official`，exit=0。
- HEAD：`ea6951bf815e30852d564e40399bb60d9b3a2ee3`（`ea6951b Update README.md`）。
- `git check-ignore -v 03_代码/pas-official` → `.gitignore:27:03_代码/pas-official/`，整个目录不会进提交。
- CIFAR-10 checkpoint 已自动下载并保留在 `03_代码/pas-official/src/cifar10/edm-cifar10-32x32-uncond-vp.pkl`（223,173,327 B，来源 `https://nvlabs-fi-cdn.nvidia.com/edm/pretrained/edm-cifar10-32x32-uncond-vp.pkl`，约 22 s，走本机代理 127.0.0.1:7890）；位于被忽略的 `pas-official/` 内，不进仓库。

## 4. 官方代码冒烟（Windows 原生 torch）

### 4.1 `run.sh` 语法检查

`"C:\Program Files\Git\bin\bash.exe" -n run.sh` → exit=0。

### 4.2 上游问题 1：仓库缺 `solvers.py`

```text
> D:\Anaconda\python.exe sample_by_pca.py --help
Traceback (most recent call last):
  File "...\sample_by_pca.py", line 11, in <module>
    import solvers
ModuleNotFoundError: No module named 'solvers'
```

原因：HEAD `ea6951b` 的 5 个入口脚本（`sample_by_pca.py`、`sample_by_pca_deis.py`、`search_by_pca.py`、`search_by_pca_deis.py`、`get_tea_traj.py`）第 11 行都 `import solvers`，但仓库里没有 `solvers.py`；CIFAR-10 冒烟路径实际调用的是 `pas_solvers` / `tea_solvers` / `plug_solvers`，`solvers` 这个名字在脚本里没有被使用。

冒烟处理：在**仓库外** `%TEMP%\pas_smoke_stub\solvers.py` 放空文件并用 `PYTHONPATH` 注入，未改官方仓库任何文件（临时目录用后已删）。之后 `sample_by_pca.py --help` 正常输出 Usage（含 `--dataset_name`、`--seeds`、`--num_steps`、`--get_pas` 等），`import dnnlib, solvers, pas_solvers, solver_utils, plug_solvers, tea_solvers` 成功（`IMPORT_OK`）。

### 4.3 上游问题 2：首次下载 checkpoint 后 `model_path=None`

第一次真实运行（小规模冒烟命令见 4.4）先下载完成 checkpoint，随后报错原文：

```text
File does not exist, downloading from https://nvlabs-fi-cdn.nvidia.com/edm/pretrained/edm-cifar10-32x32-uncond-vp.pkl
...
Loading the pre-trained diffusion model from "None"...
...
  File "...\sample_by_pca.py", line 82, in create_model
    with dnnlib.util.open_url(model_path, verbose=(dist.get_rank() == 0)) as f:
  File "...\dnnlib\util.py", line 401, in open_url
    if not re.match('^[a-z]+://', url):
TypeError: expected string or bytes-like object, got 'NoneType'
```

原因：`torch_utils/download_util.py` 的 `search_local_model` 在文件不存在时返回的 `model_path` 是 `None`，`download_model` 下载完不更新返回值，`check_file_by_key` 直接把 `None` 返回；只有文件已存在时才会返回正确路径。处理：不改代码，直接再运行一次（checkpoint 已在本地）。

### 4.4 第二次运行：成功出图

命令（Windows 原生，官方入口 `sample_by_pca.py`，只做小规模冒烟：种子 0–1 共 2 张、NFE=10 即 `num_steps=11`、batch=2、`get_pas=no`、`solver=euler`、`PCA_num=4`）：

```text
set HTTPS_PROXY=http://127.0.0.1:7890
set PYTHONPATH=%TEMP%\pas_smoke_stub
"D:\Anaconda\python.exe" sample_by_pca.py --dataset_name=cifar10 --outdir=%TEMP%\pas_smoke_out --seeds=0-1 --batch=2 --PCA_num=4 --get_pas=no --use_xT=yes --para_name=day1-smoke-nfe10 --solver=euler --num_steps=11 --schedule_type=polynomial --schedule_rho=7 --max_order=3
```

输出：

```text
Model already exists: ../pas-official\src\cifar10\edm-cifar10-32x32-uncond-vp.pkl
Loading the pre-trained diffusion model from "../pas-official\src\cifar10\edm-cifar10-32x32-uncond-vp.pkl"...
Generating 2 images to "C:\Users\youzh\AppData\Local\Temp\pas_smoke_out"...
100%|...| 1/1 [00:00<00:00,  1.27batch/s]
Done.
```

exit=0。产出 `000000\000000.png`（1,724 B）、`000000\000001.png`（1,824 B），经 PIL 校验均为 32×32 RGB PNG。验证后临时输出已清理；checkpoint 保留。

### 4.5 还没验证的

- 没有跑完整 `bash run.sh`（它会直接按 50k 跑，违反“先小规模”），也没有在官方 `run.sh` 流程里跑 `get_pas=yes` 的 teacher trajectory + `search_by_pca.py` 训练；`fid.py` 同样未实跑。
- FID 依赖尚未就位：缺 `stats/cifar10-32x32.npz`（官方 README 给的 Google Drive 链接）和 `pytorch_fid` 包；base 环境还缺 `einops`、`lpips`、`omegaconf`、`cv2`（CIFAR-10 采样路径不需要它们）。
- 结论：**Windows 原生 GPU 路线已能启动官方 CIFAR-10 采样**；按 AGENTS.md 的正式路线仍是 WSL2 + conda `environment.yml`，等用户重启并装好 Ubuntu 后继续。

## 5. 产出

| 文件 | 说明 |
|---|---|
| `logs/day1_you.md` | 本日志 |
| `03_代码/our_changes/run_cifar10.sh` | 官方 `run.sh`（`ea6951b`）副本，按 AGENTS.md 4.1 改好 CIFAR-10 配置，改动处有 `[our_changes]` 注释 |
| `04_实验与日志/附录C_复现日志_模板.md` | 填入游政航 Day1 一行 |

commit：`692a0d0 feat(you): add WSL2 env notes and run script`（`feat/you-core`）。

## 6. 下一步

1. 用户：重启 → `wsl --install -d Ubuntu-22.04` → 本地设置 Linux 用户名/密码 → `nvidia-smi` 结果告诉 agent。
2. Coder：WSL 内装 Miniconda，建 `pas` 环境（官方 `environment.yml`，失败则 fallback `cu121`），确认 `torch.cuda.is_available()`。
3. 下载 `stats/cifar10-32x32.npz`；把小规模冒烟迁到 WSL 复核；再按 10k → 50k 跑 baseline / PAS 并登记结果表。

---

## 7. Day 1 续：WSL2（Ubuntu 22.04）环境完成（2026-12-16 17:40 左右）

> 用户本人完成：重启 Windows → `wsl --install -d Ubuntu-22.04` → 本地创建 Linux 用户 `youzhenghang`。本节全部为 WSL 内实测。

### 7.1 WSL 系统与 GPU

| 项目 | 值 |
|---|---|
| 发行版 | Ubuntu 22.04.5 LTS，WSL2（`wsl -l -v`：`Ubuntu-22.04 Running 2`） |
| 用户 / HOME | `youzhenghang` / `/home/youzhenghang` |
| 内核 | `6.18.33.2-microsoft-standard-WSL2` |
| CPU / 内存 | 20 逻辑核 / `free -h` 总 11Gi、可用 10Gi |
| 磁盘 | `/` 1007G（可用 955G）；`/mnt/c` 301G（可用 60G） |
| GPU | `nvidia-smi`：NVIDIA GeForce RTX 4060 Laptop GPU，8188 MiB，Driver 560.94，CUDA Version 12.6 |
| 系统 Python | `/usr/bin/python3` 3.10.12（无 conda） |
| `/mnt/c` 访问 | 正常：`/mnt/c/Users/youzh/Documents/机器学习/大作业/ml-final-pas/03_代码/pas-official` 可读 |
| checkpoint 复用 | 是。WSL 冒烟输出 `Model already exists: ../pas-official/src/cifar10/edm-cifar10-32x32-uncond-vp.pkl`，直接复用 Windows 侧下载的 223,173,327 B 文件，未重新下载 |

### 7.2 网络（WSL NAT）

- WSL 内 `env | grep -i proxy` 为空；访问 Windows 代理 `http://127.0.0.1:7890` 与默认网关 `http://172.17.176.1:7890` 均失败（curl 返回 000）。
- 直连实测：`pypi.tuna.tsinghua.edu.cn`、`pypi.org` 可通；`github.com` 8 秒超时；`nvlabs-fi-cdn.nvidia.com` 返回 403（可能要对具体文件路径请求）。从清华镜像下载 Miniconda 实测仅约 266 KB/s（225,698,988 B 用了 13 分 45 秒）。
- 提速办法：在 Windows 侧临时启动一个纯 Python HTTP 中继（监听 `0.0.0.0:18080`，转发到本机 `127.0.0.1:7890` 的 FlClash 代理），WSL 里设 `http_proxy/https_proxy=http://172.17.176.1:18080` 后实测 `pypi.org` 约 15 MB/s、清华镜像约 4 MB/s。**该中继是仓库外的临时进程，装完已停止并删除脚本/日志。** 这不是系统设置改动，也没有改 `.wslconfig`。

### 7.3 Miniconda 与 pas 环境

1. 安装 Miniconda（WSL 内，用户目录）：

```bash
curl -fL -o ~/miniconda_installer.sh https://mirrors.tuna.tsinghua.edu.cn/anaconda/miniconda/Miniconda3-latest-Linux-x86_64.sh
bash ~/miniconda_installer.sh -b -p ~/miniconda3
~/miniconda3/bin/conda init bash
```

结果：`conda 26.10.0`，base `Python 3.14.10`；`~/.bashrc` 已写入 conda initialize。

2. 按任务要求先试官方 `environment.yml`（`03_代码/pas-official/environment.yml`，env 名 `edm`），立即失败：

```text
CondaToSNonInteractiveError: Terms of Service have not been accepted for the following channels. Please accept or remove them before proceeding:
    - https://repo.anaconda.com/pkgs/main
    - https://repo.anaconda.com/pkgs/r
```

另实测 WSL 内 `which nvcc` → `nvcc not found`；官方 yml 的 pip 段含 `flash-attn==0.2.8`（需要 CUDA 工具链编译）。**未接受 defaults 频道 ToS，未改官方文件，按 AGENTS.md「如果 environment.yml 失败」走 fallback：**

```bash
~/miniconda3/bin/conda create -n pas -c conda-forge --override-channels python=3.9 pip -y
```

结果：`Python 3.9.23`，`pip 25.2`（环境 `~/miniconda3/envs/pas`）。

3. PyTorch：`pas` 环境里直接 `pip install` 走公网时，nvidia 依赖只有约 250 KB/s（下载 799 MB 缓存后仍远未完成），于是改为：

- Windows 侧用 pip `--platform linux_x86_64/manylinux2014_x86_64/manylinux1_x86_64 --python-version 3.9 --implementation cp --abi cp39 --only-binary=:all:` 预下载 Linux wheel（第一次漏了 `--platform linux_x86_64` 报 `ERROR: No matching distribution found for torch==2.3.1+cu121`，补上后成功）。注意 pip 的 `--platform` 不会按目标平台求值 environment markers，Linux 专用依赖 `nvidia-*`/`triton` 需按 torch wheel METADATA 逐个显式下载（Windows-only 的 `mkl`/`tbb`/`intel-openmp` 不装）。
- torch 2.3.1+cu121 的 Linux 依赖（从 wheel METADATA 读出）：`nvidia-cuda-nvrtc-cu12==12.1.105`、`nvidia-cuda-runtime-cu12==12.1.105`、`nvidia-cuda-cupti-cu12==12.1.105`、`nvidia-cudnn-cu12==8.9.2.26`、`nvidia-cublas-cu12==12.1.3.1`、`nvidia-cufft-cu12==11.0.2.54`、`nvidia-curand-cu12==10.3.2.106`、`nvidia-cusolver-cu12==11.4.5.107`、`nvidia-cusparse-cu12==12.1.0.106`、`nvidia-nccl-cu12==2.20.5`、`nvidia-nvtx-cu12==12.1.105`、`nvidia-nvjitlink-cu12==12.1.105`、`triton==2.3.1`。wheelhouse 共 25 个文件、2,866,054,447 B（临时目录）。
- WSL 内离线安装（`W` 为 Windows 临时 wheelhouse 的 `/mnt/c/...` 路径）：

```bash
~/miniconda3/envs/pas/bin/python -m pip install --no-input --no-index --find-links "$W" "torch==2.3.1+cu121" "torchvision==0.18.1+cu121"
```

结果：`Successfully installed ... numpy-1.26.4 nvidia-*-cu12 (12.1 系列) pillow-11.3.0 torch-2.3.1+cu121 torchvision-0.18.1+cu121 triton-2.3.1`（`PIP_INSTALL_RC=0`）。另安装：`scipy 1.13.1`、`tqdm 4.70.1`、`pytorch-fid 0.3.0`、`requests 2.32.5`、`psutil 7.2.2`、`imageio 2.37.2`、`click 8.1.8`。

验证（WSL）：

```text
torch 2.3.1+cu121 tv 0.18.1+cu121 numpy 1.26.4
cuda_available True cuda 12.1
device NVIDIA GeForce RTX 4060 Laptop GPU
```

### 7.4 WSL 冒烟（官方入口 + GPU）

- 仍沿用仓库外临时空 stub 绕过上游缺 `solvers.py`：`/tmp/pas_smoke_stub/solvers.py`（用后已删），`PYTHONPATH=/tmp/pas_smoke_stub`，未改官方文件。
- 命令（cwd = `03_代码/pas-official`，设了上面的中继代理环境变量）：

```bash
CUDA_VISIBLE_DEVICES=0 ~/miniconda3/envs/pas/bin/torchrun --standalone --nproc_per_node=1 sample_by_pca.py \
  --dataset_name=cifar10 --outdir=/tmp/pas_smoke_out --seeds=0-1 --batch=2 --PCA_num=4 --get_pas=no \
  --use_xT=yes --para_name=day1-wsl-smoke-nfe10 --solver=euler --num_steps=11 \
  --schedule_type=polynomial --schedule_rho=7 --max_order=3
```

- 输出关键行：

```text
Model already exists: ../pas-official/src/cifar10/edm-cifar10-32x32-uncond-vp.pkl
Loading the pre-trained diffusion model from "../pas-official/src/cifar10/edm-cifar10-32x32-uncond-vp.pkl"...
Generating 2 images to "/tmp/pas_smoke_out"...
sample_by_pca.py:289: DeprecationWarning: 'mode' parameter is deprecated and will be removed in Pillow 13 (2026-10-15)
100%|██████████| 1/1 [00:00<00:00,  1.97batch/s]
Done.
real 0m11.148s
SMOKE_RC=0
```

- 产出：`/tmp/pas_smoke_out/000000/000000.png`（1,726 B）、`000001.png`（1,824 B）；PIL 校验均为 `(32, 32) RGB`。与 Windows 版第 1 张字节数略有差异（1726 对 1724），不参与任何结果统计；冒烟输出与 stub 已清理。

### 7.5 FID stats 与 FID 冒烟

- 官方 README 的 Google Drive 文件夹（`1f8qf5qtUewCdDrkExK_Tk5-qC-fNPKpL`）里，`cifar10-32x32.npz` 文件 ID 为 `1bJQ12Bv0CDr8Alu5Y65Wyolksx6BcKv7`。
- 在 Windows 侧经本机代理下载到 `03_代码/pas-official/stats/cifar10-32x32.npz`：**33,571,316 字节**，文件头 `PK`。WSL 内 `np.load` 可读：`mu (2048,) float64`、`sigma (2048, 2048) float64`（与 `pytorch-fid` 默认 `dims=2048` 一致）。
- FID 冒烟（pytorch-fid 0.3.0；官方 `fid.py` 要求 10000/30000/50000 张，本次未实跑）：

```bash
~/miniconda3/envs/pas/bin/python -m pytorch_fid /tmp/pas_smoke_out/000000 \
  "/mnt/c/.../pas-official/stats/cifar10-32x32.npz" --device cuda:0 --batch-size 2 --num-workers 0
```

  首次运行自动下载 Inception 权重 `pt_inception-2015-12-05-6726825d.pth`（91.2 MB，存于 `~/.cache/torch/hub/checkpoints/`），输出 `FID:  414.7994089309698`，`FID_RC=0`，共约 21 秒。**这只是 2 张图下的流程冒烟，数值没有统计意义，不作为实验结果登记。**

### 7.6 清理与现状

- 已清理：WSL `/tmp/pas_smoke_stub`、`/tmp/pas_smoke_out`、`~/.cache/pip`；Windows 临时中继进程/脚本/日志、wheelhouse（25 个 wheel）、下载的 Google Drive 列表 HTML、pip 临时目录。
- 保留（都在被 `.gitignore` 忽略的 `03_代码/pas-official/` 下）：checkpoint 223,173,327 B、stats 33,571,316 B、官方代码（未修改，HEAD `ea6951b`）。
- 本次只改了仓库内两份文档：`logs/day1_you.md` 与 `04_实验与日志/附录C_复现日志_模板.md`。

commit：`4964382 feat(you): record WSL2 pas environment and GPU smoke`（`feat/you-core`）。

### 7.7 下一步

- 建议先跑 **10k 张 baseline（DDIM，NFE=10，`get_pas=no`）** 快速检查（AGENTS.md 4.3：先 10k 再 50k），确认 `out/cifar10/<para_name>/` 出图、FID 脚本能跑；再跑 50k 的 E1 baseline 与 E2 PAS，结果写进 `04_实验与日志/实验结果汇总表.md`。`run_cifar10.sh` 里 `seeds` 仍按官方 CIFAR-10 的 `0-49999`，10k 快速检查需临时改 `seeds=0-9999` 并记录，不混入正式结果。
