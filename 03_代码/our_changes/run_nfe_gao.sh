#!/bin/bash
# =============================================================================
# run_nfe_gao.sh — 高旻昊（feat/gao-extension）产出 · Day 2 E3–E6（NFE=5/20 曲线）
# 来源：复制自 03_代码/our_changes/run_cifar10.sh（游政航 feat/you-core），仅改配置开关；
#       不改官方核心代码，不改 run_cifar10.sh 本身（对照 AGENTS.md：只改配置，不改算法）。
#
# 与 run_cifar10.sh 的区别（均为配置项）：
#   - NFE_SEL：选 NFE=5 或 20（上游 run_cifar10.sh 写死 NFE_list=(10)，是 E1/E2 用的）
#   - RUN_STAGE=baseline|pas|both：选只跑 DDIM baseline（E3/E5）、只跑 PAS（E4/E6）或两者
#   - QUICK_10K=1：seeds 0-9999 的 10k 快速检查，输出目录加 quick10k- 前缀，不碰 50k 结果
#   - 会自动 cd 到 03_代码/pas-official 再运行，避免贴错目录
#   - 运行前先自检：conda pas 环境、checkpoint、stats 是否就位
# 其余超参（GPU_INDEX=0、BATCH_SIZE=16、METHOD=euler、METHOD_TEA=heun、PCA_num=4、
# tea_NFE=100、tea_seeds=0-4999、use_xT=yes、tau=0.0001、order=3、schedule=polynomial、
# loss=L1、lr=0.01、epochs=1000、early_stop=10、cal_fid=yes）与 run_cifar10.sh 完全一致，
# 保证 E3–E6 与游政航的 E1/E2 可直接比较。
#
# 对应关系（组长分工）：
#   NFE_SEL=5  RUN_STAGE=baseline  → E3   NFE=5  DDIM baseline  50k
#   NFE_SEL=5  RUN_STAGE=pas       → E4   NFE=5  DDIM + PAS     50k
#   NFE_SEL=20 RUN_STAGE=baseline  → E5   NFE=20 DDIM baseline  50k
#   NFE_SEL=20 RUN_STAGE=pas       → E6   NFE=20 DDIM + PAS     50k
#
# 用法（WSL2 Ubuntu，(pas) 环境下；日志用 tee 另存）：
#   # 10k 快速检查（只用于验证流程，不当正式结果；结果 FID 偏高是正常的）
#   QUICK_10K=1 NFE_SEL=5 RUN_STAGE=baseline bash /mnt/c/Users/li/Desktop/ml-final-pas/03_代码/our_changes/run_nfe_gao.sh
#   # 正式 50k 跑某一项（示例：E3）
#   NFE_SEL=5 RUN_STAGE=baseline bash /mnt/c/Users/li/Desktop/ml-final-pas/03_代码/our_changes/run_nfe_gao.sh 2>&1 | tee /mnt/c/Users/li/Desktop/ml-final-pas/results/raw_logs/E3_gao_baseline_nfe5_50k.log
#   # 正式 50k 跑 PAS（示例：E4；会先出 teacher 轨迹再做 search，耗时长）
#   NFE_SEL=5 RUN_STAGE=pas bash /mnt/c/Users/li/Desktop/ml-final-pas/03_代码/our_changes/run_nfe_gao.sh 2>&1 | tee /mnt/c/Users/li/Desktop/ml-final-pas/results/raw_logs/E4_gao_pas_nfe5_50k.log
#
# 注意：
#   - 官方脚本内 fid.py 的 --num 未指定，默认对 out_dir 下全部图片算 FID（50k 正式 / 10k 快速）。
#   - 10k 快速检查结果只写“快速检查”，不进 results/nfe.csv 的正式值。
#   - 不提交 stats/、checkpoint、data/、*.bin、pas-official/（均被 .gitignore 忽略）。
# =============================================================================

set -u

# ---- 定位目录：脚本在 03_代码/our_changes/，运行目录固定为 03_代码/pas-official ----
_SRC="${BASH_SOURCE[0]:-$0}"
SCRIPT_DIR="$(cd "$(dirname "$_SRC")" && pwd)"
PAS_DIR="$(cd "$SCRIPT_DIR/../pas-official" 2>/dev/null && pwd || true)"
if [ -z "$PAS_DIR" ] || [ ! -f "$PAS_DIR/sample_by_pca.py" ]; then
    echo "ERROR: 找不到 03_代码/pas-official/sample_by_pca.py，请检查仓库路径。" >&2
    exit 1
