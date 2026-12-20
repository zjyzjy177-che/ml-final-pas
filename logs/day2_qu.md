# Day 2 日志 · 曲慧怡（feat/qu-method）

> 日期：2026-12-17
> 分支：`feat/qu-method`，起点为 main `54d810f`（已合并 4 条成员分支）
> 机器：DESKTOP-2HMDVPT，Windows 11 + WSL2 Ubuntu，RTX 4060 Laptop 8GB（8188 MiB），conda 环境 `pas`（Python 3.9.25 / torch 2.3.1+cu121 / numpy 1.26.4）

## 1. 今天负责的三件事

| 任务 | 状态 |
|---|---|
| PCA 维数消融 E9（PCA_num=2）/ E10（3）/ E11（4） | 三组均完成，FID 5.42531 / 5.09282 / 4.3516 |
| FID 独立复核 | 完成，官方实现 5.42531、pytorch-fid 13.84758，跨实现不可直接比，结论见 `logs/fid_check.md` |
| 报告 2–4 节 + 差异分析 | 2–4 节初稿已写完，6.2 节已填 E9 / E11 全部数字与三点分析 |

## 2. 开工准备

1. `git checkout main && git pull origin main` 到 `54d810f`（fast-forward，33 个文件 +2015 行）。
2. `git checkout feat/qu-method && git merge main`，分支快进到同一提交。
3. 读 `08_过程材料/Day2任务清单.md`、`03_代码/README.md`、`logs/day2_you.md`、`AGENTS.md`。
4. 确认 FID 参考统计量。`fid.py` 的 docstring 里写明官方直链，不需要 Google Drive：
   ```bash
   curl -L -o stats/cifar10-32x32.npz https://nvlabs-fi-cdn.nvidia.com/edm/fid-refs/cifar10-32x32.npz
   ```
   实测本机可下（33 MB），已放到 `03_代码/pas-official/stats/`（在 gitignore 内，不入库）。

## 3. PCA 消融脚本设计

新增 `03_代码/our_changes/run_pca_ablation.sh`，不改官方代码，也不改游政航的 `run_cifar10.sh`。

设计要点：

- `PCA_NUM_LIST` 循环要跑的维数（E9 用 `2`，E11 用 `4`），这样两次运行共用一套超参。
- 除 `PCA_num` 外所有超参与 E1/E2 完全一致：`dataset=cifar10`、`solver=euler`（DDIM）、`tea_solver=heun`、`tea_NFE=100`、`tea_seeds=0-4999`、`NFE=10`（steps=11）、`batch=16`、`seeds=0-49999`、`schedule=polynomial`、`rho=7`、`loss=L1`、`lr=0.01`、`tau=0.0001`、`order=3`、`use_xT=yes`、`epochs=1000`、`early_stop=10`。
- teacher 轨迹目录为 `out/traj/cifar10-10-heun-100-0-4999/`，与 `PCA_num` 无关，因此 E11 可用 `SKIP_TEACHER=1` 直接复用 E9 生成的轨迹，省一次约 34 分钟的 teacher 采样。
- 缺 `stats/cifar10-32x32.npz` 时脚本直接退出并打印下载命令，避免跑到 FID 阶段才失败。

产物 `para_name` 与官方命名规则一致，可据此定位输出目录：

- E9（PCA_num=2）：`cifar10-euler-heun-10-yes-yes-0.0001-0.0001-100-0-4999-2-polynomial-0.01-L1-3`
- E11（PCA_num=4）：`cifar10-euler-heun-10-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3`

## 4. E9 首次运行失败与修复

第一次启动 E9，约 90 秒后失败，日志尾部如下：

```
Loading the pre-trained diffusion model from "None"...
TypeError: expected string or bytes-like object
  at get_tea_traj.py:83 create_model → dnnlib/util.py:401 open_url → re.match(url)
```

原因有两处，其中一处只是日志问题，另一处是已知的上游行为：

