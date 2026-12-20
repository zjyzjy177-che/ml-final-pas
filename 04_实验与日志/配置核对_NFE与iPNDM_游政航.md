# Day 2 配置核对：NFE 曲线（高旻昊）与 iPNDM / 第二组 seed（汪汝灵洁）

> 核对人：游政航（Coder 协助）；核对日期：2026-12-17。
> 依据：`main@54d810f` 的 `08_过程材料/Day2任务清单.md`、`AGENTS.md`、`03_代码/our_changes/run_cifar10.sh`、官方 `03_代码/pas-official/run.sh` 与入口脚本（HEAD `ea6951b`）、`results/nfe.csv`、`logs/day1_gao.md`、`logs/day1_wang.md`、`logs/day2_wang.md`、`env/requirements-pas-py39-cu121.txt`。
>
> **现状说明（12/17）**：fetch 后 `origin/feat/gao-extension`、`origin/feat/wang-visual` 相对 main 没有新的 E3–E8 配置提交（仍只有 Day1 的环境/日志提交），所以无法逐行核对他们的脚本；下面是按任务清单与官方代码做的逐项检查、结论和可直接使用的命令/补丁。没有改任何人的分支。
>
> **核对结论（12/20，`origin/main@b8d4369`）**：两人的脚本与原始日志均已并入 main，已逐行复核并与实测日志对照，与本文档口径一致，无需要改脚本的出入。要点：高旻昊 `run_nfe_gao.sh` 的 NFE=5/20 由 `NFE_SEL` 选择、正式 seeds=0-49999（`RUN_STAGE=baseline|pas|both`，日志确认 E3/E4 NFE=5、E5/E6 NFE=20，E4/E6 的 `tea_seeds=0-4999`）；汪汝灵洁 `run_cifar10_wang.sh` 的 E7/E8 为 `SOLVER=ipndm ORDER=3`（`--max_order=3` 传给 `search_by_pca.py` 和 `sample_by_pca.py`），**E2b 用 seeds 50000-99999，E7/E8 用 seeds 0-49999**（与 E1/E2 同区间），E8 复用 `out/traj/cifar10-10-heun-100-0-4999/`（日志 `tea_traj already exists`，与 E2/E2b 同一 teacher）。逐项对照见文末第五节。以下一至四节保留为当时的核对记录。
>
> **12/18 复核记录**：两人脚本已并入 `origin/main`（`205a972`）时写过一版逐行复核，12/20 在 `b8d4369` 上复核结论不变，并补入原始日志的证据。

## 一、两人共同要做的 4 件事

1. **先同步 main**：`git -c http.proxy=http://127.0.0.1:7890 -c https.proxy=http://127.0.0.1:7890 pull origin main`（本机直连不通时走 7890；代理关闭时可试 `-c http.proxy= -c https.proxy=`）。main 已包含我们修的 `03_代码/our_changes/solvers.py`、`run_cifar10.sh`、`env/requirements-pas-py39-cu121.txt`。
2. **环境核对**（`env/requirements-pas-py39-cu121.txt` 已列）：`torch==2.3.1+cu121`、`torchvision==0.18.1+cu121`、`numpy==1.26.4`、`lpips==0.1.4`、`pytorch-fid==0.3.0`、`scipy==1.13.1`。
   - 汪汝灵洁：Day 1 记录 numpy 2.0.2 → **必须先** `pip install numpy==1.26.4`；另 `search_by_pca.py` 第 23 行无条件 `import lpips`，**要装 `lpips==0.1.4`**（缺它会在 E8 的 search 阶段报 `ModuleNotFoundError: No module named 'lpips'`，我们实测踩过）。验证：`python -c "import torch, numpy, lpips; print(torch.__version__, numpy.__version__, lpips.__version__)"` 期望 `2.3.1+cu121 1.26.4 0.1.4`。
   - 高旻昊：Day 1 记录 `torch 2.5.1+cu121`、numpy 未钉版；建议至少 `pip install numpy==1.26.4 lpips==0.1.4`，并尽量统一为 requirements 里的 `torch 2.3.1+cu121`（我们实测通过的组合；若坚持 2.5.1 需先做 10k 快速检查确认能跑通）。
