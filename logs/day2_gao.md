# Day 2 日志 · 高旻昊（feat/gao-extension）

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-17 |
| 成员 | 高旻昊（24281004，分支 `feat/gao-extension`） |
| 用时 | 约 8 小时（依赖补齐、写运行脚本、10k 快速检查、E3–E6 正式 50k） |

## 1. 今日任务（组长分工：NFE 曲线 E3–E6）

| ID | 方法 | NFE | 采样数 | 负责人 | 状态 |
|---|---|---|---|---|---|
| E3 | DDIM baseline | 5 | 50k | 高旻昊 | **完成**（本日志第 5 节） |
| E4 | DDIM + PAS | 5 | 50k | 高旻昊 | **完成**（本日志第 6 节） |
| E5 | DDIM baseline | 20 | 50k | 高旻昊 | **完成**（本日志第 8 节） |
| E6 | DDIM + PAS | 20 | 50k | 高旻昊 | **完成**（本日志第 7 节） |

要求：先跑 10k 快速检查验证流程，再跑 50k 正式结果；不提交 `stats/`、`checkpoints/`、`data/`、`*.bin`、`pas-official/`；不 force push。

## 2. 新增运行脚本：`03_代码/our_changes/run_nfe_gao.sh`

复制自 `run_cifar10.sh`（游政航 `feat/you-core`）的流程，**只改配置开关，不改官方 `pas-official` 任何文件、不改算法**：

| 开关 | 取值 | 作用 |
|---|---|---|
| `NFE_SEL` | `5` / `20` | 选 NFE=5（E3/E4）或 NFE=20（E5/E6），`steps=NFE+1` |
| `RUN_STAGE` | `baseline` / `pas` / `both` | baseline→`get_pas=no`（E3/E5）；pas→`get_pas=yes`（E4/E6，先出 teacher 轨迹 + `search_by_pca` + 采样） |
| `QUICK_10K` | `1` / `0` | `1`：`seeds=0-9999`、`para_name` 加 `quick10k-` 前缀做 10k 快速检查；`0`（默认）：`seeds=0-49999` 正式 50k |
| `BATCH_SIZE` | 默认 `16` | 8GB 显存；OOM 时改 `8` |
| `GPU_INDEX` | 默认 `0` | `CUDA_VISIBLE_DEVICES` |

其余超参与 `run_cifar10.sh` 完全一致：`METHOD=euler`、`METHOD_TEA=heun`、`tea_NFE=100`、`tea_seeds=0-4999`、`PCA_num=4`、`use_xT=yes`、`tau=0.0001`、`schedule_type=polynomial`、`schedule_rho=7`、`max_order=3`、`loss_type=L1`、`learning_rate=0.01`、`epochs=1000`、`early_stop=10`、`cal_fid=yes`。

脚本开头自动 `cd` 到 `03_代码/pas-official`、通过 `PYTHONPATH` 加载 `our_changes/solvers.py`（上游 `ea6951b` 缺 `solvers.py` 的占位模块），并做 preflight 检查（torch/CUDA/checkpoint/stats；**当时漏了 `click`/`tqdm`，见第 3 节**）。

## 3. 依赖补齐（`(pas)` 环境）

第一次启动采样即报错退出：

```
ModuleNotFoundError: No module named 'click'
```

两段（`sample_by_pca.py`、`fid.py`）都在 `import click` 处直接失败，`png count: 0`，未生成图片。原因是官方 `environment.yml` 列了 `click`，但建环境时只装了 torch/torchvision/numpy/scipy/lpips/pytorch-fid 等，漏了它。

解决（Ubuntu `(pas)` 下）：

```bash
pip install click tqdm requests psutil -i https://pypi.tuna.tsinghua.edu.cn/simple
```

实际安装：click 8.1.8、requests 2.32.5、psutil 7.2.2（及依赖 certifi 2026.11.20、charset_normalizer 3.5.3、idna 3.20、urllib3 2.6.3）；tqdm 4.70.1 原已存在。

## 4. 10k 快速检查（NFE=5 DDIM baseline，仅验证流程）

命令（Ubuntu `(pas)`，终端目录 `~`）：

```bash
QUICK_10K=1 NFE_SEL=5 RUN_STAGE=baseline bash "/mnt/c/Users/li/Desktop/ml-final-pas/03_代码/our_changes/run_nfe_gao.sh"
```

| 项 | 实测 |
|---|---|
| 起止 | `18:20:01` → `18:28:25`，总耗时 **8m24s（504 s）** |
| 采样 | `625/625 [07:11<00:00, 1.45batch/s]`（10k ÷ batch 16 = 625 批）→ `Done.` |
| FID | Inception 权重首次自动从 NGC 下载到 `~/.cache/dnnlib`（约 95MB）→ `40/40 [00:34]` → **51.3601** |
| 输出 | `out/cifar10/quick10k-cifar10-euler-heun-5-yes-no-...`，`png count: 10000` |
| 日志 | 仅终端输出，**未单独落盘**（不影响正式 E3） |

