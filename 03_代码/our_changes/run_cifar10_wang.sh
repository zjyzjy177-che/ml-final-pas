#!/bin/bash
# =============================================================================
# run_cifar10_wang.sh — 汪汝灵洁（feat/wang-visual）产出，Day 2
# 来源：03_代码/our_changes/run_cifar10.sh（游政航）→ 官方 run.sh（onefly123/PAS @ ea6951b）
# 只做“配置参数化”，不改核心算法；所有改动以 [our_changes/wang] 标注。
#
# 为什么单独一个文件：E2b 要换一组采样 seeds、E7/E8 要换 solver=ipndm，
# 而 run_cifar10.sh 里这些是写死的字面量；另起一份可避免和高旻昊（他也在改同一个
# 文件做 NFE 曲线）产生 merge 冲突，两份脚本的算法路径完全一致。
#
# 新增环境变量（不传就是原脚本默认值）：
#   SOLVER=euler|ipndm    采样 solver，默认 euler（=DDIM）
#   ORDER=3               ipndm/deis 的 max_order，默认 3
#   SEEDS=0-49999         50k 正式采样 seeds 区间
#   QUICK_SEEDS=0-9999    10k 快速检查 seeds 区间
#   OUT_TAG=e2b           给 para_name 加前缀，隔离输出目录（不给就和 run_cifar10.sh 一致）
# 其余沿用：RUN_STAGE=both|baseline|pas，QUICK_10K=1
#
# 用法（WSL2，cwd 必须是 03_代码/pas-official）：
#   PYTHONUNBUFFERED=1 QUICK_10K=1 bash ../our_changes/run_cifar10_wang.sh
#   PYTHONUNBUFFERED=1 RUN_STAGE=both SEEDS=50000-99999 OUT_TAG=e2b bash ../our_changes/run_cifar10_wang.sh
#   PYTHONUNBUFFERED=1 RUN_STAGE=baseline SOLVER=ipndm ORDER=3 OUT_TAG=e7 bash ../our_changes/run_cifar10_wang.sh
#   PYTHONUNBUFFERED=1 RUN_STAGE=pas    SOLVER=ipndm ORDER=3 OUT_TAG=e8 bash ../our_changes/run_cifar10_wang.sh
# =============================================================================

# ---- [our_changes/wang] 固定 solvers.py 占位模块的 PYTHONPATH ----
_SRC="${BASH_SOURCE[0]:-$0}"
SCRIPT_DIR="$(cd "$(dirname "$_SRC")" && pwd)"
if [ -f "$SCRIPT_DIR/solvers.py" ]; then
    OUR_CHANGES_DIR="$SCRIPT_DIR"
elif [ -f "$SCRIPT_DIR/../our_changes/solvers.py" ]; then
    OUR_CHANGES_DIR="$(cd "$SCRIPT_DIR/../our_changes" && pwd)"
else
    echo "ERROR: cannot find 03_代码/our_changes/solvers.py (upstream ea6951b is missing solvers.py)." >&2
    exit 1
fi
export PYTHONPATH="$OUR_CHANGES_DIR${PYTHONPATH:+:$PYTHONPATH}"

# ---- [our_changes/wang] 找不到 torchrun 时自动补 conda bin 到 PATH ----
if ! command -v torchrun >/dev/null 2>&1; then
    if [ -x "$HOME/miniconda3/bin/torchrun" ]; then
        export PATH="$HOME/miniconda3/bin:$PATH"
        echo "[wang] torchrun 不在 PATH，已自动加入 $HOME/miniconda3/bin"
    else
        echo "ERROR: 找不到 torchrun，请先激活 conda 环境（如 conda activate base）" >&2
        exit 1
    fi
fi

QUICK_10K="${QUICK_10K:-0}"
RUN_STAGE="${RUN_STAGE:-both}"

# ---- [our_changes/wang] 可覆盖的配置项 ----
SOLVER="${SOLVER:-euler}"          # euler(=DDIM) | ipndm
ORDER="${ORDER:-3}"                # ipndm 推荐 3
SEEDS="${SEEDS:-0-49999}"          # 正式 50k 采样区间
QUICK_SEEDS="${QUICK_SEEDS:-0-9999}"
OUT_TAG="${OUT_TAG:-}"

GUIDANCE_FLAGS=""                  # CIFAR-10 无 CFG，只有 ms_coco 才用
DATASET_list=("cifar10")

GPU_INDEX=0
if [ "$QUICK_10K" = "1" ]; then
    get_pas_list=("no")
elif [ "$RUN_STAGE" = "baseline" ]; then
    get_pas_list=("no")
elif [ "$RUN_STAGE" = "pas" ]; then
    get_pas_list=("yes")
else
    get_pas_list=("no" "yes")
fi
cal_fid="yes"

order_list=("$ORDER")
tea_NFE_list=(100)
tea_seeds_list=(0-4999)
METHOD_list=("$SOLVER")            # [our_changes/wang] 原为 (euler)
METHOD_TEA_list=(heun)
PCA_num_list=(4)
use_xT_list=("yes")
first_time_tau_list=(0.0001)
others_time_tau_list=(0.0001)
schedule_type_list=("polynomial")
loss_type_list=("L1")
learning_rate_list=(0.01)
NFE_list=(10)                      # 本次只有 NFE=10（NFE 曲线是高旻昊的活）

epochs=1000
early_stop=10