3. **不要直接 `bash run.sh`**：官方 `ea6951b` 缺 `solvers.py` 但 5 个入口脚本 `import solvers`，直接跑报 `ModuleNotFoundError: No module named 'solvers'`。用 `03_代码/our_changes/run_cifar10.sh`（开头自动 `PYTHONPATH=03_代码/our_changes`），或在官方目录里先 `export PYTHONPATH=$PWD/03_代码/our_changes`。
4. **资产与默认配置**：各自本地准备 `pas-official/stats/cifar10-32x32.npz`（Google Drive 文件 ID `1bJQ12Bv0CDr8Alu5Y65Wyolksx6BcKv7`，33,571,316 B）与 checkpoint（首次自动下载 213 MB；上游首次下载后 `check_file_by_key` 返回 None 报 `TypeError: expected string or bytes-like object, got 'NoneType'`，**直接重跑一次**即可）。`batch=16`（8GB 显存，OOM 改 8 并记录）、`GPU_INDEX=0`、`seeds=0-49999`、`NFE_list` 用目标值、`NFE` 对应 `steps=$((NFE+1))` **不要手动改 steps**。

## 二、高旻昊：E3–E6（DDIM vs PAS，NFE=5/20）

### 对 / 不对

- **对**：任务清单写“NFE=5/10/20 的 DDIM vs PAS（E3–E6）”，而 `04_实验与日志/实验结果汇总表.md` 的 E3–E6 实际是 **NFE=5 与 NFE=20** 的 DDIM/PAS；**NFE=10 已由 E1（15.68）/E2（4.35）50k 完成**。不要再把 NFE=10 重跑并记成 E3–E6，也不要把 E1/E2 行改成别的数。
- **不对（常见错法）**：`NFE_list=(5 10 20)` + `get_pas_list=("no" "yes")` 直接一口气跑，会把 NFE=10 的 E1/E2 也重跑一遍（多 ~3 小时），而且循环是先 no 跑完 5/10/20 再 yes 跑 5/10/20，日志容易混。按下面拆开跑。

### 可执行步骤（高旻昊）

在 `03_代码/pas-official/` 下（该目录被 gitignore，放临时脚本不会提交）：

```bash
# 1) 复制一份自己的脚本（不要改共享的 ../our_changes/run_cifar10.sh）
cp ../our_changes/run_cifar10.sh ./run_cifar10_gao.sh
# 2) 用编辑器把 NFE_list=(10) 改成 NFE_list=(5)，保存；先做 10k baseline 快速检查
source ~/miniconda3/etc/profile.d/conda.sh && conda activate pas
QUICK_10K=1 bash ./run_cifar10_gao.sh 2>&1 | tee ../results/raw_logs/quick10k_gao_nfe5.log
# 3) 50k 正式 baseline（E3）与 PAS（E4）
RUN_STAGE=baseline bash ./run_cifar10_gao.sh 2>&1 | tee ../results/raw_logs/E3_gao_ddim_nfe5_50k.log
RUN_STAGE=pas      bash ./run_cifar10_gao.sh 2>&1 | tee ../results/raw_logs/E4_gao_pas_nfe5_50k.log
# 4) 把 NFE_list 改成 (20)，重复快速检查 + 正式 E5/E6
QUICK_10K=1 bash ./run_cifar10_gao.sh 2>&1 | tee ../results/raw_logs/quick10k_gao_nfe20.log
RUN_STAGE=baseline bash ./run_cifar10_gao.sh 2>&1 | tee ../results/raw_logs/E5_gao_ddim_nfe20_50k.log
RUN_STAGE=pas      bash ./run_cifar10_gao.sh 2>&1 | tee ../results/raw_logs/E6_gao_pas_nfe20_50k.log
```

