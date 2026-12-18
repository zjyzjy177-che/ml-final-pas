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

## 6. E2 PAS 50k 正式结果（2026-12-16 晚，接 E1 之后）

### 6.1 启动前补依赖

运行 `RUN_STAGE=pas` 前先做导入检查：

```text
Traceback (most recent call last):
  File ".../search_by_pca.py", line 23, in <module>
    import lpips
ModuleNotFoundError: No module named 'lpips'
```

在 WSL `pas` 环境执行 `python -m pip install --no-input lpips` → `Successfully installed lpips-0.1.4`（本次 loss_type=L1，未实例化 LPIPS 模型）。重试 `PYTHONPATH=../our_changes python -c "import solvers, tea_solvers, plug_solvers, pca_utils, search_by_pca, get_tea_traj"` → `E2_IMPORTS_OK`。官方代码未改。

### 6.2 命令与配置

```bash
source ~/miniconda3/etc/profile.d/conda.sh && conda activate pas
cd "/mnt/c/Users/youzh/Documents/机器学习/大作业/ml-final-pas/03_代码/pas-official"
PYTHONUNBUFFERED=1 RUN_STAGE=pas bash ../our_changes/run_cifar10.sh 2>&1 \
  | tee -a "../results/raw_logs/E2_you_pas_50k.log"
```

- 配置同 E1（CIFAR-10，DDIM，`solver=euler`，`num_steps=11` 即 NFE=10，`seeds=0-49999`，`batch=16`，`PCA_num=4`，`use_xT=yes`，`schedule_type=polynomial`，`schedule_rho=7`，`max_order=3`，`CUDA_VISIBLE_DEVICES=0`），其中 `get_pas=yes`；teacher 用 `tea_solver=heun`、`tea_NFE=100`（日志 `tea_NFE_gt: 100`）、`tea_seeds=0-4999`（5000 条）；search 用 `epochs=1000`、`early_stop=10`、`learning_rate=0.01`、`loss_type=L1`、`first_time_tau=0.0001`、`others_time_tau=0.0001`、`order=3`。
- para_name：`cifar10-euler-heun-10-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3`（与 E1 的 `...-yes-no-...` 不同，输出目录独立）。
- 原始日志：`results/raw_logs/E2_you_pas_50k.log`（244,932 字节）。

### 6.3 各阶段实测（来自日志与输出目录）

| 阶段 | 实测 |
|---|---|
| 开始 / 结束（日志） | `start 2026-12-16 19:07:44` / `end 2026-12-16 20:54:17` |
| **总耗时** | **6393 秒（1 小时 46 分 33 秒）** |
| ① teacher trajectory | `Generating 5000 teacher trajectory...`，`313/313 [38:24<00:00, 7.36s/batch]` → `tea_traj done.`；输出 `out/traj/cifar10-10-heun-100-0-4999/`，6 个文件共 738,460,752 字节（保留，被忽略） |
| ② search_by_pca 训练 | 日志 `all time points need to be corrected: 4,6,8`、`search done.`；坐标保存到 `out/coordinates/cifar10-euler-heun-10-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3.pkl`（1,033 字节）。修正点与坐标见 6.4 |
| ③ PAS 50k 采样 | `Generating 50000 images ...`，`3125/3125 [59:37<00:00, 1.14s/batch]` → `Done.` |
| ④ FID | `Calculating statistics for 50000 images...` `200/200 [02:04<00:00, 1.60batch/s]` → `Calculating FID...` |
| **FID（官方 `fid.py`）** | **4.34921**（表按两位小数为 **4.35**） |
| 退出码 | `RUN_RC=0`；日志全文无 `Traceback`/`Error`/`Exception` |
| 输出图片 | **50000 个 PNG**，逐张 PIL 检查均为 32×32 RGB，异常 0；合计 **112,515,051 字节** |
| 警告 | 采样阶段 `sample_by_pca.py:289: DeprecationWarning: 'mode' parameter is deprecated ... Pillow 13`（无害） |

说明：日志未给每个阶段单独打时间戳；teacher 38:24、采样 59:37、FID 统计 02:04 来自 tqdm 计时，其余时间包含模型加载、teacher 结果保存、search 训练与 FID 收尾，总耗时以日志首尾时间为准（6393 s）。

### 6.4 搜索到的坐标（日志原文）

```text
searched coordinates dict:
4: tensor([55.1515,  1.2058,  0.1445,  0.0887]). loss_origin: 0.07203143485152302, loss: 0.043490019725106015
6: tensor([54.0566,  4.3664,  0.7893,  0.9391]). loss_origin: 0.0646901241958903, loss: 0.0510591632261063
8: tensor([44.5011, 17.3682,  2.7450,  7.4153]). loss_origin: 0.056663960575486144, loss: 0.05372389871329545
all time points need to be corrected: 4,6,8
search done.
```

### 6.5 与原文及 E1 的对照（照实记录）

