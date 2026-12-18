# 个人贡献声明

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 组号 | 高旻昊 / 24281004 / 第 6 组 |
| 分工角色 | 扩展实验负责人（NFE 曲线） |

## 我承担的分工任务

- 在 RTX 4060 Laptop 8GB（WSL2）上配置 `pas` 环境（Python 3.9 + torch 2.5.1+cu121），用 `.wslconfig` 限制内存 8GB。
- 写运行脚本 `03_代码/our_changes/run_nfe_gao.sh`，跑 NFE=5/10/20 的 DDIM baseline 与 DDIM+PAS 对比（E3–E6）。
- 先做 10k 快速检查验证流程，再跑 50k 正式结果。
- 整理结果表 E3–E6 与原始日志，提供 NFE–FID 曲线数据，核对图 3 与报告 6.1 节。

## 实际完成工作详述

- 【已完成】WSL2 环境配置：`.wslconfig` 限内存 8GB；在 `pas` 环境补装 `click`/`tqdm`/`requests`/`psutil`；产出 `env/wslconfig_gao.txt`、`logs/day1_gao.md`；commit `71fcc0e`。
- 【已完成】新增 `03_代码/our_changes/run_nfe_gao.sh`（`NFE_SEL=5/20`、`RUN_STAGE=baseline/pas`、`QUICK_10K=1/0`、`BATCH_SIZE` 开关，不改官方 `pas-official` 代码）；commit `ee015ae`。
- 【已完成】10k 快速检查（NFE=5 DDIM baseline，10000 张，batch 16）：FID 51.3601，验证流程跑通（不写入正式结果）。
- 【已完成】E3（NFE=5 DDIM baseline，50k，batch 16）：FID **49.65**（原始 49.6486），41m31s；`results/raw_logs/E3_gao_baseline_50k.log`；commit `ee015ae`。
- 【已完成】E4（NFE=5 DDIM+PAS，50k，batch 16；teacher 45m16s + 采样 40m57s）：FID **17.26**（原始 17.2585），1h33m15s；`results/raw_logs/E4_gao_pas_nfe5_50k.log`；commit `2905e03`。
- 【已完成】E5（NFE=20 DDIM baseline，50k，batch 32）：FID **6.06**（原始 6.06416），16m00s；`results/raw_logs/E5_gao_baseline_nfe20_50k.log`；commit `6c39654`。
- 【已完成】E6（NFE=20 DDIM+PAS，50k，batch 32；teacher 8m54s + 采样 16m08s）：FID **2.64**（原始 2.6393），29m30s；`results/raw_logs/E6_gao_pas_nfe20_50k.log`；commit `2cfb566`。
- 【已完成】登记 `results/nfe.csv`（NFE=5/10/20：49.65/17.26、15.68/4.35、6.06/2.64）、`04_实验与日志/实验结果汇总表.md` E3–E6、`04_实验与日志/附录C_复现日志_模板.md`，完整过程写入 `logs/day2_gao.md`；commit `2905e03`、`2cfb566`、`6c39654`、`2bb9d44`。
- 【已完成】核对图 3 `figures/nfe_fid.png`（由 `scripts/plot_nfe.py` 读取 `results/nfe.csv` 生成）、报告 6.1 节表 2、PPT 第 10 页三处 NFE/FID 数字一致。

## 遇到的问题与解决过程

- 问题：首次启动采样即报 `ModuleNotFoundError: No module named 'click'`（官方 `environment.yml` 列了但环境漏装，`sample_by_pca.py` 与 `fid.py` 均在 `import click` 处失败，未生成图片）。
  解决：在 `pas` 环境执行 `pip install click tqdm requests psutil -i https://pypi.tuna.tsinghua.edu.cn/simple` 后重跑通过（`logs/day2_gao.md` 第 3 节）。
- 问题：FID 首次运行需自动下载 Inception-v3 权重（约 95 MB），耗时较长。
  解决：等待下载完成并缓存到 `~/.cache/dnnlib`，后续直接复用 `stats/cifar10-32x32.npz` 与缓存权重，不再重复下载。
- 问题：8GB 显存 / 16GB 内存机器上 50k 采样慢，E4 仅 teacher 轨迹就耗时 45m16s。
  解决：脚本加 `BATCH_SIZE` 开关（8GB 用 16，RTX 4090 24GB 用 32）以及 `NFE_SEL`/`RUN_STAGE` 开关；因每个 seed 用独立 `StackedRandomGenerator`，batch 32 与 16 结果等价，E5/E6 分别降到 16m00s、29m30s。
- 问题：长任务前台运行怕终端中断，且 `\r` 覆盖进度条不易查看当前进度。
  解决：用 `nohup ... > 日志 2>&1 &` 后台运行并把原始日志落到 `results/raw_logs/`；查看进度时把 `\r` 转成换行取最后几行；结束后用 `png count: 50000`、FID 值与 `start/end` 时间核对完整性。

## 自评贡献占比

**20%**（全组合计 100%）

签名：__________　　日期：2026-12-__