- `QUICK_10K=1` 会只跑 baseline、`seeds=0-9999`、输出到 `out/cifar10/quick10k-...`（不混入 50k 正式目录）；`RUN_STAGE=baseline|pas` 分别只跑 `get_pas=no|yes`；其余默认保持 `cifar10 / NFE 单值 / GPU_INDEX=0 / BATCH_SIZE=16 / get_pas ("no" "yes")`。
- 10k 检查只验流程，不写正式结果；若想 10k 也检查 PAS，把副本里的 `get_pas_list` 临时改成 `("yes")` 并保留 `QUICK_10K=1`（输出仍是 `quick10k-` 前缀），检查完改回。
- 跑之前先确认官方目录有 `stats/cifar10-32x32.npz`，并先做一次 `python -c "import torch; print(torch.__version__, torch.cuda.is_available())"` 为 True。
- 输出目录：`out/cifar10/cifar10-euler-heun-<NFE>-yes-no-...`（baseline）、`...-yes-yes-...`（PAS）；NFE 不同目录不同，互不覆盖；teacher traj 目录 `out/traj/cifar10-<NFE>-heun-100-0-4999/` 也按 NFE 分开；重复跑时 `get_tea_traj` 检测到目录存在会直接退出复用（不会重算 38 分钟）。
- 耗时量级参考（RTX 4060 8GB，WSL2，batch 16）：NFE=10 baseline 50k 采样 57m38s、PAS teacher 38m24s + 采样 59m37s；NFE=5 采样约一半、NFE=20 约两倍，总耗时较长，建议后台任务跑、先 10k。
- 登记：E3/E5 是 baseline（`get_pas=no`）、E4/E6 是 PAS（`get_pas=yes`）；填结果表 E3–E6 行 + 附录 C + `logs/day2_gao.md`；`results/nfe.csv` 已预留行：
  - `5,,` → 填 `5,<E3 两位小数>,<E4 两位小数>`
  - `20,,` → 填 `20,<E5 两位小数>,<E6 两位小数>`
  - `10,15.68,4.35` 不要动，之后由张建宇重画 `figures/nfe_fid.png`。
- 提醒：`results/summary.csv` 由 `scripts/summarize.py` 生成的样子，不要手工乱改；具体是否由张建宇统一重算，跟张建宇确认。

## 三、汪汝灵洁：E2b 第二组 50k 与 E7/E8（iPNDM）

### 3.1 先修环境（必须）

```bash
source ~/miniconda3/etc/profile.d/conda.sh && conda activate pas
python -m pip install numpy==1.26.4 lpips==0.1.4
python -c "import torch, numpy, lpips; print(torch.__version__, numpy.__version__, lpips.__version__)"
# 期望：2.3.1+cu121 1.26.4 0.1.4
```

### 3.2 E2b 第二组 50k（换一组 seeds）

**关键坑**：`run.sh` 里 `para_name` 不含采样 seeds；如果只改 `seeds` 不改 `para_name`，E2b 会写入 E2 的同一个 `out/cifar10/cifar10-euler-heun-10-yes-yes-...` 目录，和已有 50000 张混在一起；`fid.py` 的 `assert len(dataset_obj) in [10000, 30000, 50000]` 会失败或 FID 混样本。必须给 E2b 加输出前缀（或改 `para_name`）。

两种“第二 seed”口径先选一个并在日志写清：

- **方案 A（推荐、省 38 分钟）**：只换采样 seeds（如 `seeds=50000-99999`；表里 Seed 写 1 还是 0-49999 之外的区间，需与组长统一口径并在日志注明“采样 seeds 50000-99999，teacher 仍 0-4999”）。`get_pas=yes` 时 teacher traj 目录仍是 `out/traj/cifar10-10-heun-100-0-4999/`，`get_tea_traj` 发现已存在会直接退出（复用 E2 的 teacher 轨迹）；`search_by_pca` 会在新 para_name 下重跑 search（用同一 teacher 数据，几分钟）。
- **方案 B（完整独立重复）**：同时换 teacher seeds，如把 `tea_seeds_list=(0-4999)` 改成 `(5000-9999)`，采样 seeds 换 `50000-99999`，并加 `e2b-` 前缀；teacher 会重新生成（约 38 分钟），目录 `out/traj/cifar10-10-heun-100-5000-9999/`，坐标也独立。

