# 实验设置与结果梳理（论文 4.1–4.3）

> 负责人：汪汝灵洁（`feat/wang-visual`）
> 来源：ICML 2025《Diffusion Sampling Correction via Approximately 10 Parameters》；
> 本地材料：`01_论文与选题/PAS_论文详解与复现方案.pdf` 第 6–7 页（4.1–4.3 节）。
> 用途：① 核对我们的复现配置是否和原文一致；② 作为报告第 5 节、PPT 第 7–8 页的底稿。

---

## 1. 论文实验设置表（4.1，原文照录）

| 项目 | 内容 | 我们要对上的东西 |
|---|---|---|
| 数据集 / 模型 | CIFAR-10 32×32、FFHQ 64×64、ImageNet 64×64、LSUN Bedroom 256×256、Stable Diffusion v1.4 512 | 只跑 CIFAR-10 32×32；其余不跑，报告里说明 |
| 采样器 Solver | DDIM、DPM-Solver-2、DPM-Solver++、DEIS-tAB3、UniPC、iPNDM；PAS 主要展示 DDIM 与 iPNDM | 主结果 DDIM；扩展 iPNDM（汪汝灵洁）；NFE 曲线（高旻昊） |
| 评价指标 | FID（越低越好）；CIFAR/FFHQ/ImageNet/LSUN 各采样 50k 张，Stable Diffusion 用 MS-COCO 10k 张 | 50k 张 + `stats/cifar10-32x32.npz` |
| 训练配置 | Teacher 用 Heun、100 NFE、5k 条轨迹；L1 损失；lr = 1e-2；tol = 1e-4 | `get_tea_traj.py` 的 `tea_NFE=100`、`tea_seeds=0-4999`、`loss_type=L1`、`learning_rate=0.01`、`first/others_time_tau=1e-4` |
| 时间 schedule | polynomial，p = 7 | `schedule_type="polynomial"`（代码里 p 固定为 7，不去改） |
| 可学参数 | 约 10–12 个坐标（PCA_num ≤ 4 × 少量修正点） | `PCA_num=4` 为主；消融跑 `PCA_num=2` |
| Teacher 轨迹数量 | 500 条已能学到有用坐标，5k 条是成本/效果平衡点 | 我们直接用 5k（`0-4999`），与原文一致 |

**一句话对照**：原文设置 = Heun(100 NFE) 造 5k 条 teacher 轨迹 → 梯度下降学约 12 个 PCA 坐标（L1，lr 1e-2，tol 1e-4，多项式 schedule p=7）→ 用 50k 采样算 FID。我们只把 batch 从 64 降到 16（8GB 显存），其他不动。

---

## 2. CIFAR-10 主结果（4.2，原文表）

| 方法 | NFE=5 | NFE=6 | NFE=8 | NFE=10 |
|---|---|---|---|---|
| DDIM | 49.68 | 35.63 | 22.32 | 15.69 |
| **DDIM + PAS** | **17.13** | **12.11** | **7.07** | **4.37** |
| iPNDM | 16.55 | 9.74 | 5.23 | 3.69 |
| iPNDM + PAS | 13.61 | 7.47 | 3.87 | 2.84 |

要点：

- 主结论盯 **DDIM NFE=10：15.69 → 4.37**（降幅约 72%），也是我们的核心验收指标。
- NFE 越低，PAS 相对收益越大（NFE=5 时 49.68 → 17.13），说明它不是靠加步数换质量。
- iPNDM 底子更好，PAS 仍然能再降（3.69 → 2.84）。

## 3. FFHQ 64×64（4.3，原文表）

| 方法 | NFE=5 | NFE=6 | NFE=8 | NFE=10 |
|---|---|---|---|---|
| DDIM | 43.92 | 35.21 | 24.38 | 18.37 |
| DDIM + PAS | 29.07 | 17.63 | 8.16 | 5.61 |
| iPNDM | 17.26 | 11.31 | 6.82 | 4.95 |
| iPNDM + PAS | 15.89 | 10.29 | 5.85 | 4.28 |

用途：说明 PAS 不是只在 CIFAR-10 上凑出来的，换了数据集/分辨率同样有效（我们不跑，只在报告里引用）。

## 4. 消融结论（4.4，写给报告第 6 节）

| 消融项 | 原文结论 | 对我们实验的指导 |
|---|---|---|
| Adaptive Search | 去掉后 FID 比 DDIM 还差 → “只在曲率大的区间修正”是必要的 | 消融时不要只减参数，要说明去掉的是哪些修正点 |
| Loss 函数 | L1 最好；LPIPS 最差（在干净图像上训练，不适合噪声轨迹） | 不用试 LPIPS，省一轮 |
| 基向量数量 | top-2 就能明显提升；3–4 个略好；4 个足以覆盖轨迹空间 | `PCA_num=2` 与 `4` 做对比（E9/E11） |

---

## 5. 我们这台 4060 的落地配置（Day 1 核对结果）

| 项 | 原文 | 我们（GPU3，汪汝灵洁） | 是否一致 |
|---|---|---|---|
| GPU | A100 | RTX 4060 Laptop 8GB | 否（显存小，只影响速度/batch） |
| batch size | 64 | 16（OOM 再降到 8） | 否（已记录原因） |
| NFE | 5/6/8/10 | 主结果 10，曲线 5/10/20 | 是（10 一致） |
| 采样张数 | 50k | 50k（先 10k 快速检查） | 是 |
| Teacher | Heun 100 NFE / 5k 条 | 同 | 是 |
| 训练配置 | L1 / lr 1e-2 / tol 1e-4 / polynomial p=7 | 同 | 是 |

> 结论：**除 batch 和 GPU 型号，其余超参与原文一致**，因此若 FID 与 4.37 有差距，优先怀疑 checkpoint 版本、FID stats 版本、seed 与采样数，而不是超参。

---

## 6. 待补（Day 2 之后填）

- [ ] 复现出的 DDIM baseline FID（E1）与 PAS FID（E2）
- [ ] 两个数与本表的差值、差异分析 ≥3 条
- [ ] NFE 曲线数据（E3–E6）与 `figures/nfe_fid.png`