> 10k 快速检查只是验证流程，FID 偏高（50k 参考统计 + 10k 样本），**不作为正式结果、不写入 `results/nfe.csv`**。

## 5. E3 正式 50k（DDIM baseline，NFE=5）

命令（Ubuntu `(pas)`，终端目录 `~`，`tee` 存原始日志）：

```bash
NFE_SEL=5 RUN_STAGE=baseline bash "/mnt/c/Users/li/Desktop/ml-final-pas/03_代码/our_changes/run_nfe_gao.sh" 2>&1 | tee /mnt/c/Users/li/Desktop/ml-final-pas/results/raw_logs/E3_gao_baseline_50k.log
```

实际配置（脚本打印的 `para_name` 与日志确认）：

| 项 | 值 |
|---|---|
| 方法 | DDIM baseline：`get_pas=no`，`solver=euler`，`num_steps=6`（NFE=5 → steps=NFE+1），`schedule_type=polynomial`，`schedule_rho=7`，`max_order=3`，`use_xT=yes` |
| 采样数 / seeds | 50000，`--seeds=0-49999`（3125 批 × batch 16） |
| 硬件 | RTX 4060 Laptop 8GB（WSL2 + torch 2.5.1+cu121，GPU 0，batch 16） |
| para_name | `cifar10-euler-heun-5-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3` |
| 输出目录 | `03_代码/pas-official/out/cifar10/cifar10-euler-heun-5-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3/` |
| 原始日志 | `results/raw_logs/E3_gao_baseline_50k.log`（220,846 字节） |

### 实测结果

| 项 | 实测 |
|---|---|
| 起止 | `start: 2026-12-17 18:32:02` → `end: 19:13:33`，总耗时 **41m31s** |
| 采样 | `3125/3125 [38:16<00:00, 1.36batch/s]`（末尾阶段 1.41 batch/s）→ `Done.`（约 38 分 16 秒） |
| FID 阶段 | 加载 `./stats/cifar10-32x32.npz` 与 Inception-v3（已缓存，未重复下载）；`Calculating statistics for 50000 images... 200/200 [02:29<00:00, 1.34batch/s]`；`Calculating FID...`（FID 阶段共约 3 分 08 秒）|
| **FID** | **49.6486**（原始 4 位小数；按表规两位为 **49.65**） |
| 输出图片 | `png count: 50000`（50000 张 PNG，32×32） |
| 日志警告 | 仅 NCCL 进程组未 destroy（PyTorch 2.4+ 正常提示）与 Pillow `mode` 参数 DeprecationWarning，无害 |
| 退出/失败 | 无报错，正常结束 |

### 对照说明（照实记录）

- 原文：CIFAR-10，DDIM，**NFE=10**，50k，FID **15.69**。
- 本次 E3 是 **NFE=5**（曲线点），不是原文直接对照值，因此不能和 15.69 比高低；
- 与组内 E1（NFE=10 DDIM baseline，50k，FID 15.68）相比，NFE 从 10 降到 5 后 FID 升到 49.65，符合“步数越少、生成质量越差”的预期；
- 同 NFE=5 下与 E4（NFE=5 + PAS，FID 17.26）对比看 PAS 的提升（见第 6 节）。

## 6. E4 正式 50k（DDIM + PAS，NFE=5）

命令（Ubuntu `(pas)`，终端目录 `~`，`tee` 存原始日志）：

```bash
NFE_SEL=5 RUN_STAGE=pas bash "/mnt/c/Users/li/Desktop/ml-final-pas/03_代码/our_changes/run_nfe_gao.sh" 2>&1 | tee /mnt/c/Users/li/Desktop/ml-final-pas/results/raw_logs/E4_gao_pas_nfe5_50k.log
```

配置（脚本打印的 `para_name` 与日志确认）：

| 项 | 值 |
|---|---|
| 方法 | DDIM + PAS：`get_pas=yes`，`solver=euler`，`tea_solver=heun`，`num_steps=6`（NFE=5 → steps=NFE+1），`tea_NFE=100`，`tea_seeds=0-4999`，`PCA_num=4`，`use_xT=yes`，`order=3`，`schedule_type=polynomial`，`schedule_rho=7`，`learning_rate=0.01`，`loss_type=L1`，`epochs=1000`，`early_stop=10` |
| 采样数 / seeds | 50000，`--seeds=0-49999`（3125 批 × batch 16） |
| 硬件 | RTX 4060 Laptop 8GB（WSL2 + torch 2.5.1+cu121，GPU 0，batch 16） |
| para_name | `cifar10-euler-heun-5-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3` |
| 输出目录 | `03_代码/pas-official/out/cifar10/cifar10-euler-heun-5-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3/` |
| 原始日志 | `results/raw_logs/E4_gao_pas_nfe5_50k.log`（246,085 字节） |

