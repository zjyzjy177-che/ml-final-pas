# AGENTS.md — PAS 复现项目（给 AI Agent 的工作说明）

> 本文件是给 Codex / Claude Code / Cursor 等 coding agent 看的项目说明。
> 人也要读一遍；agent 改代码、跑实验、写结果前，先按这里的规则来。

---

## 0. 项目一句话

复现 **ICML 2025 PAS**（Diffusion Sampling Correction via Approximately 10 Parameters）：
在 CIFAR-10 上，DDIM NFE=10 的 FID 从 **15.69** 降到 **4.37**；12 个参数；官方代码：
<https://github.com/onefly123/PAS>。

---

## 1. 开工前先读这 4 个文件

1. `README.md` — 项目总览、文件夹导航、提交清单。
2. `03_代码/README.md` — 环境、run.sh 改法、输出路径。
3. `04_实验与日志/实验结果汇总表.md` — 所有实验的主表（append-only）。
4. `02_报告/报告初稿.md` — 报告结构、每节负责人、占位符。

---

## 2. 仓库结构

```
大作业/
├── AGENTS.md                  ← 本文件
├── README.md
├── 00_作业要求/               ← 老师 PDF（不要上传公开 GitHub）
├── 01_论文与选题/             ← 论文原文/详解/选题表
├── 02_报告/                   ← 报告初稿、格式要求
├── 03_代码/                   ← 代码说明、我们改的脚本
├── 04_实验与日志/             ← 结果主表、复现日志
├── 05_分工与贡献/             ← 分工表、5 份贡献声明
├── 06_PPT与汇报/              ← PPT 大纲、讲稿分工
├── 07_提交包/                 ← 最终 zip 清单
└── 08_过程材料/               ← 7 天计划、会议记录
```

实际跑实验时，官方代码 clone 到 `03_代码/pas-official/`（已在 `.gitignore` 里忽略大文件）。

---

## 3. 环境（WSL2 + conda）

```bash
# Windows 上先确认 WSL2 能看到 GPU
nvidia-smi

git clone https://github.com/onefly123/PAS.git 03_代码/pas-official
cd 03_代码/pas-official
conda env create -f environment.yml
conda activate pas

python -c "import torch; print(torch.__version__, torch.cuda.is_available())"
```

如果 `environment.yml` 失败：

```bash
conda create -n pas python=3.9 -y
conda activate pas
pip install torch torchvision --index-url https://download.pytorch.org/whl/cu121
pip install pytorch-fid scipy numpy tqdm pillow
```

---

## 4. 跑实验

### 4.1 改 `run.sh`（只改这几处）

| 变量 | 值 | 说明 |
|---|---|---|
| `DATASET_list` | `("cifar10")` | 只跑 CIFAR-10 |
| `get_pas_list` | `("no" "yes")` | 先 baseline，再 PAS |
| `NFE_list` | `(10)` | 先主结果；之后 `(5 10 20)` |
| `GPU_INDEX` | `0` | 单卡 |
| CIFAR 的 `BATCH_SIZE` | `16` | 8GB 显存；OOM 改 8 |

### 4.2 跑

```bash
bash run.sh
```

输出：`out/cifar10/<para_name>/`；FID 在日志最后。

### 4.3 先快后慢

1. 先跑 **10k 张**快速检查：能出图、FID 脚本能跑。
2. 再跑 **50k 张**正式结果，写进报告。
3. 不要把 10k 的结果当正式结果写进报告；要标注“快速检查”。

---

## 5. Agent 必须遵守的 10 条规则

1. **不伪造数据。** 每个 FID 必须来自真实日志；日志路径写进结果表。
2. **每次运行都登记。** 在 `04_实验与日志/实验结果汇总表.md` 追加一行；在 `04_实验与日志/附录C_复现日志_模板.md` 追加一行（日期/成员/用时/问题/解决/产出）。
3. **run ID 唯一。** 格式：`<method>-<nfe>-<seed>-<date>`，例如 `pas-nfe10-seed0-1216`。
4. **不覆盖别人的结果。** 结果表 append-only；旧结果保留，失败也记录。
5. **不改核心算法。** 只改 `run.sh` 的配置；如果改了代码，必须在 `03_代码/README.md` 写清楚改了什么、为什么。
6. **不提交大文件。** 不 commit `data/`、`datasets/`、`checkpoints/`、`stats/`、`outputs/`、`*.bin`、`*.npz`、`*.pth`、`*.pt`。
7. **不把老师材料/个人信息传到公开 GitHub。** `00_作业要求/`、论文原文 PDF、含学号的贡献声明，建议只在私有仓库/本地保留。
8. **commit 带姓名和任务。** 例：`feat(you): baseline DDIM NFE=10`。
9. **说“复现成功”前，必须有对比表 + 图 + 差异分析。** 不能只贴一个 FID。
10. **OOM/失败先记录再处理。** 先降 batch、跑 10k；仍失败就写进日志并问组里，不要静默跳过。