1. **checkpoint 首次下载后的 `model_path=None`。** 本次是这台机器第一次运行，脚本自动从 `nvlabs-fi-cdn.nvidia.com` 下载 EDM CIFAR-10 checkpoint（213 MB，53 秒，平均 4.2 MB/s）。下载完成后，`check_file_by_key` 在当次进程里返回 `None`，`model_path` 为 `None` 直接传进 `dnnlib.util.open_url`，`re.match` 拿到 `None` 抛 `TypeError`。游政航在 `logs/day2_you.md` 里已记录过同一现象：**首次下载后直接再运行一次即可**，checkpoint 已在位时正常。本次重跑验证了这一点，日志出现 `Model already exists: ...` 后正常进入 teacher 采样。
2. **日志重定向路径写错。** 在 `03_代码/pas-official/` 下运行时，`../results/raw_logs/` 实际指向 `03_代码/results/raw_logs/`，该目录不存在，`tee` 报 `No such file or directory`，第一次运行的日志没有落盘。正确路径是 `../../results/raw_logs/`（`pas-official` → `03_代码` → 仓库根）。重跑时改为直接重定向到绝对路径，日志已正常写入 `results/raw_logs/E9_qu_pca2_50k.log`。

结论：不需要改代码，重跑即可；但日志路径要按仓库层级写对，否则失败运行会没有原始日志，不符合 AGENTS.md 第 5 条第 2 款。

## 4.1 采样阶段的两个实测观察

**(1) 自适应搜索的实际判定结果。** E9 的搜索日志把每个时间点的判定都打了出来，NFE=10（steps=11）的十一个时间点中只有 4、6、8 三个点判为需要修正，其余八个点 `Tau_result` 均低于阈值 1e-4，直接沿用原方向。因此 E9 的实际参数量是 3 × 2 = 6 个，E11（PCA_num=4）是 3 × 4 = 12 个，与原文“约 12 个参数”吻合。这条数据可以直接用于报告第 6 章。

**(2) 采样写盘的开销。** 采样把图片写到 `out/cifar10/<para_name>/`，该目录位于 `/mnt/c`（Windows 文件系统的 WSL 挂载点，drvfs）。实测在 `pas` 环境里往 `/mnt/c` 写 400 个 1.6 KB 文件耗时 4.43 秒（约 11 ms/个），同样的操作在 WSL 原生 ext4（`/home`）下几乎为 0。E9 每 batch 写 16 张，对应约 0.18 秒，占单 batch 时间（约 1.25 秒）的 15% 左右，不是主要瓶颈，但把输出目录放在 ext4 上再拷回仓库是可行的提速手段。

另外记录一个现象：E9 运行期间我并行做过若干安装与基准测试，采样速度出现多次尖峰（tqdm 一度显示数百秒/batch），恢复静默后即回到 1.2–1.3 秒/batch。结论是这台机器上不要让其他重负荷任务与采样并行，shared GPU 环境下的干扰比预期明显。

## 4.2 E9 正式结果

| 项 | 值 |
|---|---|
| 配置 | PCA_num=2，NFE=10，DDIM（euler），50k，seed 0，batch 16 |
| 起止 | 2026-12-17 11:27:02 → 14:23:26，总 2h56m24s |
| 分段耗时 | teacher 复用（E9 首次已生成，36m49s）；search 约 5m；50k 采样约 2h09m；FID 约 2m05s |
| FID | **5.42531**（官方 `fid.py`） |
| 样本核对 | 50 个子目录 × 1000 张，`png: 50000` |
| 原始日志 | `results/raw_logs/E9_qu_pca2_50k.log` |
| 统计量 | `E9_PCA2_official_inception_stats.npz`（33.6 MB，本机 CPU 复算 5.42420），供外部 CPU 复核，用法见 `08_过程材料/E13交接说明_曲慧怡.md` |

