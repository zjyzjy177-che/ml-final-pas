# 个人贡献声明

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 组号 | 曲慧怡 / 24281014 / 第 6 组 |
| 分工角色 | GPU4 复核/消融 + 方法 |

## 我承担的分工任务

- 在 RTX 4060 8GB 上配置 WSL2 + CUDA + PAS 环境（GPU4）。
- 精读论文第 3 节（PCA 子空间、坐标学习、自适应搜索），写方法笔记。
- 撰写报告：引言、相关工作与创新点、方法精读（含流程图文字说明）、论文实验。
- 独立复核 FID：用已保存样本重跑一次 FID，确认与主实验一致。
- 在 GPU4 上跑 PCA 维数消融（PCA_num=2/4，E9/E11；后加跑 PCA_num=3，E10）。
- 与原文数值对比，分析差异原因（数据版本、随机性、算力、实现细节）。

## 实际完成工作详述

- 配置 GPU4 的 WSL2 + CUDA + PAS 环境：Ubuntu + Python 3.9.25 + torch 2.3.1+cu121，`torch.cuda.is_available()=True`，compute capability 8.9。产出 `env/setup_notes.md` 我这一行的实测记录、`env/setup_wsl_pas.sh`、`env/requirements-pas-py39-cu121.txt`（45 个包钉死版本）；commit `971b720`、`fc5608c`。
- 完成方法笔记 `notes/method.md`（58 行），精读 3.1–3.3，并把“为什么 10 个参数够”整理成四步答辩口径：参数自然规模 4N → 自适应搜索压到 10–12 → 曲率信息跨样本共享 → 去掉自适应搜索反而不如 DDIM；commit `971b720`。
- 撰写报告第 1–4 节初稿（引言、相关工作与创新点、方法精读、论文实验，四份分节稿合计约 8 千字）与第 6.2 节 PCA 维数消融（约 3 千字），产出 `02_报告/sections/01_引言_曲慧怡.md`、`02/03/04/06_2` 五份分节稿；commit `4580594`、`967dae9`、`e4ec1a0`、`655d81e`。
- 独立跑 FID 复核：官方 `fid.py` 得 5.42531，pytorch-fid 0.3.0 用同一批图与官方参考量得 13.84758，差 8.42，归因为参考统计量来源、输入尺度、32→299 上采样实现三处不同，结论写进 `logs/fid_check.md` 并判定跨实现 FID 不可直接比较；另写 `03_代码/our_changes/fid_from_stats.py`，用统计量在 CPU 上复算得 5.42420（与 GPU 差 0.0011）；commit `e4ec1a0`、`eefa6c3`。
- 完成 PCA 维数消融三组 50k 正式结果：E9（PCA_num=2）FID 5.42531、E10（PCA_num=3）5.09282、E11（PCA_num=4）4.3516；E11 与队友 E2 的 4.34921 仅差 0.0024（0.06%），构成给定 seed 下的确定性证据；原始日志 `results/raw_logs/E9_qu_pca2_50k.log`、`E10_qu_pca3_50k.log`、`E11_qu_pca4_50k.log`；commit `e4ec1a0`、`655d81e`、`d9f1b81`。
- 完成“原文 vs 我们”的差异分析：报告 6.2.4 第四条明确标注本文三档单调下降、无原文所说平台，并给出两种可能来源，同时给出参数压缩档位的取舍建议；commit `655d81e`。

## 遇到的问题与解决过程

- 问题：PCA 基 U 与“采样方向”的关系看不懂，不清楚可学坐标 C 到底在学什么。
  解决：把 U 理解为“允许移动的方向”、C 理解为“每个方向走多远”，用二维投影类比建立直觉；再对照源码 `CoordinateSearcher(cur_d, PCA_num)` 的初始化，确认首个时间点用当前方向的 L2 范数占去一个自由度。结论写进 `notes/method.md`。
- 问题：装环境时清华源下 cudnn 包 731 MB 被限速到 229 kB/s，跑了 24 分钟仍未下完；`pip install numpy` 默认装 2.0，与 torch 2.3.1 冲突。
  解决：nvidia 相关依赖改走官方源 `--index-url download.pytorch.org/whl/cu121`，速度恢复到 14 MB/s；numpy 钉在 `numpy==1.26.4`；conda 新版需先执行 `conda tos accept` 才能建环境。三条都写进 `env/setup_notes.md`。
- 问题：E9 第一次启动报 `Loading the pre-trained diffusion model from "None"`，随后在 `create_model` 处抛 `TypeError`。
  解决：首次运行自动下载 EDM checkpoint（213 MB），当次 `check_file_by_key` 返回 None 导致路径为空字符串，重跑即通过。确认为一次性初始化问题，不是配置错误，已记进 `logs/day2_qu.md`。
- 问题：E11 用 `nohup setsid` 启动后约 10 分钟进程消失、GPU 占用回到 0%。
  解决：判定为 WSL 会话回收，`nohup` 挡不住。改为由 Windows 侧后台任务托管一个前台 `wsl bash -lc "..."` 进程，稳定跑完，总耗时 1 小时 18 分 12 秒。
- 问题：E9 采样中途单 batch 耗时从 1.3 秒恶化到数百秒，像是卡死。
  解决：逐项排除内存不足、CPU 抢占、GPU 降频、磁盘写入，最终定位为同机并行重负载争抢资源；停掉并行任务后速度立刻恢复，未影响最终 FID。
- 问题：FID 复核结果与主实验差 8.42，一度怀疑采样或权重有问题。
  解决：逐项比对后确认不是 bug，而是参考统计量由不同 detector 生成、输入尺度不同（官方 uint8 0–255，pytorch-fid 归一化到 [−1,1]）、32→299 上采样实现不同三处差异叠加。正式结果只认官方 `fid.py`，并把复核结论写进 `logs/fid_check.md`。
- 问题：仓库脚本在 WSL 里报 `$'\r': command not found`。
  解决：Windows 端 `core.autocrlf=true` 把 `.sh` 检出成 CRLF，加入 `.gitattributes` 统一按 LF 检出并声明二进制文件类型；commit `01459d1`。

## 自评贡献占比

**20%**（全组合计 100%）

签名：__________　　日期：2026-12-21