### 实测结果

| 项 | 实测 |
|---|---|
| 起止 | `start: 2026-12-17 19:24:57` → `end: 20:58:12`，总耗时 **1h33m15s** |
| teacher 轨迹 | `313/313 [45:16<00:00, 8.68s/batch]` → `tea_traj done.`（输出 `out/traj/cifar10-5-heun-100-0-4999/`，6 个文件） |
| PCA 搜索 | `search_by_pca` 完成，坐标 `out/coordinates/cifar10-euler-heun-5-yes-yes-...pkl` 落盘 |
| PAS 采样 | `3125/3125 [40:57<00:00, 1.24batch/s]` → `Done.` |
| FID 阶段 | `200/200 [02:29<00:00]` → `Calculating FID...` |
| **FID** | **17.2585**（原始 4 位小数；按表规两位为 **17.26**） |
| 输出图片 | `png count: 50000`（子目录 `000000`、`001000`…） |
| 日志警告 | 仅 NCCL 进程组未 destroy 提示与 Pillow `mode` 参数 DeprecationWarning，无害 |
| 退出/失败 | 无报错，正常结束 |

### 对照说明

- 同 NFE=5：baseline（E3）FID 49.65 → PAS（E4）FID **17.26**，PAS 在低步数下把质量拉回；
- 与 E1（NFE=10 baseline，15.68）接近，符合“PAS 用少步数追回多步数质量”的预期；
- 与 E2（NFE=10 PAS，4.35）相比，NFE=5 仍差一些，等 E5/E6（NFE=20）补齐曲线后一起看趋势。

## 7. E6 正式 50k（DDIM + PAS，NFE=20）

命令（后台运行，日志重定向保存）：

```bash
cd ml-final-pas
nohup env BATCH_SIZE=32 NFE_SEL=20 RUN_STAGE=pas bash "03_代码/our_changes/run_nfe_gao.sh" > "results/raw_logs/E6_gao_pas_nfe20_50k.log" 2>&1 &
```

配置（脚本打印的 `para_name` 与日志确认）：

| 项 | 值 |
|---|---|
| 方法 | DDIM + PAS：`get_pas=yes`，`solver=euler`，`tea_solver=heun`，`num_steps=21`（NFE=20 → steps=NFE+1），`tea_NFE=100`，`tea_seeds=0-4999`，`PCA_num=4`，`use_xT=yes`，`order=3`，`schedule_type=polynomial`，`schedule_rho=7`，`learning_rate=0.01`，`loss_type=L1`，`epochs=1000`，`early_stop=10` |
| 采样数 / seeds | 50000，`--seeds=0-49999`（1563 批 × batch 32） |
| 硬件 | RTX 4090 24GB（torch 2.5.1+cu121，GPU 0，batch 32） |
| para_name | `cifar10-euler-heun-20-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3` |
| 输出目录 | `03_代码/pas-official/out/cifar10/cifar10-euler-heun-20-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3/` |
| 原始日志 | `results/raw_logs/E6_gao_pas_nfe20_50k.log`（276,686 字节） |

### 实测结果

| 项 | 实测 |
|---|---|
| 起止 | `start: 2026-12-17 21:05:05` → `end: 21:34:35`，总耗时 **29m30s** |
| teacher 轨迹 | `157/157 [08:54<00:00, 3.36s/batch]` → `tea_traj done.`（5000 条，输出 `out/traj/cifar10-20-heun-100-0-4999/`，6 个文件） |
| PCA 搜索 | `search_by_pca` 收敛并 `search done.`，坐标 `out/coordinates/cifar10-euler-heun-20-yes-yes-...pkl` 落盘 |
| PAS 采样 | `1563/1563 [16:08<00:00, 1.64batch/s]` → `Done.` |
| FID 阶段 | `200/200 [00:34<00:00]` → `Calculating FID...` |
| **FID** | **2.6393**（原始 4 位小数；按表规两位为 **2.64**） |
| 输出图片 | `png count: 50000` |
| 日志警告 | 仅 NCCL 进程组未 destroy 提示与 Pillow `mode` 参数 DeprecationWarning，无害 |
| 退出/失败 | 无报错（grep `Traceback`/`Error`/`out of memory` 为 0），正常结束 |

### 对照说明

- PAS 纵向对比：NFE=5（E4）17.26 → NFE=10（E2）4.35 → **NFE=20（E6）2.64**，随步数增加单调下降、幅度合理；
- 同 NFE=20 下与 E5（DDIM baseline，FID 6.06）对比：PAS 把 FID 从 6.06 降到 2.64（约 2.3 倍），增益明显；
- batch 32 与 batch 16 结果等价：官方脚本用 `StackedRandomGenerator` 为每个 seed 建独立生成器，逐样本独立；E4 与 E6 的 teacher 轨迹搜索初始坐标（55.39 / 55.43）基本一致，交叉验证了这一点。