在 `03_代码/pas-official/` 下操作（复制副本，不改共享脚本）：

```bash
cp ../our_changes/run_cifar10.sh ./run_cifar10_e2b.sh
# 1) 在副本的 seeds 段之后（else 分支的 fi 后）加入：
#    if [ -n "${SEEDS_RANGE:-}" ]; then seeds="$SEEDS_RANGE"; fi
# 2) 在副本的 para_name quick10k 前缀段之后加入：
#    if [ -n "${RUN_TAG:-}" ]; then para_name="${RUN_TAG}-$para_name"; fi
# 3) 运行（方案 A；先确保环境里有 stats 与 checkpoint）
SEEDS_RANGE=50000-99999 RUN_TAG=e2b RUN_STAGE=pas bash ./run_cifar10_e2b.sh 2>&1 \
  | tee ../results/raw_logs/E2b_wang_pas_50k.log
```

- 输出目录变成 `out/cifar10/e2b-cifar10-euler-heun-10-yes-yes-.../`，与 E2 完全分开；`coordinates` 文件名也带 `e2b-` 前缀。
- 方案 B 额外把副本里 `tea_seeds_list=(0-4999)` 改成 `(5000-9999)`（或别的 5000 个种子区间），其余同上。
- 结果表 E2b 行（负责人汪汝灵洁）填自己的 FID/时间/日志/commit；不要动 E1/E2 行。E2b 的 Seeds 口径在日志与结果表备注写清楚。

### 3.3 E7/E8 iPNDM（`METHOD_list`、`order`、`lpips`）

官方代码已核对：
- `sample_by_pca.py --solver` 的 `click.Choice` 含 `ipndm`（第 216–217 行 `pas_solvers.ipndm_sampler`）；
- `search_by_pca.py --plug_solver` 的 `click.Choice` 含 `ipndm`（第 211–212 行 `plug_solvers.ipndm_step`）；
- `get_tea_traj.py --plug_solver` 含 `ipndm`（teacher 仍用 `--tea_solver=heun`）；
- `pas_solvers.ipndm_sampler` / `plug_solvers.ipndm_step`：`assert 1 <= max_order <= 4`；`order_list=(3)` → `max_order=3` 合法（推荐 3）；
- `solvers.py` 由仓库 `our_changes` 的 stub + `PYTHONPATH` 解决；`lpips` 需先装（见 3.1）。

配置（在副本 `run_cifar10_wang.sh` 中）：
- `METHOD_list=(ipndm)`（原 `(euler)`）
- `METHOD_TEA_list=(heun)` 不变
- `order_list=(3)` 不变（给 iPNDM 的 `max_order=3`）
- `NFE_list=(10)` 不变（E7/E8 都是 NFE=10）
- `get_pas_list=("no" "yes")` 不变：`RUN_STAGE=baseline` 跑 E7（iPNDM baseline，`get_pas=no`），`RUN_STAGE=pas` 跑 E8（iPNDM + PAS，`get_pas=yes`）

```bash
cp ../our_changes/run_cifar10.sh ./run_cifar10_wang.sh
# 编辑副本：METHOD_list=(ipndm)；其余按上面不变
# 可选 10k 检查（默认 QUICK_10K=1 只跑 baseline；要检查 PAS 把副本 get_pas_list 临时改成 ("yes")）：
QUICK_10K=1 bash ./run_cifar10_wang.sh 2>&1 | tee ../results/raw_logs/quick10k_wang_ipndm.log
# 正式 E7（baseline）：
RUN_STAGE=baseline bash ./run_cifar10_wang.sh 2>&1 | tee ../results/raw_logs/E7_wang_ipndm_nfe10_50k.log
# 正式 E8（iPNDM + PAS）：
RUN_STAGE=pas bash ./run_cifar10_wang.sh 2>&1 | tee ../results/raw_logs/E8_wang_ipndm_pas_nfe10_50k.log
```