- 原文：CIFAR-10，DDPM/DDIM 框架下 DDIM NFE=10 50k，FID **15.69 → 4.37**（加 PAS 后）。
- 本次：E1 baseline FID **15.6841**（两位 15.68），E2 PAS FID **4.34921**（两位 4.35）。
  - E1 对原文 15.69：−0.0059（两位小数 −0.01）；
  - E2 对原文 4.37：−0.0208（两位小数 −0.02）；
  - E2 相对 E1：15.6841 → 4.34921，降低 **11.3349**，约 **72.3%**。
- 与原文两处差异都在 0.01–0.02 级别且略低（更好）；本次为单 seed（seed 0）单次运行，未做多次重复或方差估计；FID 由官方 `fid.py` 对 `stats/cifar10-32x32.npz` 计算，未使用 `pytorch-fid`。
- 登记：`04_实验与日志/实验结果汇总表.md` 的 E2 行已填入（采样 50k、Seed 0、RTX 4060 8GB、`1h46m33s（teacher 38m24s + 采样 59m37s）`、FID `4.35`、日志与 commit、状态 `完成`）；附录 C 已追加 12/16 一行。
- 官方 `pas-official` tracked 文件未修改；checkpoint、stats、teacher traj（约 704 MB）、coordinates、50k 采样输出都保留在被 `.gitignore` 忽略的 `pas-official/` 内，不进入 git。

## 7. Day 2（2026-12-17）：同步 main、图 2 采样对比图、NFE/iPNDM 配置核对

### 7.1 同步 main

- 受限沙箱下 git credential helper 起不来、网络也不通；换完整权限后走代理执行 `git -c http.proxy=http://127.0.0.1:7890 -c https.proxy=http://127.0.0.1:7890 fetch origin` 成功：origin/main 由 `9cc48fa` 更新到 `54d810f`，同时更新了 `origin/feat/gao-extension`、`origin/feat/qu-method`、`origin/feat/wang-visual`。
- `git merge origin/main --no-edit` → `Fast-forward 983d5cc..54d810f`，无冲突；合并后本地 HEAD `54d810f`（合并了 4 条成员分支及组长 E12 等提交）。随后 git push 到 `feat/you-core`。
- Day2 任务清单已读到：`08_过程材料/Day2任务清单.md`；游政航两项 = 采样图各 8 张 + 协助高/汪核对 NFE/iPNDM 配置。
- 工作区里有一个未跟踪文件 `04_实验与日志/差异分析与图2说明_游政航_初稿.md`（非本任务生成，未改动、未提交）。

### 7.2 图 2 采样对比图（真实 E1/E2 50k 输出，各 8 张）

- 脚本：`03_代码/our_changes/make_samples_fig.py`（Pillow + 微软雅黑 `C:/Windows/Fonts/msyh.ttc` / `msyhbd.ttc`）；运行命令：

```powershell
D:\Anaconda\python.exe 03_代码\our_changes\make_samples_fig.py
```

- **取图口径：固定 seeds 0–7，每组 8 张，不挑选、不重采样、不修改内容**；两组同 seed 对应同初始噪声，逐列可对照。源文件：
  - E1 baseline：`03_代码/pas-official/out/cifar10/cifar10-euler-heun-10-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3/000000/000000.png` … `000007.png`（8 张，均 32×32 RGB）。
  - E2 PAS：`03_代码/pas-official/out/cifar10/cifar10-euler-heun-10-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3/000000/000000.png` … `000007.png`（8 张，均 32×32 RGB）。
  - 已核验 16 个源文件全部存在、PIL 均为 32×32 RGB；E1/E2 同 seed 的 MD5 均不同（真实不同样本）；逐张源路径由脚本运行时打印。
- 输出（`figures/`）：
  - `figures/samples.png`：1710×556，102,779 B；2 行×8 列，上行 DDIM baseline（FID 15.68），下行 DDIM + PAS（FID 4.35）；列标 seed 0–7，行标含 FID/NFE=10/CIFAR-10·50k run，底部注明来源与放大方式。
  - `figures/samples_baseline.png`：1458×300，47,934 B；baseline 8 张单图。
  - `figures/samples_pas.png`：1458×300，51,070 B；PAS 8 张单图。
  - 展示方式：32×32 原图最近邻（NEAREST）放大 5 倍到 160×160，仅展示不改内容。已用图片查看核对：中文正常、无裁切/豆腐块，8 列对齐、seed 标签完整。
- 报告占位：`02_报告/报告初稿.md` 图 2 写的是 `figures/samples.png`，与产出一致（报告正文/图注由 Writer/组长负责，本任务未改正文）。供 Writer 使用的口径：各 8 张、固定 seeds 0–7、未挑选；图注可写「DDIM baseline 与 DDIM＋PAS 的 CIFAR-10 采样结果对比（各 8 张，NFE=10，seeds 0–7，固定种子未挑选）」。
- 16 张只作定性展示，不能据此判断 FID；定量结论仍以 E1/E2 的 FID（15.68 / 4.35）为准。