与对照组的差距：相对 E2（PCA_num=4，4.34921）上升 1.0761，相对升幅 24.7%；相对 DDIM 基线 E1（15.6841）仍低 65%。把每点坐标从 4 个减到 2 个、参数从 12 个减到 6 个，质量退了一档但没有崩，说明轨迹能量确实集中在前两个主方向上，同时第四个方向的贡献并非可以忽略。

E11 于 14:33:10 首次启动（被 WSL 回收，见 4.5），14:38:45 重启后跑通，复用 teacher 轨迹。日志中出现的 `Time point 0 cannot be corrected. Because PCA_num: 4.` 是官方 `search_by_pca.py` 第 314 至 316 行的硬性分支，原因是首个时间点的第一坐标以当前方向的 L2 范数初始化，占去一个自由度，剩余维度不足以容纳 4 维 PCA 基。E2 的日志里同样有这一行，两者判定集合都是 4、6、8。因此 E11 与 E2 的差别只剩运行环境，可以作为一次确定性重跑。

## 4.3 E11 正式结果

| 项 | 值 |
|---|---|
| 配置 | PCA_num=4，NFE=10，DDIM（euler），50k，seed 0，batch 16 |
| 起止 | 2026-12-17 14:38:45 → 15:56:57，总 1h18m12s |
| 分段耗时 | search 约 20m；50k 采样约 67m（1.26–1.32 s/batch，3125 batch）；FID 约 2m07s |
| FID | **4.3516** |
| 样本核对 | 50 个子目录，`find -name "*.png"` 计数 50000 |
| 原始日志 | `results/raw_logs/E11_qu_pca4_50k.log` |
| 统计量 | `E11_PCA4_official_inception_stats.npz`（33.6 MB，本机 CPU 复算 4.35079），供外部 CPU 复核，用法见 `08_过程材料/E13交接说明_曲慧怡.md` |

与 E2 的 4.34921 相差 0.0024，相对偏差 0.06%。这条数据把“PCA_num 从 4 降到 2 使 FID 上升 1.08”稳稳地钉在真实效应上，因为重复性偏差比它小三个数量级。

## 4.4 E10 结果（PCA_num=3）

| 项 | 值 |
|---|---|
| 配置 | PCA_num=3，NFE=10，DDIM（euler），50k，seed 0，batch 16 |
| 起止 | 2026-12-17 22:20:12 → 23:34:07，总 1h13m55s |
| 分段耗时 | search 约 6m；50k 采样约 65m；FID 约 2m |
| FID | **5.09282** |
| 样本核对 | 50 个子目录，`find -name "*.png"` 计数 50000 |
| 修正点 | 4、6、8（与其余三组一致），参数 3 × 3 = 9 |
| 原始日志 | `results/raw_logs/E10_qu_pca3_50k.log` |

四组数字排开是 15.6841（基线）、5.42531（PCA_num=2）、5.09282（3）、4.3516 / 4.34921（PCA_num=4，两次独立运行）。单调下降，没有平台。从 4 降到 3 损失 0.74，从 3 降到 2 只损失 0.33，第四个主方向的边际价值反而高于第三个，与原文“3 至 4 个略好”的表述不一致。报告按实测写，不套原文结论。

## 4.5 E11 首次启动被回收与两个仓库级问题

**(1) `nohup` 加 `setsid` 也挡不住 WSL 会话回收。** E11 第一次用 `nohup setsid ... &` 启动，14:33:10 打出 `[2/4] search_by_pca` 后，约 10 分钟再查看时 GPU 占用 0%、`ps` 里没有任何 python 进程，日志停在 `Time point 0 cannot be corrected`。判断是启动它的 WSL 会话退出后整个进程组被回收，`nohup` 只能挡 SIGHUP，挡不住 WSL 关闭发行版实例。改为由 PowerShell 后台任务托管一个**前台**的 `wsl bash -lc "..."`，让 wsl 进程常驻，14:38:45 重启后正常进入 search（GPU 88%、显存 1032 MiB）。这条对全组都有用，尤其是准备跑长任务的队友。

