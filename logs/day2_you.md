# Day 2 日志 · 游政航（feat/you-core）

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-16（Day 1 晚续做，10k 快速检查） |
| 成员 | 游政航（分支 `feat/you-core`） |
| 用时 | 约 0.5 小时（固 stub/脚本/README + 10k 运行 12 分 42 秒） |

## 1. 固定上游缺失的 `solvers.py`（落实队长反馈）

上游 `onefly123/PAS` 在 `ea6951b` 的 5 个入口脚本第 11 行 `import solvers`，但仓库里没有 `solvers.py`。之前冒烟用的是临时 `/tmp` stub，现在固定进仓库，**不改官方仓库任何文件**：

| 文件 | 改动 |
|---|---|
| `03_代码/our_changes/solvers.py` | 新增。仅注释、无代码；说明上游缺 `solvers.py` 与在 CIFAR-10 路径中该名字未被使用，作为空占位模块 |
| `03_代码/our_changes/run_cifar10.sh` | 开头自动定位 `solvers.py` 所在目录并 `export PYTHONPATH=...`（脚本在 `our_changes/` 或复制到 `pas-official/` 时都能找到；找不到会报错退出）；新增 `QUICK_10K=1` 开关：只跑 `get_pas=no`、`seeds=0-9999`、`para_name` 加 `quick10k-` 前缀（独立输出目录）；默认配置仍为 AGENTS 4.1（cifar10 / `("no" "yes")` / NFE 10 / GPU_INDEX 0 / BATCH_SIZE 16） |
| `03_代码/README.md` | 新增「3.4 我们的运行方式」：`solvers.py` 原因、`run_cifar10.sh` 用法、`PYTHONPATH` 说明、`QUICK_10K=1` 用法；更新「4. 我们修改/新增的文件」表 |

验证：WSL 下 `bash -n ../our_changes/run_cifar10.sh` 通过；`PYTHONPATH=../our_changes python -c "import solvers, sample_by_pca"` 成功，`solvers.__file__` 指向仓库内 `03_代码/our_changes/solvers.py`。

commit：`7866c0d feat(you): add fixed solvers stub and quick 10k baseline switch`（已推送；首次 push 报 `Failed to connect to github.com:443 over proxy 127.0.0.1`，原因是全局 git 配的 7890 代理已关闭，改用 `git -c http.proxy= -c https.proxy= push` 直连成功，未改全局配置）。

## 2. 10k baseline 快速检查（DDIM，NFE=10，`get_pas=no`）

在 WSL2 的 `pas` 环境（`~/miniconda3/envs/pas`：Python 3.9.23、torch 2.3.1+cu121）里，直接用仓库内固定了 stub/PYTHONPATH 的脚本：

```bash
source ~/miniconda3/etc/profile.d/conda.sh && conda activate pas
cd "/mnt/c/Users/youzh/Documents/机器学习/大作业/ml-final-pas/03_代码/pas-official"
PYTHONUNBUFFERED=1 QUICK_10K=1 bash ../our_changes/run_cifar10.sh 2>&1 \
  | tee -a "../results/raw_logs/day2_you_10k_baseline.log"
```

实际配置（由脚本打印的 `para_name` 与日志确认）：

| 项 | 值 |
|---|---|
| 数据集 | CIFAR-10 |
| 方法 | DDIM baseline：`solver=euler`、`num_steps=11`（NFE=10 → steps=NFE+1）、`schedule_type=polynomial`、`schedule_rho=7`、`max_order=3`、`use_xT=yes`、`get_pas=no`、`PCA_num=4` |
| 采样数 / seeds | `--seeds=0-9999`（10000 张），625 个 batch |
| batch | 16（8GB 显存，AGENTS 4.1） |
| GPU | `CUDA_VISIBLE_DEVICES=0`，NVIDIA GeForce RTX 4060 Laptop GPU（WSL2） |
| para_name | `quick10k-cifar10-euler-heun-10-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3` |
| 输出目录 | `03_代码/pas-official/out/cifar10/quick10k-cifar10-euler-heun-10-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3/` |

日志路径：`results/raw_logs/day2_you_10k_baseline.log`（43,798 字节）。

### 实测结果（全部来自该日志与输出目录）

| 项 | 实测 |
|---|---|
| 开始 / 结束（日志） | `start 2026-12-16 17:50:54` / `end 2026-12-16 18:03:36` |
| 总耗时 | **762 秒（12 分 42 秒）** |
| 采样进度 | `625/625 [11:31<00:00, 1.11s/batch]` → `Done.`（约 691 秒） |
| 每批耗时 | tqdm 显示约 1.0–1.2 s/batch（均值 1.11 s/batch） |
| FID 阶段 | `Loading dataset reference statistics from "./stats/cifar10-32x32.npz"...`；`Loading Inception-v3 model...`；`Downloading https://api.ngc.nvidia.com/.../inception-2015-12-05.pkl ... done`；`Calculating statistics for 10000 images...` `40/40 [00:29<00:00, 1.35batch/s]`；`Calculating FID...` |
| **FID** | **17.6124**（原始 4 位小数；按表规两位为 **17.61**） |
| 退出码 | `RUN_RC=0` |
| 输出图片 | 10000 个 PNG；逐张用 PIL 检查均为 32×32 RGB，无法读取/尺寸模式不符 0 张；合计 19,478,822 字节（`out/cifar10/quick10k-.../` 下按 1000 张分子目录） |
| 日志中的警告 | `sample_by_pca.py:289: DeprecationWarning: 'mode' parameter is deprecated ... Pillow 13`（无害）；无其他报错 |
| Inception 权重 | 官方 `fid.py` 自动从 NGC 下载到 dnnlib 缓存（`Downloading ... done`），未手动干预 |