- 输出目录：`para_name` 含 METHOD=`ipndm`，baseline 为 `cifar10-ipndm-heun-10-yes-no-...`，PAS 为 `cifar10-ipndm-heun-10-yes-yes-...`，与 E1/E2（euler）不冲突。
- **E8 会复用 E2 的 teacher 轨迹**：`tea_traj_dir` 为 `out/traj/cifar10-10-heun-100-0-4999/`（与 E2 相同，因为 teacher 目录名不含 `METHOD` 只含 NFE/METHOD_TEA/tea_NFE/tea_seeds）；`get_tea_traj.py` 在目录存在时打印 `tea_traj already exists: ...` 后直接 `tea_traj done.` 并退出。teacher 轨迹与 plug_solver 无关（`euler`/`ipndm`/`deis` 共用 same teacher 步数/索引计算），复用正确且省 ~38 分钟。若目录不存在（如换了 `tea_seeds`），会按 `tea_NFE=100` 重新生成（约 38 分钟）。
- E8 的 `search_by_pca.py` 会在新的 `para_name`（含 ipndm）下重跑并写 `out/coordinates/cifar10-ipndm-heun-10-yes-yes-...pkl`，不会覆盖 E2 的坐标。
- 结果登记：E7/E8 行、附录 C、`logs/day2_wang.md`；FID 两位小数，日志放 `results/raw_logs/`。
- 备注：`iPNDM` 基线预期 FID 比 DDIM 好（原文 NFE=10：3.69 vs 15.69；+PAS 2.84 vs 4.37），但这是我们的参考预期，不是本次结果；以自己实测为准。`results/nfe.csv` 只有 DDIM/PAS 两列，不含 iPNDM 行，不要擅自改它的列结构；如需登记 iPNDM 数值，与张建宇确认放结果表 E7/E8 或另表。

## 四、两人共同的防坑清单（来自我们 E1/E2/10k 实测）

1. **别把 10k 和 50k 写进同一个输出目录**：`fid.py` 要求图数为 10000/30000/50000；混了会 assert 失败或数值被污染。用 `QUICK_10K=1` 的 `quick10k-` 前缀，正式 50k 不加前缀。
2. **重新跑时不要重复提交/重复登记**：每次正式运行在结果表/附录 C/day2 日志各记一行，日志路径写清楚。
3. **checkpoint 首次下载脚本 bug**：首次下载后报 `TypeError: expected string or bytes-like object, got 'NoneType'`，再跑一次即可；不要以为是网络或磁盘错误。
4. **stats 路径**：官方 `fid.py` 用 `./stats/cifar10-32x32.npz`（相对 `pas-official`）；没有该文件会在 `fid.py` 报 FileNotFoundError。
5. **不要提交大文件**：`out/`、`out/traj/`、`out/coordinates/`、`stats/`、`src/`（checkpoint）都在 `.gitignore` 忽略的 `03_代码/pas-official/` 内；只提交日志、结果表、附录、figures、脚本。
6. **不要改官方核心算法**：只动 `run.sh` 配置副本；如果改了脚本，记录改了什么、为什么。
7. **耗时**：NFE=20 的 PAS 50k 采样约 2 小时级，teacher 约 40 分钟；iPNDM PAS 的 teacher 复用 E2（若同 tea_seeds）可省 38 分钟；请用后台作业、先 10k 快速检查，不要卡在前台。

## 五、12/18–12/20 复核：脚本已并入 main 并逐行确认

> 复核人：游政航；日期：2026-12-18 初核、2026-12-20 终核。
> 基准：`origin/main@b8d4369`（已合并到本地核对；只读脚本与日志，未改任何脚本）。

### 5.1 高旻昊：`03_代码/our_changes/run_nfe_gao.sh`