**(2) Windows 的 `core.autocrlf=true` 会把 `.sh` 检出成 CRLF。** `git ls-files --eol` 显示 `run_cifar10.sh` 的工作副本是 `w-crlf`，在 WSL 里执行会报 `$'\r': command not found`。已新增仓库级 `.gitattributes`，对 `*` 统一 `eol=lf`，并显式声明 `*.sh`、`*.py`、`*.md`、`*.csv` 为 LF，图片与模型权重声明为 binary，避免不同机器上互相污染。

## 5. FID 独立复核

任务要求用已保存的 50k 样本重算 FID。样本都在各自机器上、`*.npz` 与大文件进不了仓库，跨机传 50k PNG 的渠道也还没定，因此本轮在本机用自己产出的 50k 样本做了两条路径。

1. **同实现重算**：E9 运行时 `[4/4] FID` 阶段由官方 `fid.py` 直接算出 5.42531，属于同一实现、同一参考量的口径。
2. **跨实现复核**：新增 `03_代码/our_changes/fid_recheck_qu.py`，用 `pytorch-fid 0.3.0` 的 InceptionV3 与相同的官方参考统计量（`stats/cifar10-32x32.npz` 的 `mu`/`sigma`）重算，得到 13.84758。

结论是两套实现的数值不可直接比较，差值 8.42 不是生成质量的真实差异。原因有三条，任一条都足以破坏可比性：其一，参考统计量由官方 detector 生成，换用 pytorch-fid 的特征提取器等于拿 A 空间特征比 B 空间参考量；其二，官方 `fid.py` 送入 detector 的是 0–255 的 uint8 张量，pytorch-fid 走 `[0,1]` 再映射到 `[-1,1]`；其三，32×32 图被放大到 299 需要上采样，两者的插值与抗锯齿实现不同，低分辨率数据集对这一点尤其敏感。

尝试过补一条严格路径，即用 pytorch-fid 自己重算 CIFAR-10 训练集统计量，需要 50000 张真实图。今日两条公开源都被限速到不可接受的程度，`cs.toronto.edu` 约 12 KB/s、fastai S3 约 22 KB/s，163 MB 分别要 3.8 小时与 2.1 小时，只能放弃。真正的独立复核交给张建宇的 E13（Mac CPU 重算已保存样本，属同实现换机器）。

因此正式表只认官方 `fid.py`，报告中如引用文献 FID 必须注明实现来源。完整记录见 `logs/fid_check.md`。

## 6. 报告写作

- `02_报告/sections/02_相关工作与创新点_曲慧怡.md`：三条研究脉络（免训练求解器、低维轨迹工作、训练式少步生成）与 PAS 的分界表。
- `02_报告/sections/03_方法精读_曲慧怡.md`：整体流程图文字说明、两个核心观察、PCA 校正与自适应搜索的公式、四步回答“为什么约十个参数就够”、与蒸馏方法的对比表。
- `02_报告/sections/04_论文实验_曲慧怡.md`：原文实验设置、CIFAR-10 主表、FFHQ 表、四组消融，只写原文结果，不含我们的复现数字。
- 报告初稿的 2–4 节占位已由上述三份 section 取代，待张建宇整合进 `报告初稿.md`。

## 7. 待办

- [x] E9 结果登记（结果汇总表、`results/summary.csv`、附录 C）
- [x] E11 运行（复用 teacher 轨迹，FID 4.3516）
- [x] E10 补跑（PCA_num=3，FID 5.09282）
- [x] FID 复核结论文档 `logs/fid_check.md`
- [x] 报告 6.2 节 PCA 消融（E9 / E10 / E11 全部数字已填）
- [x] 本轮产物提交并推送到 `feat/qu-method`
- [ ] 50k 样本交给张建宇做 E13 的渠道待定（替代方案已就绪：`E9_PCA2_official_inception_stats.npz` + `fid_from_stats.py`，纯 CPU 复算，实测 5.42420；交接说明见 `08_过程材料/E13交接说明_曲慧怡.md`，状态待发送）