### 与原文对照（照实记录，不美化）

- 原文：CIFAR-10，DDIM，NFE=10，50k 采样，FID **15.69**。
- 本次 10k 快速检查：FID **17.6124**，比原文数值高 **1.92**（17.6124 − 15.69）。
- 本次只有 10k 张（seeds 0–9999），与原文 50k 采样数不同，**不是正式复现结果，不据此判断复现成败**；仅按 AGENTS 4.3 做流程快速检查。50k 的 E1 baseline、E2 PAS 仍待跑。
- 这是本次环境（WSL2 + torch 2.3.1+cu121 + 官方 `fid.py` + 官方 CIFAR-10 stats 文件）下真实跑出的数字；`pytorch-fid` 未参与此次数值。

## 3. 已登记

- `04_实验与日志/实验结果汇总表.md`：文末新增「快速检查记录（10k，不替代 50k 正式结果）」并追加一行（ID `Q1`，标注「快速检查」）。
- `04_实验与日志/附录C_复现日志_模板.md`：追加游政航 12/16 一行（未改动他人行）。

## 4. 下一步

1. 50k 正式 E1：`cd 03_代码/pas-official && bash ../our_changes/run_cifar10.sh` 会先跑 baseline（50k，seeds 0-49999），再跑 PAS；若只跑 E1，可临时用官方 `sample_by_pca.py` + `fid.py` 的同等参数（或把 `get_pas_list` 改为 `("no")` 的临时副本），结果另登记 E1。
2. E2（`get_pas=yes`）：teacher trajectory（`tea_NFE=100`、`tea_seeds=0-4999`）+ `search_by_pca.py` 训练 + 采样 + FID 尚未实跑；跑前需确认 `out/coordinates/` 路径与耗时。

## 5. E1 baseline 50k 正式结果（2026-12-16 晚）

- 先在 `03_代码/our_changes/run_cifar10.sh` 新增 `RUN_STAGE` 开关（`baseline` / `pas` / 默认 `both`），README 同步更新；commit `20b135b feat(you): add RUN_STAGE switch to run E1 baseline and E2 PAS separately`，WSL 下 `bash -n` 通过。
- 命令（WSL `pas` 环境）：

```bash
source ~/miniconda3/etc/profile.d/conda.sh && conda activate pas
cd "/mnt/c/Users/youzh/Documents/机器学习/大作业/ml-final-pas/03_代码/pas-official"
PYTHONUNBUFFERED=1 RUN_STAGE=baseline bash ../our_changes/run_cifar10.sh 2>&1 \
  | tee -a "../results/raw_logs/E1_you_baseline_50k.log"
```

- 配置：CIFAR-10，DDIM baseline（`solver=euler`、`num_steps=11` 即 NFE=10），`get_pas=no`，`seeds=0-49999`，`batch=16`（3125 批），`PCA_num=4`，`use_xT=yes`，`schedule_type=polynomial`，`schedule_rho=7`，`max_order=3`，`CUDA_VISIBLE_DEVICES=0`；GPU 为 RTX 4060 Laptop 8GB（WSL2，torch 2.3.1+cu121，CUDA 12.1 runtime）。
- para_name：`cifar10-euler-heun-10-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3`（不带 `quick10k-` 前缀，独立于 10k 快速检查）；输出目录 `03_代码/pas-official/out/cifar10/<para_name>/`（本地保留，被 `.gitignore` 忽略）。
- 原始日志：`results/raw_logs/E1_you_baseline_50k.log`（218,626 字节）。

### 实测结果

| 项 | 实测 |
|---|---|
| 开始 / 结束（日志） | `start 2026-12-16 18:06:24` / `end 2026-12-16 19:06:35` |
| 总耗时 | **3611 秒（1 小时 0 分 11 秒）** |
| 采样进度 | `3125/3125 [57:38<00:00, 1.11s/batch]` → `Done.`（采样约 3458 秒） |
| FID 阶段 | `Calculating statistics for 50000 images...` `200/200 [02:03<00:00, 1.62batch/s]` → `Calculating FID...` |
| **FID（官方 `fid.py`）** | **15.6841**（表按两位小数为 **15.68**） |
| 退出码 | `RUN_RC=0` |
| 输出图片 | **50000 个 PNG**，逐张 PIL 检查均为 32×32 RGB，异常 0；合计 **97,277,835 字节** |
| 与原文对照 | 原文 CIFAR-10 DDIM NFE=10 50k：FID **15.69**；本次原始值 15.6841，比原文低 0.0059（两位小数 15.68 对 15.69，差 −0.01，基本一致） |
| 警告/报错 | 仅 `sample_by_pca.py:289: DeprecationWarning: 'mode' parameter is deprecated ... Pillow 13`（无害），无其他报错 |

### 登记

- `04_实验与日志/实验结果汇总表.md` 的 E1 行已填入：采样 50k、Seed 0、RTX 4060 8GB、`1h0m11s（采样 57m38s）`、FID `15.68`、日志与 commit、状态 `完成`。
- `04_实验与日志/附录C_复现日志_模板.md` 追加 12/16 一行。
- 下一步：E2 PAS 50k（`RUN_STAGE=pas`，`get_pas=yes`，其余同 E1）。