---

## 6. 每个人 / 每个分支

| 成员 | 分支 | 任务 | 主要产出 |
|---|---|---|---|
| 张建宇 | `feat/zhang-summary` | 仓库、复现协议、结果汇总、Mac 端小规模独立复核、PPT 制作、报告整合 | `scripts/summarize.py`、`results/summary.csv`、`logs/mac_check.md`、`06_PPT与汇报/PAS_汇报.pptx`、报告 PDF |
| 曲慧怡 | `feat/qu-method` | 方法精读、报告 1–4 节、FID 复核、PCA 消融（GPU4） | `notes/method.md`、报告章节、`logs/fid_check.md`、`results/E9/E10/E11.csv` |
| 游政航 | `feat/you-core` | 环境、baseline、PAS NFE=10、采样图/配置核对 | `results/E1.csv`、`results/E2.csv`、`figures/samples*.png` |
| 高旻昊 | `feat/gao-extension` | NFE 曲线 E3–E6 | `results/E3–E6.csv`、`results/nfe.csv` |
| 汪汝灵洁 | `feat/wang-visual` | GPU3 第二 seed、iPNDM E7/E8、采样图、流程图、日志与 PPT 素材 | `results/E2b.csv`、`E7/E8.csv`、`figures/`、日志汇总 |

> 每个人只在自己的分支上改；合并前先 `git pull main`，冲突找组长。

---

## 7. 结果记录格式

在 `04_实验与日志/实验结果汇总表.md` 追加：

```
| E2 | DDIM + PAS | CIFAR-10 | 10 | 50k | 0 | RTX 4060 8GB | 1h20m | 4.41 | 游政航 | results/raw_logs/E2.log / a1b2c3 | 完成 |
```

在 `04_实验与日志/附录C_复现日志_模板.md` 追加：

```
| 12/16 | 游政航 | 跑 PAS NFE=10 | 3h | 显存 OOM | batch 16→8 | results/E2.csv / a1b2c3 |
```

---

## 8. 完成定义（DoD）

### E1 / E2（核心复现）

- [ ] 50k 采样，FID 写入结果表
- [ ] 原始日志在 `results/raw_logs/`
- [ ] 采样图 8 张（baseline vs PAS）
- [ ] 与原文 15.69 / 4.37 对比，差异分析 ≥3 条
- [ ] commit + 日志

### NFE 曲线

- [ ] NFE=5/10/20 各一组 DDIM vs PAS
- [ ] `figures/nfe_fid.png`
- [ ] 结果表 E3–E6
- [ ] 结论：低 NFE 区间提升最大

### 扩展（二选一）

- [ ] iPNDM+PAS 或 PCA_num=2/4
- [ ] 结果表 E7–E11
- [ ] 一段分析，写进报告第 6 节

### 报告

- [ ] 正文 ≥8 页（Markdown 统计）
- [ ] 图 1 方法流程图、图 2 采样图、图 3 NFE 曲线
- [ ] 表 1 原文 vs 我们、表 2 NFE、表 3 扩展
- [ ] 差异分析、局限性、参考文献
- [ ] 附录 A–D 齐全

---

## 9. GitHub 上传注意事项

- 建议 **private repo**（有课程材料、组员信息）。
- 不要上传：
  - `00_作业要求/`（老师 PDF）
  - `01_论文与选题/PAS_论文原文_arXiv2411.06503.pdf`（版权）
  - `05_分工与贡献/附录B_个人贡献声明_*.md`（含学号；如公开，删掉学号）
  - `stats/`、`checkpoints/`、`data/`、`outputs/`、`*.bin`、`*.npz`、`*.pth`
- `.gitignore` 已写好；上传前 `git status` 检查一遍。
- 如果老师要求公开仓库，先把个人信息和老师材料移到私有目录。

---

## 10. 常用命令

```bash
# 环境
nvidia-smi
conda activate pas
python -c "import torch; print(torch.cuda.is_available())"

# Git
git checkout -b feat/<name>-<task>
git add <files>
git commit -m "feat(<name>): <what>"
git log --oneline -5

# 结果
ls out/cifar10/
tail -n 20 <logfile>
```

---

## 11. 遇到问题找谁

| 问题 | 找 |
|---|---|
| WSL2 / CUDA / 显存 | 游政航、高旻昊、汪汝灵洁 |
| 方法 / 报告 / 差异分析 | 曲慧怡 |
| 结果表 / Git / 打包 | 张建宇 |
| 图 / PPT / 日志 | 汪汝灵洁 |

---

## 12. Agent 不要做的事

- 不要一上来跑 50k；先 10k。
- 不要改 NFE/batch 却不记录。
- 不要手动改旧结果；只追加。
- 不要声称“复现成功”而没有对比表和图。
- 不要隐藏失败/中断的运行。
- 不要把 checkpoint、数据集、老师 PDF 提交到 GitHub。
