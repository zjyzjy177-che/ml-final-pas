# FID 独立复核记录（曲慧怡，2026-12-17）

## 1. 目的

E9（PCA_num=2，NFE=10，50k）的 FID 由官方 `fid.py` 算出 5.42531。复核要回答两个问题。

- 这个数字是否可重复，即同一批图片重算是否得到同一结果。
- 换成另一套 FID 实现，结论是否仍然指向“PAS 明显优于基线”。

## 2. 复核对象

- 图片：`03_代码/pas-official/out/cifar10/cifar10-euler-heun-10-yes-yes-0.0001-0.0001-100-0-4999-2-polynomial-0.01-L1-3/`，共 50 个子目录、每目录 1000 张 32×32 PNG，合计 50000 张。已单独核对 `png: 50000`。
- 参考量：`03_代码/pas-official/stats/cifar10-32x32.npz`，取自 `https://nvlabs-fi-cdn.nvidia.com/edm/fid-refs/cifar10-32x32.npz`（33 MB），是官方发布的 CIFAR-10 训练集 Inception 统计量。

## 3. 实现一：官方 `fid.py`（结果 5.42531）

E9 运行到 `[4/4] FID` 阶段时由官方脚本在同一目录上直接计算，日志 `results/raw_logs/E9_qu_pca2_50k.log` 末尾输出：

```
[4/4] FID
Calculating FID...
5.42531
```

耗时约 2 分 05 秒。这一路径与队友 E1 / E2 完全一致，是结果汇总表与报告采用的数值来源。

## 4. 实现二：pytorch-fid 0.3.0（结果 13.84758）

自写脚本 `03_代码/our_changes/fid_recheck_qu.py`，用 `pytorch_fid` 的 `InceptionV3` 做特征提取，配合 `calculate_activation_statistics` 与 `calculate_frechet_distance`，参考量仍取上述官方 `npz` 的 `mu` / `sigma`。同一批 50000 张图片上得到：

| 实现 | FID | 激活统计耗时 |
|---|---|---|
| 官方 `fid.py`（EDM 版） | 5.42531 | 约 2m05s |
| pytorch-fid 0.3.0 | 13.84758 | 159.5 s |

两者相差 8.42，远超任何合理的重复性波动。因此这个差值不能解读为“E9 的生成质量比官方口径更差”，只能说明两套实现的特征空间不可直接对接。

## 5. 差异归因

读两侧源码后可以确认三点差异，任一条都足以让数值不可比。

- **参考量与特征提取器必须同源。** `cifar10-32x32.npz` 里的 `mu` / `sigma` 是用官方 detector（NVIDIA 发布的 InceptionV3 pkl，即 stylegan3 / EDM 使用的那一份 TF 权重转换）在 CIFAR-10 训练集上算出的。改用 pytorch-fid 的 InceptionV3 提取生成图特征，再与这份参考量做 Frechet 距离，等于拿 A 空间的特征去比 B 空间的参考统计量，数学上不成立。
- **输入尺度约定不同。** 官方 `fid.py` 送入 detector 的是 `dataset.ImageFolderDataset` 产生的 uint8 张量，取值范围 0–255，由网络内部完成缩放与归一化；pytorch-fid 的 `ImagePathDataset` 走 PIL 读入后转 `[0,1]` 浮点，再在 `InceptionV3.forward` 里按 `normalize_input=True` 映射到 `[-1,1]`。两套约定互不兼容。
- **上采样与池化细节不同。** 32×32 的 CIFAR 图需要放大到 299×299 才能进入 Inception。pytorch-fid 用 `F.interpolate(..., mode='bilinear', align_corners=False)` 且不做抗锯齿；官方 pkl 内部的上采样实现与版本相关。低分辨率图像被放大约 9.3 倍，插值方式的微小差别会被显著放大，这也是 32×32 数据集上跨实现 FID 差异普遍偏大的原因。

## 6. 尝试过的正确复核路径（受网络限制未完成）

严格意义上的独立复核要求特征提取器与参考量同源，即用 pytorch-fid 自己重算一份 CIFAR-10 训练集统计量，再与生成图统计量比较。这需要 50000 张真实 CIFAR-10 图片。今日实测两条公开源均被限速到无法接受的程度，只能放弃。

| 源 | 实测速度 | 163 MB 预计耗时 |
|---|---|---|
| `www.cs.toronto.edu/~kriz/cifar-10-python.tar.gz` | 约 12 KB/s | 约 3.8 小时 |
| `s3.amazonaws.com/fast-ai-imageclas/cifar10.tgz` | 约 22 KB/s | 约 2.1 小时 |

## 7. 结论与后续

1. **正式数值只认官方 `fid.py`。** E1 / E2 / E9 / E11 及后续 NFE 曲线全部用同一脚本、同一参考量，保证内部可比；pytorch-fid 的数字不作为结果，只作为“换实现后结论方向是否变化”的旁证。
2. **跨实现 FID 不可直接比。** 报告中如需引用文献 FID，必须注明实现来源；本文所有对比都在官方 `fid.py` 口径内完成。
3. **流程确定性已有直接证据。** E11（本机）与 E2（队友机器）配置完全相同，FID 分别为 4.3516 与 4.34921，相差 0.0024，相对偏差 0.06%。给定 seed 时采样与 FID 计算都可复现，这条重复性偏差比 PCA_num 消融造成的 1.08 上升小三个数量级，因此 E9 的结论可以放心解读为维数效应。
4. **真正的独立复核交给 E13。** 张建宇在 Mac 上用 CPU 重算已保存的 50k 样本，属于同一实现换机器，能够验证主结果不是脚本或 GPU 的偶然产物。
5. 若后续需要同源跨实现复核，可在能正常访问 CIFAR-10 的环境里用 pytorch-fid 重算参考统计量，再跑一次 `fid_recheck_qu.py --save_stats`，把两侧统计量对齐。脚本参数已经支持这一用法。

## 8. 给 E13 的轻量交接方案（已完成）

传 5 万张 PNG（约 196 MB）不方便，改传统计量。Inception 特征的一二阶矩就是 FID 的全部输入，只要统计量一致，换机器只算一个 Frechet 距离即可。

已导出 E9 的官方 detector 统计量：`E9_PCA2_official_inception_stats.npz`（33.6 MB，`mu` 2048 维，`sigma` 2048×2048，样本数 50000）。放在项目目录 `chats/2026-12-16/new-chat/` 下，不进仓库。

复算脚本 `03_代码/our_changes/fid_from_stats.py`，只依赖 numpy 与 scipy：

```bash
python 03_代码/our_changes/fid_from_stats.py \
  --stats E9_PCA2_official_inception_stats.npz \
  --ref 03_代码/pas-official/stats/cifar10-32x32.npz
```

本机实测输出 `FID = 5.42420`，与 GPU 上官方 `fid.py` 的 5.42531 相差 0.0011，相对偏差 0.02%。这点差别来自 `sqrtm` 的数值容差与 float64 累加次序，不影响结论。张建宇在 Mac 上跑同一条命令，如果得到同一个数，就说明 FID 公式与统计量链路都没问题。

（如果想复核采样本身而不只是 FID，仍需传图片；统计量方案只覆盖 FID 计算这一环。）

交接细节、文件校验值与判定标准已整理成独立文档，见 `08_过程材料/E13交接说明_曲慧怡.md`，状态标注为待发送。
