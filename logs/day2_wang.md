# Day 2 日志 · 汪汝灵洁

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-17 |
| 成员 | 汪汝灵洁（24281020） |
| 分支 | `feat/wang-visual` |
| 机器 | 荣耀 MagicBook Pro 16，RTX 4060 Laptop 8GB（WSL2 Ubuntu 26.04，Python 3.9.20，torch 2.3.1+cu121） |

## 1. 组长批注的处理

| 批注 | 处理 |
|---|---|
| numpy 2.0.2 与 torch 2.3.1 不兼容，先降级 | 已 `pip install numpy==1.26.4`，`import torch, numpy` → `2.3.1+cu121 1.26.4`，`cuda_available True` |
| 分工描述过期（iPNDM 归汪、NFE 归高） | 已按最新分工执行：我跑 E2b + E7/E8，NFE 曲线不动 |

## 2. 今日完成的实验

### 2.1 环境与资源准备

| 项 | 结果 |
|---|---|
| numpy | 2.0.2 → **1.26.4**；torch 2.3.1+cu121 导入正常 |
| 补充依赖 | `lpips 0.1.4`（`search_by_pca.py` 会 import） |
| checkpoint | `pas-official/src/cifar10/edm-cifar10-32x32-uncond-vp.pkl`，212.8 MB，从 nvlabs CDN 预下载，日志 `Model already exists` |
| FID stats | `pas-official/stats/cifar10-32x32.npz`，32.0 MB，从 `https://nvlabs-fi-cdn.nvidia.com/edm/fid-refs/cifar10-32x32.npz` 下载 |
| 新脚本 | `our_changes/run_cifar10_wang.sh`（`SOLVER/ORDER/SEEDS/OUT_TAG` 可覆盖，失败即 exit 1，自动补 `~/miniconda3/bin` 到 PATH）、`our_changes/day2_wang_queue.sh`（E2b→E7→E8 串行，失败即停）、`our_changes/temp_guard.sh`（温度看门狗） |

### 2.2 10k 快速检查（DDIM baseline，NFE=10，seeds 0-9999）

| 项 | 实测 |
|---|---|
| 起止 | 11:22:43 → 11:42:09（19m26s，含首次下载 Inception 权重约 7 分钟） |
| 采样 | 625 批 × 1.07 s/批 ≈ 11 分钟，10000 张 32×32 PNG |
| **FID** | **17.6124** |
| 与游政航对比 | 他的 `day2_you_10k_baseline.log` 也是 **17.6124**，完全一致 |

结论：我从 nvlabs CDN 下的 `cifar10-32x32.npz` 与他从 Google Drive 下的**统计口径一致**，采样也是确定性的（同 checkpoint 同 seeds 同 batch 逐位相同）。这是后面能和他 15.68 / 4.35 横向比较的前提。

### 2.3 E2b：DDIM + PAS 第二组 50k（seeds 50000–99999）

| 项 | 实测 |
|---|---|
| para_name | `e2b-cifar10-euler-heun-10-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3` |
| 配置 | CIFAR-10、DDIM(`euler`)、`num_steps=11`(NFE=10)、`max_order=3`、`seeds=50000-99999`、batch=16、PCA_num=4、`use_xT=yes`、polynomial ρ=7 |
| teacher | Heun 100 NFE、5000 条（seeds 0-4999），tqdm 313 批 × 7.9 s ≈ 41 分钟，产物 705 MB |
| 坐标 | 需修正的时间点 **4,6,8**（与 E2 一致），search 约 1.5 分钟 |
| 采样 | 3125 批 × 1.1 s ≈ 57 分钟，**50000 张** 32×32 PNG |
| FID | **4.41942**（两位 4.42） |
| 起止 | 11:45:50 → 21:44:28（墙钟含两次系统待机冻结约 8 小时，纯计算 1h42m） |

**与 E2 的对照（本日最有价值的结论）**：

| 实验 | 采样 seeds | FID |
|---|---|---|
| E2（游政航） | 0–49999 | 4.34921 |
| E2b（本机） | 50000–99999 | 4.41942 |
| 差 | 完全不同样本 | **+0.070** |

说明：PAS 的 FID 在换一组 50k 样本后会有约 **0.07** 的波动，这个幅度**大于**我们与原文（4.37）的差（−0.02）。所以“复现 4.35 vs 原文 4.37”这点差异落在采样噪声里，不能解读为方法差异或实现偏差；报告 5.4 的差异分析应该用这条来收敛“复现成功”的结论。

