# Mac 端 E12 复核记录（张建宇）

| 项目 | 内容 |
|---|---|
| 日期 | 2026-12-17 |
| 机器 | MacBook Air M4，24GB，macOS，torch 2.13.0，MPS=True |
| 目标 | E12：CIFAR-10，**DDIM baseline**，NFE=10，1k 张（seeds 0–999），跨硬件小规模复核 |
| 状态 | **已完成（采样 + FID）** |

## 1. 环境与代码准备

- clone 官方 `onefly123/PAS` 到 `03_代码/pas-official/`（本地，`.gitignore` 忽略）。
- 生成 Mac 副本 `03_代码/mac_check/sample_by_pca_mac.py`：把 `device=torch.device('cuda')` 改为 `mps if available else cpu`（不改官方原文件）。
- 本地 clone 的 `torch_utils/distributed.py` 改为 `backend='gloo'`，并 guard `torch.cuda.set_device`（不改仓库）。
- `solvers.py` stub 走 `PYTHONPATH=03_代码/our_changes`。
- CIFAR-10 checkpoint：`edm-cifar10-32x32-uncond-vp.pkl`（223,173,327 B，`pickle` 校验通过，`keys: ema/loss_fn/augment_pipe/dataset_kwargs`）。
- FID stats：`stats/cifar10-32x32.npz`（33,571,316 B，`mu (2048,)`、`sigma (2048,2048)`）。

## 2. E12 采样结果

| 项目 | 结果 |
|---|---|
| 命令 | `bash scripts/mac_check.sh`（实际跑 `sample_by_pca_mac.py`，`--get_pas=no`） |
| 设备 | Apple M4，MPS（`torch 2.13.0`） |
| 采样数 / seeds | 1000 张，seeds 0–999 |
| Batch | 8（125 个 batch） |
| NFE | 10（`num_steps=11`，Euler） |
| 耗时 | **3 分 17 秒**（125/125，约 1.58 s/batch） |
| 输出 | `03_代码/pas-official/out/cifar10/mac-1k-nfe10/000000/`，1000 个 PNG，32×32 RGB |

> 说明：这是 **DDIM baseline（`get_pas=no`）**，不是 PAS；先验证 Mac 上官方 checkpoint 能加载、MPS 能采样。

## 3. FID（1k 张，pytorch-fid，CPU）

- 使用 `pytorch-fid`（`--device cpu --batch-size 8 --num-workers 0`）对比 `stats/cifar10-32x32.npz`。
- 过程中遇到 `scipy 1.18` 的 `linalg.sqrtm` API 变化（旧接口 `disp` 参数、返回二元组）；用临时 monkeypatch 适配，未改结果算法。
- **FID = 44.906383（约 44.91）**。

### 怎么解读 44.91

- 这是 **1k 张** 的 FID，有限样本偏差很大；**不能直接和 50k 的 15.69/15.68 比**。
- 同一台 4060 上 10k 快速检查是 17.61，说明采样数对 FID 影响非常明显。
- E12 的结论只写“Mac 能跑通、采样正常、FID 在同一有限样本口径下可用”，**不声称复现了 15.69**。

## 3.5 E13 CPU FID 复核（2026-12-18，已完成）

用曲慧怡导出的两份官方 detector 统计量（E9 = PCA_num=2，E11 = PCA_num=4；各 50k 样本），在 Mac 上只用 numpy/scipy 重算 Frechet 距离：

```bash
python3 03_代码/our_changes/fid_from_stats.py \
  --stats 04_实验与日志/E13_stats/E9_PCA2_official_inception_stats.npz \
  --ref 03_代码/pas-official/stats/cifar10-32x32.npz
python3 03_代码/our_changes/fid_from_stats.py \
  --stats 04_实验与日志/E13_stats/E11_PCA4_official_inception_stats.npz \
  --ref 03_代码/pas-official/stats/cifar10-32x32.npz
```

| 统计量 | 复算 FID | 官方 `fid.py` | 差异 |
|---|---|---|---|
| E9（PCA_num=2） | **5.42420** | 5.42531 | 0.0011 |
| E11（PCA_num=4） | **4.35079** | 4.3516 | 0.0008 |

- 日志：`results/raw_logs/E13_zhang_cpu_fid.log`
- 说明：scipy 1.18 移除了 `sqrtm(..., disp=False)` 旧接口，已在 `fid_from_stats.py` 做 try/except 兼容（旧/新 scipy 都能跑）。
- 结论：FID 公式与统计量链路正常，E9/E11 与官方差 ≤0.0011。

## 4. 结论

- Mac M4 上可以加载官方 CIFAR-10 checkpoint 并用 MPS 采样；1k 张 3 分 17 秒。
- 官方代码在 Mac 上需要两处本地适配：`sample_by_pca.py` 的 device、`torch_utils/distributed.py` 的 gloo。
- E12 只做了 DDIM baseline；PAS 的 12 参数在 Mac 上要另跑 teacher trajectory + 坐标搜索，暂未做。

## 5. 备注

- `scripts/mac_check.sh` 已包含：MPS/CPU patch、gloo patch、checkpoint 大小检查（<200MB 直接提示退出）。
- checkpoint 和 stats 未提交进仓库；`03_代码/pas-official/` 在 `.gitignore` 里。