for DATASET in "${DATASET_list[@]}"; do
for order in "${order_list[@]}"; do
for METHOD in "${METHOD_list[@]}"; do
for METHOD_TEA in "${METHOD_TEA_list[@]}"; do
for PCA_num in "${PCA_num_list[@]}"; do
for tea_NFE in "${tea_NFE_list[@]}"; do
for use_xT in "${use_xT_list[@]}"; do
for tea_seeds in "${tea_seeds_list[@]}"; do
for first_time_tau in "${first_time_tau_list[@]}"; do
for others_time_tau in "${others_time_tau_list[@]}"; do
for get_pas in "${get_pas_list[@]}"; do
for schedule_type in "${schedule_type_list[@]}"; do
for loss_type in "${loss_type_list[@]}"; do
for learning_rate in "${learning_rate_list[@]}"; do
for NFE in "${NFE_list[@]}"; do

steps=$((NFE + 1))

# [our_changes/wang] 采样 seeds 由环境变量决定
if [ "$QUICK_10K" = "1" ]; then
    seeds="$QUICK_SEEDS"
else
    seeds="$SEEDS"
fi

BATCH_SIZE=16   # 8GB 显存

para_name="$DATASET-$METHOD-$METHOD_TEA-$NFE-$use_xT-$get_pas-$first_time_tau-$others_time_tau-$tea_NFE-$tea_seeds-$PCA_num-$schedule_type-$learning_rate-$loss_type-$order"
if [ "$QUICK_10K" = "1" ]; then
    para_name="quick10k-$para_name"
fi
if [ -n "$OUT_TAG" ]; then
    para_name="$OUT_TAG-$para_name"   # [our_changes/wang] 隔离输出目录与 coordinates
fi
out_dir=out/$DATASET/$para_name
tea_traj_dir="out/traj/$DATASET-$NFE-$METHOD_TEA-$tea_NFE-$tea_seeds/"

echo -e "\n[wang] start $(date '+%F %T')  RUN_STAGE=$RUN_STAGE QUICK_10K=$QUICK_10K SOLVER=$METHOD ORDER=$order SEEDS=$seeds TAG=${OUT_TAG:-none}"
echo -e "para_name: $para_name\n"

    if [ "$get_pas" = "yes" ]; then
        SOLVER_FLAGS="--tea_solver=$METHOD_TEA --num_steps=$steps"
        SCHEDULE_FLAGS="--schedule_type=$schedule_type --schedule_rho=7"
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1\
        get_tea_traj.py --dataset_name=$DATASET --batch=$BATCH_SIZE --seeds=$tea_seeds --tea_NFE=$tea_NFE\
        --plug_solver=$METHOD --tea_traj_dir=$tea_traj_dir\
        $SOLVER_FLAGS $SCHEDULE_FLAGS $GUIDANCE_FLAGS || { echo "[wang] FAILED: get_tea_traj"; exit 1; }

        SOLVER_FLAGS="--num_steps=$steps"
        ADDITIONAL_FLAGS="--max_order=$order"
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1\
        search_by_pca.py --dataset_name=$DATASET --use_xT=$use_xT  --loss_type=$loss_type --plug_solver=$METHOD\
        --epochs=$epochs --early_stop=$early_stop --learning_rate=$learning_rate --PCA_num=$PCA_num\
        --first_time_tau=$first_time_tau  --others_time_tau=$others_time_tau  --para_name=$para_name --tea_traj_dir=$tea_traj_dir\
        $SOLVER_FLAGS $ADDITIONAL_FLAGS $GUIDANCE_FLAGS || { echo "[wang] FAILED: search_by_pca"; exit 1; }
    fi

    if [ "$cal_fid" = "yes" ]; then
        SOLVER_FLAGS="--solver=$METHOD --num_steps=$steps"
        SCHEDULE_FLAGS="--schedule_type=$schedule_type --schedule_rho=7"
        ADDITIONAL_FLAGS="--max_order=$order"
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1\
        sample_by_pca.py --dataset_name=$DATASET --outdir=$out_dir  --seeds=$seeds  --batch=$BATCH_SIZE\
        --PCA_num=$PCA_num --get_pas=$get_pas --use_xT=$use_xT --para_name=$para_name\
        $SOLVER_FLAGS $SCHEDULE_FLAGS $ADDITIONAL_FLAGS $GUIDANCE_FLAGS || { echo "[wang] FAILED: sample_by_pca"; exit 1; }

        if [ "$DATASET" = "cifar10" ]; then
            ref_path="./stats/cifar10-32x32.npz"
        elif [ "$DATASET" = "ffhq" ]; then
            ref_path="./stats/ffhq-64x64.npz"
        elif [ "$DATASET" = "imagenet64" ]; then
            ref_path="./stats/imagenet-64x64.npz"
        elif [ "$DATASET" = "lsun_bedroom" ]; then
            ref_path="./stats/lsun_bedroom-256x256.npz"
        elif [ "$DATASET" = "ms_coco" ]; then
            ref_path="./stats/ms_coco-512x512.npz"
        fi

        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1\
        fid.py calc --images=$out_dir --ref=$ref_path || { echo "[wang] FAILED: fid"; exit 1; }
        echo -e "[wang] fid done for $para_name  $(date '+%F %T')"
    fi

echo -e "[wang] end   $(date '+%F %T')  para_name=$para_name"
done
done
done
done
done
done
done
done
done
done
done
done
done
done
done