fi
cd "$PAS_DIR" || exit 1

# ---- [our_changes] 上游 ea6951b 缺 solvers.py，用 our_changes/solvers.py 占位模块 ----
if [ ! -f "$SCRIPT_DIR/solvers.py" ]; then
    echo "ERROR: 找不到 $SCRIPT_DIR/solvers.py（上游缺 solvers.py 占位模块）。" >&2
    exit 1
fi
export PYTHONPATH="$SCRIPT_DIR${PYTHONPATH:+:$PYTHONPATH}"

# ---- 开关（环境变量）----
NFE_SEL="${NFE_SEL:-5}"         # 5 或 20
RUN_STAGE="${RUN_STAGE:-}"      # baseline / pas / both；不填时：正式=both，QUICK_10K=1=baseline
QUICK_10K="${QUICK_10K:-0}"     # 1=seeds 0-9999 快速检查；0=seeds 0-49999 正式
BATCH_SIZE="${BATCH_SIZE:-16}"  # 8GB 显存用 16；OOM 时改成 8 重跑
GPU_INDEX="${GPU_INDEX:-0}"

if [ -z "$RUN_STAGE" ]; then
    if [ "$QUICK_10K" = "1" ]; then RUN_STAGE="baseline"; else RUN_STAGE="both"; fi
fi

case "$NFE_SEL" in
    5|5.0) NFE=5 ;;
    20) NFE=20 ;;
    *) echo "ERROR: NFE_SEL 只支持 5 或 20（E3-E6），收到: $NFE_SEL" >&2; exit 1 ;;
esac
case "$RUN_STAGE" in
    baseline|pas|both) ;;
    *) echo "ERROR: RUN_STAGE 只支持 baseline / pas / both，收到: $RUN_STAGE" >&2; exit 1 ;;
esac

# ---- 运行前自检：环境、checkpoint、stats ----
echo "=== [preflight] 检查 (pas) 环境与依赖 ==="
if ! python -c "import torch, torchvision, numpy, lpips, scipy; assert torch.cuda.is_available()" 2>/dev/null; then
    echo "ERROR: 当前 python 不可用或 CUDA 不可用。请先 conda activate pas，并确认 torch.cuda.is_available()=True。" >&2
    exit 1
fi
python - <<'PY'
import torch
print("torch", torch.__version__, "cuda_available", torch.cuda.is_available(), "device", torch.cuda.get_device_name(0))
PY

if [ ! -f src/cifar10/edm-cifar10-32x32-uncond-vp.pkl ]; then
    echo "ERROR: 缺少 src/cifar10/edm-cifar10-32x32-uncond-vp.pkl（CIFAR-10 checkpoint）。" >&2
    exit 1
fi
if [ ! -f stats/cifar10-32x32.npz ]; then
    echo "ERROR: 缺少 stats/cifar10-32x32.npz（FID 统计文件）。" >&2
    exit 1
fi
echo "=== [preflight] checkpoint / stats 已就位 ==="

# ---- 配置（与 run_cifar10.sh 完全一致，只把 NFE/get_pas 换成开关）----
DATASET="cifar10"
METHOD="euler"
METHOD_TEA="heun"
PCA_num="4"
tea_NFE="100"
tea_seeds="0-4999"
use_xT="yes"
first_time_tau="0.0001"
others_time_tau="0.0001"
schedule_type="polynomial"
loss_type="L1"
learning_rate="0.01"
order="3"
epochs="1000"
early_stop="10"
cal_fid="yes"
GUIDANCE_FLAGS=""
steps=$((NFE + 1))

if [ "$QUICK_10K" = "1" ]; then
    seeds="0-9999"
else
    seeds="0-49999"
fi

# QUICK_10K 只影响 seeds（0-9999）和输出目录前缀；跑 baseline 还是 PAS 由 RUN_STAGE 决定
if [ "$RUN_STAGE" = "baseline" ]; then
    get_pas_list=("no")
elif [ "$RUN_STAGE" = "pas" ]; then
    get_pas_list=("yes")
else
    get_pas_list=("no" "yes")
fi