### 7.3 NFE / iPNDM 配置核对（高旻昊、汪汝灵洁）

- 已 fetch 检查 `origin/feat/gao-extension`、`origin/feat/wang-visual`：相对 main 暂无 Day2 新增配置提交（最新仍是 Day1 的 env/log 提交），无法逐行核对二人脚本；以下按 Day2 清单 + 官方代码 + 我们实测给出，详见独立文档 `04_实验与日志/配置核对_NFE与iPNDM_游政航.md`。
- **给高旻昊（E3–E6，NFE=5/20）**：
  - E1/E2 已完成 NFE=10 的 50k；E3–E6 只需 NFE=5 与 20。把副本 `NFE_list` 改 `(5)` / `(20)` 分两次跑，不要 `(5 10 20)` 一口气跑（会重复 NFE=10，多耗约 3 小时）。
  - 先 `QUICK_10K=1` 快速检查（只跑 baseline，输出 `quick10k-...` 不混入 50k），再 `RUN_STAGE=baseline`（E3/E5）、`RUN_STAGE=pas`（E4/E6）。官方入口对 NFE=5/20 无额外限制；`steps=$((NFE+1))` 自动为 6/21，不要手改；teacher 目录按 NFE 分开，重复跑时 `get_tea_traj` 发现目录存在会直接退出复用。
  - `results/nfe.csv` 已预留 `5,,` 与 `20,,`：分别填 `5,<E3 两位>,<E4 两位>`、`20,<E5 两位>,<E6 两位>`；`10,15.68,4.35` 不动；之后由张建宇重画曲线。
- **给汪汝灵洁（E2b、E7/E8）**：
  - 先 `pip install numpy==1.26.4 lpips==0.1.4`（`search_by_pca.py` 第 23 行无条件 `import lpips`，缺它 E8 训练阶段报 `ModuleNotFoundError: No module named 'lpips'`，我们实测踩过）。
  - E2b：`para_name` 不含采样 seeds，只改 seeds 会写入 E2 同一输出目录 → `fid.py` 的 `assert len(dataset_obj) in [10000, 30000, 50000]` 失败或混样本；必须加 `SEEDS_RANGE` 与 `RUN_TAG=e2b` 前缀（文档给两行补丁与命令）或改 `para_name`。方案 A 只换采样 seeds（如 50000-99999）并复用 E2 的 teacher traj；方案 B 同时换 `tea_seeds_list` 独立训练；选哪种要在日志写明。
  - E7/E8：官方 `sample_by_pca.py --solver`、`search_by_pca.py --plug_solver`、`get_tea_traj.py --plug_solver` 的 choice 均含 `ipndm`；`pas_solvers.ipndm_sampler` / `plug_solvers.ipndm_step` 要求 `1<=max_order<=4`，`order_list=(3)` 合法。副本里 `METHOD_list=(ipndm)`，`METHOD_TEA_list=(heun)`、`order_list=(3)`、`NFE_list=(10)`、`get_pas_list=("no" "yes")` 不变；`RUN_STAGE=baseline` 跑 E7、`RUN_STAGE=pas` 跑 E8。
  - E8 的 teacher 目录 `out/traj/cifar10-10-heun-100-0-4999/` 与 E2 相同，`get_tea_traj` 见目录存在直接退出、复用 E2 的 teacher（约省 38 分钟）；`para_name` 含 ipndm，输出与坐标不覆盖 E1/E2。
- **共同防坑**：不要直接 `bash run.sh`（缺 `solvers.py` 会报 `ModuleNotFoundError: No module named 'solvers'`，用 `../our_changes/run_cifar10.sh` 或设 `PYTHONPATH=03_代码/our_changes`）；stats 在 `./stats/cifar10-32x32.npz`；首次 checkpoint 下载后上游返回 `None` 报 `TypeError: expected string or bytes-like object, got 'NoneType'`，再跑一次即可；10k 与 50k 输出目录必须分开；NFE=20 的 PAS 50k 采样约 2 小时级，先 10k、后台跑。
- 未解决：高/汪的 Day2 实际配置尚未 push，等他们推送后可再逐行复核；本任务未改任何他人分支。

### 7.4 产出与提交

- 新增：`figures/samples.png`、`figures/samples_baseline.png`、`figures/samples_pas.png`、`03_代码/our_changes/make_samples_fig.py`、`04_实验与日志/配置核对_NFE与iPNDM_游政航.md`。
- 修改：`logs/day2_you.md`（本节）、`04_实验与日志/附录C_复现日志_模板.md`（追加 12/17 一行）、`03_代码/README.md`（文件表加出图脚本）。
- 未改：`02_报告/报告初稿.md`（图 2 占位已指向 `figures/samples.png`）、结果表 E1/E2 行、任何他人分支；未提交 stats/checkpoint/pas-official/out。