### 2.4 E7：iPNDM baseline 50k（NFE=10，seeds 0-49999）

| 项 | 实测 |
|---|---|
| para_name | `e7-cifar10-ipndm-heun-10-yes-no-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3` |
| 配置 | `SOLVER=ipndm ORDER=3`（iPNDM 用 3 阶历史）、`num_steps=11`、batch=16、`get_pas=no` |
| 采样 | 3125 批，1.03 s/批（比 DDIM 的 1.10 s 略快），53m35s，50000 张 |
| **FID** | **3.69289**（原文 **3.69**，差 −0.003） |
| 起止 | 21:44:28 → 22:38:25，共 54 分钟（baseline 不需要 teacher 轨迹，省 41 分钟） |

这条基本是“零误差复现”：iPNDM 换 solver 后仍与原文小数第二位吻合，说明我们的采样链路（checkpoint + heun/ipndm 系数 + FID stats）没有系统性偏差，也反证 E2 的 −0.02 只是噪声。

### 2.5 E8：iPNDM + PAS 50k（NFE=10，seeds 0-49999）

| 项 | 实测 |
|---|---|
| para_name | `e8-cifar10-ipndm-heun-10-yes-yes-0.0001-0.0001-100-0-4999-4-polynomial-0.01-L1-3` |
| teacher 轨迹 | **复用 E2b 的** `out/traj/cifar10-10-heun-100-0-4999/`（日志 `tea_traj already exists`）：teacher 只由 dataset/NFE/方法/种子决定，与学生 solver 无关，官方代码本来也跳过，省 41 分钟 |
| search | 10 分钟；**只需修正时间点 6、8**（DDIM 要 4、6、8）——iPNDM 有 3 阶历史，早期时间点本身误差就小，PAS 不需要在那里介入 |
| 采样 | 3125 批，1.03 s/批，53m35s，50000 张 |
| **FID** | **2.82699**（原文 2.84，差 −0.013） |
| 起止 | 22:38:25 → 23:45:40，1h07m |

**扩展部分的结论**：iPNDM **3.69 → 2.83（−0.86，相对 −23%）**，而 DDIM 是 15.68 → 4.35（相对 −72%）。PAS 对更强的求解器收益变小，这与“baseline 越接近真实 ODE 解、可纠正的离散化误差越少”的解释一致，可以作为报告第 5 节扩展实验的讨论点。

## 3. 遇到的问题与解决

| 问题 | 现象 | 解决 |
|---|---|---|
| `torchrun: command not found` | 直接用 `bash -lc` 跑脚本，没激活 conda，PATH 里没有 `torchrun` | 脚本开头检测：找不到就自动把 `~/miniconda3/bin` 加进 PATH，仍找不到则报错退出 |
| tee 相对路径写错 | `../results/raw_logs/...` 从 `pas-official/` 看是 `03_代码/results`，目录不存在，`tee` 直接失败 | 改为 `../../results/raw_logs/`（仓库根的 `results/`） |
| `RUN_STAGE=both` 误用 | E2b 首次启动先跑了一遍 50k baseline，白跑约 1 分钟才发现 | kill 队列、删掉误产生的 `out/cifar10/e2b-...-no-...` 目录与日志，改 `RUN_STAGE=pas` 重跑；队列脚本里已注释这个坑 |
| 失败被当成成功 | 上面那次 `torchrun` 不存在时，脚本仍打印 `fid done` | 每个 step 加 `|| { echo FAILED; exit 1; }`，队列脚本用 `PIPESTATUS[0]` 判断并中止后续实验 |
| 笔记本 S0 现代待机冻结进程 | 第一次是 12:20–13:20（我合盖带走，预期内）；第二次是 13:30–20:43，用户没合盖，但 Windows 设了“1 分钟关闭显示”，屏幕一黑就滑进 S0 低电量待机，WSL 进程整体冻结（tqdm 累计时间涨、批次不动） | 关闭显示与睡眠全部设为“从不”（AC+DC），另起常驻 PowerShell 进程每 30 秒调 `SetThreadExecutionState(ES_DISPLAY_REQUIRED\|ES_SYSTEM_REQUIRED)` 硬压住；温度看门狗同步上线 |
| 高温保护 | — | `temp_guard.sh`：GPU ≥88℃ 连续两次读温 → `SIGSTOP` 暂停训练，≤80℃ → `SIGCONT` 续跑，每 5 分钟记心跳，日志 `results/raw_logs/temp_guard_1217.log` |

