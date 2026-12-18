#!/usr/bin/env bash
# =============================================================================
# run_pca_ablation.sh — 曲慧怡（feat/qu-method）产出
# 用途：PCA 维数消融 E9（PCA_num=2）/ E11（PCA_num=4）
# 基线配置与 03_代码/our_changes/run_cifar10.sh 完全一致（E2 PAS 的设置），
# 只把 PCA_num 变成可循环的变量，并允许复用 teacher 轨迹，不改官方算法代码。
#
# 用法（WSL2，pas 环境，在仓库根目录）：
#   cd 03_代码/pas-official
#   PCA_NUM_LIST="2" bash ../our_changes/run_pca_ablation.sh          # 跑 E9
#   PCA_NUM_LIST="4" SKIP_TEACHER=1 bash ../our_changes/run_pca_ablation.sh  # 跑 E11，复用轨迹
#
# 固定设置（与 E1/E2 对齐，保证可比）：
#   dataset=cifar10, solver=euler(DDIM), tea_solver=heun, tea_NFE=100,
#   tea_seeds=0-4999, NFE=10(steps=11), batch=16, seeds=0-49999,
#   schedule=polygon rho=7, loss=L1, lr=0.01, tau=0.0001, order=3, use_xT=yes
# =============================================================================

set -euo pipefail

_SRC="${BASH_SOURCE[0]:-$0}"
SCRIPT_DIR="$(cd "$(dirname "$_SRC")" && pwd)"
if [ -f "$SCRIPT_DIR/solvers.py" ]; then
    OUR_CHANGES_DIR="$SCRIPT_DIR"
elif [ -f "$SCRIPT_DIR/../our_changes/solvers.py" ]; then
    OUR_CHANGES_DIR="$(cd "$SCRIPT_DIR/../our_changes" && pwd)"
else
    echo "ERROR: cannot find 03_代码/our_changes/solvers.py" >&2
    exit 1
fi
export PYTHONPATH="$OUR_CHANGES_DIR${PYTHONPATH:+:$PYTHONPATH}"

PCA_NUM_LIST="${PCA_NUM_LIST:-2 4}"   # 要跑的 PCA 维数
SKIP_TEACHER="${SKIP_TEACHER:-0}"     # 1=复用已有 teacher 轨迹（轨迹目录与 PCA_num 无关，可共用）
GPU_INDEX="${GPU_INDEX:-0}"

DATASET=cifar10
METHOD=euler
METHOD_TEA=heun
NFE=10
steps=$((NFE + 1))
BATCH_SIZE=16
seeds=0-49999
tea_NFE=100
tea_seeds=0-4999
order=3
use_xT=yes
first_time_tau=0.0001
others_time_tau=0.0001
schedule_type=polynomial
loss_type=L1
learning_rate=0.01
epochs=1000
early_stop=10

tea_traj_dir="out/traj/$DATASET-$NFE-$METHOD_TEA-$tea_NFE-$tea_seeds/"
ref_path="./stats/cifar10-32x32.npz"

if [ ! -f "$ref_path" ]; then
    echo "ERROR: 缺少 $ref_path。可执行：" >&2
    echo "  curl -L -o stats/cifar10-32x32.npz https://nvlabs-fi-cdn.nvidia.com/edm/fid-refs/cifar10-32x32.npz" >&2
    exit 1
fi

for PCA_num in $PCA_NUM_LIST; do
    para_name="$DATASET-$METHOD-$METHOD_TEA-$NFE-$use_xT-yes-$first_time_tau-$others_time_tau-$tea_NFE-$tea_seeds-$PCA_num-$schedule_type-$learning_rate-$loss_type-$order"
    out_dir="out/$DATASET/$para_name"

    echo "==================== PCA_num=$PCA_num ===================="
    echo "para_name: $para_name"
    echo "out_dir  : $out_dir"
    echo "start $(date '+%Y-%m-%d %H:%M:%S')"

    if [ "$SKIP_TEACHER" = "1" ] && [ -d "$tea_traj_dir" ]; then
        echo "[skip] 复用已有 teacher 轨迹: $tea_traj_dir"
    else
        echo "[1/4] teacher trajectory"
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1 \
        get_tea_traj.py --dataset_name=$DATASET --batch=$BATCH_SIZE --seeds=$tea_seeds --tea_NFE=$tea_NFE \
        --plug_solver=$METHOD --tea_traj_dir=$tea_traj_dir \
        --tea_solver=$METHOD_TEA --num_steps=$steps \
        --schedule_type=$schedule_type --schedule_rho=7
    fi

    echo "[2/4] search_by_pca (训练坐标)"
    CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1 \
    search_by_pca.py --dataset_name=$DATASET --use_xT=$use_xT --loss_type=$loss_type --plug_solver=$METHOD \
    --epochs=$epochs --early_stop=$early_stop --learning_rate=$learning_rate --PCA_num=$PCA_num \
    --first_time_tau=$first_time_tau --others_time_tau=$others_time_tau --para_name=$para_name \
    --tea_traj_dir=$tea_traj_dir \
    --num_steps=$steps --max_order=$order

    echo "[3/4] sample_by_pca (50k 采样)"
    CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1 \
    sample_by_pca.py --dataset_name=$DATASET --outdir=$out_dir --seeds=$seeds --batch=$BATCH_SIZE \
    --PCA_num=$PCA_num --get_pas=yes --use_xT=$use_xT --para_name=$para_name \
    --solver=$METHOD --num_steps=$steps \
    --schedule_type=$schedule_type --schedule_rho=7 --max_order=$order

    echo "[4/4] FID"
    CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1 \
    fid.py calc --images=$out_dir --ref=$ref_path

    echo "end $(date '+%Y-%m-%d %H:%M:%S')  PCA_num=$PCA_num"
done
