# 个人贡献声明

| 项目 | 内容 |
|---|---|
| 姓名 / 学号 / 组号 | 汪汝灵洁 / 24281020 / 第 __ 组 |
| 分工角色 | GPU3 扩展实验（第二 seed / iPNDM）+ 可视化 + 讲稿素材与日志 |

## 我承担的分工任务

- 在 RTX 4060 8GB 上配置 WSL2 + CUDA + PAS 环境（GPU3），并预置 checkpoint 与 FID 统计文件。
- 跑 PAS NFE=10 第二组 50k（E2b），量化 FID 的采样方差。
- 跑 iPNDM / iPNDM+PAS（E7/E8），验证 PAS 可套到另一个 solver。
- 做采样图对照面板、方法流程图、图注与 NFE–FID 曲线排版素材。
- 提供 PPT 图/图注/讲稿素材，负责第 9、12 页逐页内容与讲稿；最终 PPT 由张建宇制作。
- 汇总复现日志（附录 C）并维护个人部分。

## 实际完成工作详述

- 【已完成】配置 GPU3 的 WSL2（Ubuntu 26.04）+ CUDA 12.4 + PyTorch 2.3.1+cu121，`torch.cuda.is_available()=True`；预置官方 checkpoint（212.8 MB）与 `cifar10-32x32.npz`（32 MB），绕开首次自动下载后 `check_file_by_key` 返回 `None` 的报错；`logs/day1_wang.md`、`logs/day2_wang.md`；commit `9fbcfec`、`edeac3c`。
- 【已完成】E2b 第二组 50k（seeds 50000–99999），FID **4.42**（原始 4.41942）；与 E2（4.34921）差 **0.070**，用于说明“与原文差 0.02 属采样噪声”；`results/raw_logs/E2b_wang_pas_50k_seed2.log`；commit `a095285`。
- 【已完成】E7 iPNDM **3.69**（原始 3.69289，原文 3.69）、E8 iPNDM+PAS **2.83**（原始 2.82699，原文 2.84）；E8 只需修正时间点 6、8（DDIM 为 4、6、8），并复用 Heun-100 teacher 轨迹省 41 分钟；commit `3a45a9a`、`55bb0eb`。
- 【已完成】`figures/samples_ipndm_vs_pas.png`（同 seed 上下配对 + 归一化修正量行）、`figures/pas_pipeline.png`（六步流程图）、`figures/图注.md`（三张图正式图注 + 逐像素统计 + 数字与日志对照）、生成脚本 `03_代码/our_changes/make_figs_wang.py`；commit `69f4682`、`c57e200`。
- 【已完成】提供 PPT 第 4/8/9/11/12/13 页图/数字/讲稿素材；第 9、12 页讲稿按 4 字/秒掐表压缩（105 字 / 132 字），另出答辩卡 `06_PPT与汇报/汪汝灵洁_第9-12页_答辩卡.md`；commit `c57e200`、`406e75c`、`12466eb`。
- 【已完成】汇总复现日志：附录 C 中 12/16 一行、12/17 五行、12/18 一行，均含日期、用时、问题与解决。

## 遇到的问题与解决过程

- 问题：环境里是 NumPy 2.0.2，PyTorch 2.3.1 与 NumPy 2.x 不兼容，官方代码 import 就报错。
  解决：先降级到 `numpy==1.26.4` 再跑；之后所有实验都在这套版本上完成（附录 C 已记录）。

- 问题：WSL 内访问不到 Windows 上的 Clash 代理（NAT 模式不支持 localhost 代理），官方 `environment.yml` 的 defaults 频道也被 ToS 阻断，镜像速度差异极大（清华 35–340 KB/s、华为云 anaconda 6 KB/s、南大 1–4.5 MB/s）。
  解决：放弃代理，改用南大（conda）+ 华为云（PyPI）镜像；`curl -C -` 断点续传把安装包下坏过一次，删掉半成品重下。

- 问题：`torchrun: command not found`，脚本里 tee 的相对路径也写错，失败还打印“fid done”。
  解决：脚本开头自动补 `~/miniconda3/bin` 到 PATH，每个训练步骤加 `|| { echo FAILED; exit 1; }` 并用 `PIPESTATUS[0]` 判断，失败即停，避免把失败记成完成。

- 问题：E2b 第一次启动误用 `RUN_STAGE=both`，先白跑了一遍 50k baseline。
  解决：立即 kill 队列、删掉误产生的输出目录与日志，改 `RUN_STAGE=pas` 重跑，并在队列脚本里注释这个坑。

- 问题：笔记本是 S0 现代待机，屏幕一黑就整机滑入低电量待机，WSL 进程被冻结——一次合盖、一次“关闭显示 1 分钟”，累计约 8 小时空转（tqdm 累计时间在涨、批次数不动）。
  解决：关闭显示与睡眠全设“从不”（AC+DC），另起常驻进程每 30 秒调 `SetThreadExecutionState` 压住待机；同时上温度看门狗（≥88℃ 暂停、≤80℃ 恢复），全程实测 59–63℃，未触发暂停。

- 问题：作图时中文标签被裁、描述文字溢出边框、差异行固定放大后全黑。
  解决：按像素宽度写自动折行函数；差异行改为按各图自身最大值归一化，并回头核实真实差异量（平均 |Δ|≈1.4/255、97% 像素有微小变化、最大 ≤11/255），确认是结果本身改动小，而不是作图错误。

## 自评贡献占比

**20%**（全组合计 100%）

签名：__________　　日期：2026-12-__