## 4. 未完成 / 进行中

- 采样图 / 方法流程图：E7/E8 的 50k 图已在 `03_代码/pas-official/out/cifar10/e7-.../`、`e8-.../`，可挑图做“iPNDM baseline vs PAS”对照面板

## 5. 可视化产出（Day2 清单第 4 项）

| 文件 | 内容 | 用途 |
|---|---|---|
| `figures/samples_ipndm_vs_pas.png` | 8 个 seed 的 iPNDM baseline / iPNDM+PAS 同 seed 上下配对，第三行是按各图最大值归一化的修正量 | PPT 第 9 页；报告图 2 |
| `figures/pas_pipeline.png` | 六步流程图（checkpoint → teacher 轨迹 → 误差诊断 → PCA → 坐标搜索 → 采样）+ 右侧实测结果卡 | PPT 第 4 页；报告图 1 |
| `figures/图注.md` | 三张图的正式图注 + 单 seed 逐像素统计表 + 数字与原始日志的对应关系 | 报告/PPT 直接引用 |
| `03_代码/our_changes/make_figs_wang.py` | 生成上面两张图的脚本（纯 Pillow，可复跑） | 复现可视化 |

### 5.1 作图踩的坑

| 问题 | 现象 | 解决 |
|---|---|---|
| 中文标签被裁 | 行标签 30pt 加粗后超出左边距 210px，压在图上 | 左边距改 340px、字号降到 26pt，按最宽标签预留 |
| 文字溢出框 | 流程图描述一行写满，右端被边框切掉 | 写按像素宽度折行的 `wrap()`（用 `textlength` 逐字试），并按折行结果控制行高 |
| 差异行全黑 | 像素差只有 5–11/255，固定 ×4 放大后几乎看不出结构 | 改为按各图自身最大值归一化，并把这组数字写进图注（这也说明改动确实很小） |
| 图注被截断 | 底部说明超出一行 | 图注同样走 `wrap()`，画布高度按行数加 |

### 5.2 绘图时核实出的一个结论

**iPNDM 的 PAS 改动是“低幅度、全图”的**——同 seed 逐像素比对，平均 |Δ|≈1.4/255（seed 0/1/2/100/12345 分别为 1.56 / 1.18 / 1.43 / 1.45 / 1.35），97% 像素都有微小变化，最大差 5–11/255，但没有哪块区域被大改。也就是说 PAS 不是“局部贴补丁”，而是在低噪声段给整条轨迹一个一致的小位移，统计上把分布推向真图（FID 3.69 → 2.83）。这也解释了为什么肉眼几乎看不出差别。

## 6. PPT 草稿（Day2 清单第 4 项后半）

| 页 | 讲者 | 我做的 |
|---|---|---|
| 4 方法总览 | 曲慧怡 | 图换成 `figures/pas_pipeline.png`（原占位 `method.png` 不存在） |
| 8 核心结果 | 游政航 | 填 15.68 / 4.35 与差异 −0.01 / −0.02，讲稿同步改 |
| 9 采样图 | 汪汝灵洁 | 全页重写：主图换成 iPNDM 对照面板，讲稿突出“低幅度全图位移”+ 0.07 噪声论据 |
| 11 扩展实验 | 高旻昊 | 方案 A 填 3.69 / 2.83，补“只修正 6、8”这个解释 |
| 12 差异与局限 | 汪汝灵洁 | 全页重写：四行差异表 + 换 seed 波动 0.07 的关键证据 + 3 条局限（补 FID 方差） |
| 13 结论 | 张建宇 | 复现数字与讲稿填上 |

## 7. 产出 / commit

- 脚本：`03_代码/our_changes/run_cifar10_wang.sh`、`day2_wang_queue.sh`、`temp_guard.sh`
- 原始日志：`results/raw_logs/day2_wang_10k_check.log`、`E2b_wang_pas_50k_seed2.log`、`temp_guard_1217.log`
- 登记：`04_实验与日志/实验结果汇总表.md` E2b 行、`附录C_复现日志_模板.md` 12/17 行
- commit：`a095285`、`4c59426`（E2b）、`3a45a9a`（E7）、`55bb0eb`（E8）