## 8. E5 正式 50k（DDIM baseline，NFE=20）

命令（后台运行，日志重定向保存）：

```bash
cd ml-final-pas
nohup env BATCH_SIZE=32 NFE_SEL=20 RUN_STAGE=baseline bash "03_代码/our_changes/run_nfe_gao.sh" > "results/raw_logs/E5_gao_baseline_nfe20_50k.log" 2>&1 &
```

配置（脚本打印的 `para_name` 与日志确认）：

| 项 | 值 |
|---|---|
| 方法 | DDIM baseline：`get_pas=no`，`solver=euler`，`num_steps=21`（NFE=20 → steps=NFE+1），`schedule_type=polynomial`，`schedule_rho=7`，`max_order=3`，`use_xT=yes` |
| 采样数 / seeds | 50000，`--seeds=0-49999`（1563 批 × batch 32） |
| 硬件 | RTX 4090 24GB（torch 2.5.1+cu121，GPU 0，batch 32） |
| para_name | `cifar10-euler-heun-20-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3` |
| 输出目录 | `03_代码/pas-official/out/cifar10/cifar10-euler-heun-20-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3/` |
| 原始日志 | `results/raw_logs/E5_gao_baseline_nfe20_50k.log`（431,711 字节） |

### 实测结果

| 项 | 实测 |
|---|---|
| 起止 | `start: 2026-12-17 21:52:39` → `end: 22:08:39`，总耗时 **16m00s** |
| 采样 | `1563/1563 [15:06<00:00, 1.75batch/s]` → `Done.`（约 15 分 06 秒） |
| FID 阶段 | 加载 `./stats/cifar10-32x32.npz` 与 Inception-v3；`200/200 [00:35<00:00]` → `Calculating FID...`（约 48 秒） |
| **FID** | **6.06416**（日志输出值；按表规两位为 **6.06**） |
| 输出图片 | `png count: 50000` |
| 日志警告 | 仅 NCCL 进程组未 destroy 提示，无害 |
| 退出/失败 | 无报错（grep `Traceback`/`Error`/`out of memory` 为 0），正常结束 |

### 对照说明

- baseline 纵向对比：NFE=5（E3）49.65 → NFE=10（E1）15.68 → **NFE=20（E5）6.06**，随步数增加单调下降、收益递减；
- 同 NFE=20 对比 PAS：baseline 6.06 → PAS（E6）2.64，约降 56%（质量约为 baseline 的 2.3 倍）；
- PAS 与 baseline 曲线：NFE=5 时 49.65 → 17.26、NFE=10 时 15.68 → 4.35、NFE=20 时 6.06 → 2.64，PAS 在三个点均明显优于同 NFE baseline。

## 9. 登记

- `results/nfe.csv`：`5,49.65,17.26`、`10,15.68,4.35`、`20,6.06,2.64`
- `04_实验与日志/实验结果汇总表.md`：主表 E3–E6 行全部填完整；第 6 节快速检查表有 12/17 高旻昊 10k 行（FID 51.36）
- `04_实验与日志/附录C_复现日志_模板.md`：日志表追加 12/17 高旻昊四行（E3、E4、E6、E5）
- `results/raw_logs/E3_gao_baseline_50k.log`、`results/raw_logs/E4_gao_pas_nfe5_50k.log`、`results/raw_logs/E5_gao_baseline_nfe20_50k.log`、`results/raw_logs/E6_gao_pas_nfe20_50k.log`：原始日志已落盘

commit：`ee015ae feat(gao): add run_nfe_gao.sh and record E3 NFE=5 baseline 50k (FID 49.65)`（已 push 到 `feat/gao-extension`）；E4 记录另起 commit：`2905e03 feat(gao): record E4 NFE=5 PAS 50k (FID 17.26)`；E6 记录 commit：`2cfb566 feat(gao): record E6 NFE=20 PAS 50k (FID 2.64)`；E5 记录 commit：`6c39654 feat(gao): record E5 NFE=20 baseline 50k (FID 6.06)`（均已 push 到 `feat/gao-extension`）。

## 10. 下一步

1. E3–E6 四个正式 50k 全部完成，NFE 曲线（baseline 与 PAS 各 3 点）数据已写入 `results/nfe.csv` 与汇总表；
2. 报告/PPT：可据此画 FID–NFE 曲线（baseline：49.65 → 15.68 → 6.06；PAS：17.26 → 4.35 → 2.64）并写结果分析；
3. 分支 `feat/gao-extension` 待组长统一合并。