- `NFE_SEL` 只接受 `5` 或 `20`（其它值直接报错退出），不会把 NFE=10 的 E1/E2 重跑；默认 `NFE_SEL=5`。
- `RUN_STAGE=baseline` → `get_pas_list=("no")`（E3/E5）；`RUN_STAGE=pas` → `("yes")`（E4/E6）；不填时正式跑 both、10k 只跑 baseline。
- 正式 `seeds=0-49999`；`QUICK_10K=1` 用 `0-9999` 且 `para_name` 加 `quick10k-` 前缀，10k 与 50k 目录分开。
- `BATCH_SIZE`、`GPU_INDEX` 可由环境变量覆盖，默认 16 / 0；`METHOD=euler`、`METHOD_TEA=heun`、`PCA_num=4`、`tea_NFE=100`、`tea_seeds=0-4999`、`order=3`、`steps=$((NFE+1))`，与 `run_cifar10.sh` 一致。
- 运行前 preflight 检查 `torch/torchvision/numpy/lpips/scipy`、CUDA、checkpoint 与 `stats/cifar10-32x32.npz`；跑完打印 `png count`。
- 与第 3.1 节的要求一致：`PYTHONPATH` 注入 `our_changes/solvers.py`，官方代码未改。
- 日志确认：E3/E4 开头均为 `NFE=5 ... seeds=0-49999`，E5/E6 为 `NFE=20 ... seeds=0-49999`；E4/E6 有 `tea_NFE=100, tea_seeds=0-4999`；E5/E6 为 `batch=32`（4090 24GB，见 5.3）。

### 5.2 汪汝灵洁：`03_代码/our_changes/run_cifar10_wang.sh`

- `SOLVER` 可设 `euler|ipndm`（E2b 用 euler，E7/E8 用 ipndm），`ORDER` 默认 3；`order_list=("$ORDER")` 把 `order=3` 写进 `para_name`，并把 `--max_order=3` 传给 `search_by_pca.py`（第 141 行）与 `sample_by_pca.py`（第 152 行），与 3.3 节「iPNDM 用 `max_order=3`」一致；`NFE_list=(10)`。
- `SEEDS` 可覆盖（E2b 用 `50000-99999`），`QUICK_SEEDS` 默认 `0-9999`；`OUT_TAG=e2b|e7|e8` 给 `para_name` 加前缀，输出目录与坐标文件都和 E2 分开。
- **种子区间按日志确认**：`E2b_wang_pas_50k_seed2.log` 头为 `SOLVER=euler ORDER=3 SEEDS=50000-99999 TAG=e2b`；`E7_wang_ipndm_baseline_50k.log` 与 `E8_wang_ipndm_pas_50k.log` 头均为 `SOLVER=ipndm ORDER=3 SEEDS=0-49999 TAG=e7/e8`。即只有 E2b 换了 50000–99999，E7/E8 与 E1/E2 同为 0–49999，与结果表 E2b「采样 seeds 50000–99999」、E7/E8「Seed 0」一致。
- `BATCH_SIZE=16`、`GPU_INDEX=0`、`tea_NFE_list=(100)`、`tea_seeds_list=(0-4999)`、`PCA_num_list=(4)`，与 E1/E2 口径一致。
- 脚本自动把 `our_changes` 加进 `PYTHONPATH`；找不到 `torchrun` 时自动把 `$HOME/miniconda3/bin` 加进 `PATH`。

### 5.3 结果、teacher 复用与图 3 数字核对

- `results/nfe.csv` 与结果表 E3–E6 一致：NFE=5 为 `49.65 / 17.26`，NFE=10 为 `15.68 / 4.35`，NFE=20 为 `6.06 / 2.64`；E7 `3.69`、E8 `2.83`、E2b `4.42` 已入表。
- 口径提醒：结果表记录 E5/E6 在 RTX 4090 24GB、batch 32 下跑（脚本支持环境变量覆盖），与 E1–E4 的 4060/batch 16 不同；报告与 PPT 引用这两组时应注明硬件/batch 差异。
- teacher 复用核对：`tea_traj_dir` 由 `$DATASET-$NFE-$METHOD_TEA-$tea_NFE-$tea_seeds` 拼成（不含 METHOD/SOLVER），E8 日志中 `get_tea_traj.py` 输出 `tea_traj already exists: out/traj/cifar10-10-heun-100-0-4999/.` 后直接 `tea_traj done.`，即复用 E2/E2b 的 teacher 轨迹（结果表 E8 耗时栏「复用 E2b teacher 轨迹」）；E7 是 baseline（`get_pas=no`），不需要 teacher。与 3.3 节判断一致。