# 注意：para_name 与官方 run.sh 公式一致；quick 检查额外加 quick10k- 前缀隔离输出
for get_pas in "${get_pas_list[@]}"; do
    para_name="$DATASET-$METHOD-$METHOD_TEA-$NFE-$use_xT-$get_pas-$first_time_tau-$others_time_tau-$tea_NFE-$tea_seeds-$PCA_num-$schedule_type-$learning_rate-$loss_type-$order"
    if [ "$QUICK_10K" = "1" ]; then
        para_name="quick10k-$para_name"
    fi
    out_dir="out/$DATASET/$para_name"
    tea_traj_dir="out/traj/$DATASET-$NFE-$METHOD_TEA-$tea_NFE-$tea_seeds/"

    echo -e "\n================ [gao NFE 曲线] ================"
    echo "NFE=$NFE  get_pas=$get_pas  seeds=$seeds  batch=$BATCH_SIZE  NFE_SEL=$NFE_SEL  RUN_STAGE=$RUN_STAGE  QUICK_10K=$QUICK_10K"
    echo "para_name: $para_name"
    echo "out_dir:   $out_dir"
    echo "tea_traj_dir: $tea_traj_dir"
    echo "start: $(date '+%F %T')"
    echo "================================================"

    if [ "$get_pas" = "yes" ]; then
        echo -e "\n---- [1/3] teacher trajectory（tea_NFE=$tea_NFE, tea_seeds=$tea_seeds）----"
        SOLVER_FLAGS="--tea_solver=$METHOD_TEA --num_steps=$steps"
        SCHEDULE_FLAGS="--schedule_type=$schedule_type --schedule_rho=7"
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1 \
        get_tea_traj.py --dataset_name=$DATASET --batch=$BATCH_SIZE --seeds=$tea_seeds --tea_NFE=$tea_NFE \
        --plug_solver=$METHOD --tea_traj_dir=$tea_traj_dir \
        $SOLVER_FLAGS $SCHEDULE_FLAGS $GUIDANCE_FLAGS

        echo -e "\n---- [2/3] search_by_pca（PAS 坐标搜索）----"
        SOLVER_FLAGS="--num_steps=$steps"
        ADDITIONAL_FLAGS="--max_order=$order"
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1 \
        search_by_pca.py --dataset_name=$DATASET --use_xT=$use_xT --loss_type=$loss_type --plug_solver=$METHOD \
        --epochs=$epochs --early_stop=$early_stop --learning_rate=$learning_rate --PCA_num=$PCA_num \
        --first_time_tau=$first_time_tau --others_time_tau=$others_time_tau --para_name=$para_name --tea_traj_dir=$tea_traj_dir \
        $SOLVER_FLAGS $ADDITIONAL_FLAGS $GUIDANCE_FLAGS
    fi

    if [ "$cal_fid" = "yes" ]; then
        echo -e "\n---- [采样] sample_by_pca（get_pas=$get_pas, seeds=$seeds）----"
        SOLVER_FLAGS="--solver=$METHOD --num_steps=$steps"
        SCHEDULE_FLAGS="--schedule_type=$schedule_type --schedule_rho=7"
        ADDITIONAL_FLAGS="--max_order=$order"
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1 \
        sample_by_pca.py --dataset_name=$DATASET --outdir=$out_dir --seeds=$seeds --batch=$BATCH_SIZE \
        --PCA_num=$PCA_num --get_pas=$get_pas --use_xT=$use_xT --para_name=$para_name \
        $SOLVER_FLAGS $SCHEDULE_FLAGS $ADDITIONAL_FLAGS $GUIDANCE_FLAGS

        echo -e "\n---- [FID] fid.py calc ----"
        ref_path="./stats/cifar10-32x32.npz"
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1 \
        fid.py calc --images=$out_dir --ref=$ref_path
    fi

    echo -e "\nend:   $(date '+%F %T')"
    echo "--- 采样图片数（确认 10k=10000 / 50k=50000）---"
    python - "$out_dir" <<'PY'
import os, sys
d = sys.argv[1]
n = 0
for root, _, files in os.walk(d):
    n += sum(1 for f in files if f.endswith('.png'))
print("png count:", n, "in", d)
PY
done

echo -e "\n[gao NFE 曲线] 全部结束：NFE_SEL=$NFE_SEL  RUN_STAGE=$RUN_STAGE  QUICK_10K=$QUICK_10K"
