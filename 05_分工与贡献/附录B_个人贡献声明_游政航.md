# 个人贡献声明

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 组号 | 游政航 / 24281210 / 第 __ 组 |
| 分工角色 | 核心复现负责人 |

## 我承担的分工任务

- 在 RTX 4060 8GB 上装 WSL2 + CUDA + conda 环境，跑通官方 PAS 代码。
- 复现 DDIM baseline（NFE=10），得到 baseline FID。
- 复现 PAS（NFE=10），得到核心 FID（目标接近 4.37）。
- 记录环境、checkpoint、FID stats、batch、seed、训练/采样时间。
- 维护 `03_代码/README.md` 的运行说明。

## 实际完成工作详述

> 实验完成后，把每条改成“我做了什么 + 产出文件/commit”。

- 在 RTX 4060 8GB 上配置 WSL2（Ubuntu 22.04）+ CUDA + conda 环境，自写 `03_代码/our_changes/run_cifar10.sh`、补 `solvers.py` 占位并跑通冒烟；环境与冒烟记录在 `logs/day1_you.md`；commit：`692a0d0`、`4964382`。
- 完成 DDIM baseline（NFE=10，50k，seed 0），FID = **15.6841**（记 15.68）；日志 `results/raw_logs/E1_you_baseline_50k.log`；commit：`068f76a`。
- 完成 PAS（NFE=10，50k，seed 0），FID = **4.34921**（记 4.35）；日志 `results/raw_logs/E2_you_pas_50k.log`；commit：`c205905`。
- 先跑 10k 快速检查（DDIM，FID 17.61，只作流程验证）再跑 50k 正式结果；环境、超参、batch=16、seeds 0-49999 与耗时（baseline 采样 57m38s；PAS teacher 38m24s + 采样 59m37s）记录在 `logs/day1_you.md`、`logs/day2_you.md` 与附录 C；commit：`7866c0d`、`e8093dc`。
- 在 `03_代码/README.md` 补 `QUICK_10K`、`RUN_STAGE` 开关与复现步骤；commit：`7866c0d`、`20b135b`、`6e3d115`。

## 遇到的问题与解决过程

- 问题：WSL2 虚拟化未启用，且本机没有管理员权限。
  解决：`wsl --install --no-distribution` 返回成功，重启后继续建 Ubuntu 22.04 环境。
- 问题：官方仓库缺 `solvers.py`（5 个入口脚本都 `import solvers`），直接运行报 `ModuleNotFoundError: No module named 'solvers'`。
  解决：在 `03_代码/our_changes/` 补最小占位，`run_cifar10.sh` 开头用 `PYTHONPATH` 注入，官方代码不改。
- 问题：官方 `environment.yml` 的 defaults 频道被 ToS 阻断、本机无 nvcc（flash-attn 需编译），WSL 内下载慢且访问不到 Windows 代理。
  解决：按 AGENTS.md 的 fallback 建 Python 3.9 环境，用 cu121 版 PyTorch；Linux wheel 先在 Windows 预下载再在 WSL 离线安装。
- 问题：首次下载 checkpoint 后 `model_path=None`，报 `TypeError: expected string or bytes-like object, got 'NoneType'`；跑 PAS 时缺 `lpips` 模块。
  解决：重跑一次用已下载的 checkpoint；`pip install lpips==0.1.4` 后 E2 导入通过。
- 问题：全局 git 配的 127.0.0.1:7890 代理关闭时 push 失败。
  解决：用 `git -c http.proxy= -c https.proxy=` 直连 push，不改全局配置。

## 自评贡献占比

**20%**（全组合计 100%）

签名：__________　　日期：2026-12-__
