#!/bin/bash
# =============================================================================
# run_cifar10.sh — 游政航（feat/you-core）产出
# 来源：官方 run.sh（https://github.com/onefly123/PAS，commit ea6951bf815e30852d564e40399bb60d9b3a2ee3）
# 只改配置/环境，不改核心算法。改动点均以 [our_changes] 标注（对照 AGENTS.md 4.1）：
#   - DATASET_list=("cifar10")   与要求一致（上游已是此值）
#   - get_pas_list=("no" "yes")  上游原为 ("yes")：先跑 baseline，再跑 PAS
#   - NFE_list=(10)              上游原为 (5 6 8 10)：先只跑主结果 NFE=10
#   - GPU_INDEX=0                与要求一致（上游已是此值），单卡
#   - CIFAR 的 BATCH_SIZE=16     上游 cifar10 走 else 分支为 64；新增 cifar10 分支设为 16（8GB 显存，OOM 改 8）
# 用法（WSL2 里、使用 ~/miniconda3/envs/pas 环境时）：
#   cd 03_代码/pas-official
#   bash ../our_changes/run_cifar10.sh              # 正式：baseline + PAS，各 50k（seeds 0-49999）
#   RUN_STAGE=baseline bash ../our_changes/run_cifar10.sh  # 正式：只跑 E1 baseline（50k，get_pas=no）
#   RUN_STAGE=pas bash ../our_changes/run_cifar10.sh       # 正式：只跑 E2 PAS（50k，get_pas=yes：teacher traj + search + 采样 + FID）
#   QUICK_10K=1 bash ../our_changes/run_cifar10.sh  # 快速检查：只跑 baseline，seeds 0-9999，输出目录以 quick10k- 开头
#   （也可以把脚本 cp 到 pas-official 目录后运行；脚本会自动找 03_代码/our_changes/solvers.py。）
# PYTHONPATH：脚本开头会把 03_代码/our_changes 加入 PYTHONPATH，以提供上游 ea6951b 缺失的 solvers.py 空占位模块；
#   不需要改官方仓库文件，也不依赖临时目录。
# 已知的上游问题（详见 logs/day1_you.md / logs/day2_you.md，未改官方核心文件）：
#   1) ea6951b 缺 solvers.py，5 个入口脚本里的 `import solvers` 会报 ModuleNotFoundError；
#      已由本目录的 solvers.py（空占位）经 PYTHONPATH 固定解决。
#   2) 首次运行会自动下载 CIFAR-10 checkpoint（约 213 MB）到 ./src/cifar10/；首次下载后
#      check_file_by_key 返回 None 会报 TypeError，直接再运行一次即可（checkpoint 已存在时正常）。
#   3) FID 需要官方 README 的 stats/cifar10-32x32.npz（已下载到 ./stats/）。
# 注意：QUICK_10K=1 的 10k 结果只用于快速检查，不写进正式结果；para_name 加 quick10k- 前缀避免与 50k 输出混淆。
# =============================================================================

# ---- [our_changes] 固定 solvers.py 占位模块的 PYTHONPATH ----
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

# ---- [our_changes] 快速检查开关：默认 0=正式 AGENTS 4.1 配置；QUICK_10K=1=仅 baseline + seeds 0-9999 ----
QUICK_10K="${QUICK_10K:-0}"

# ---- [our_changes] 正式运行阶段开关：both(默认，先 baseline 后 PAS) / baseline(只跑 E1) / pas(只跑 E2) ----
RUN_STAGE="${RUN_STAGE:-both}"

# nohup bash -c '
DATASET_list=("cifar10")  # "cifar10" "ffhq" "imagenet64" "lsun_bedroom" "ms_coco"  # [our_changes] 仅 CIFAR-10（与要求一致，上游已是此值）

GPU_INDEX=0  # [our_changes] 单卡，与要求一致（上游已是此值）
if [ "$QUICK_10K" = "1" ]; then
    get_pas_list=("no")  # [our_changes] 10k 快速检查只跑 baseline
elif [ "$RUN_STAGE" = "baseline" ]; then
    get_pas_list=("no")  # [our_changes] 正式 E1：只跑 50k baseline（get_pas=no）
elif [ "$RUN_STAGE" = "pas" ]; then
    get_pas_list=("yes")  # [our_changes] 正式 E2：只跑 50k PAS（get_pas=yes）
else
    get_pas_list=("no" "yes")  # "yes" or "no"  Explanation: Whether to use the PAS method.  # [our_changes] 上游原为 ("yes")：先 baseline 再 PAS
fi
cal_fid="yes"  # "yes" "no"  Explanation: Whether to perform the FID computation

order_list=(3)  # 4 3 2  Explanation: Order for ipndm (recommended as 3) or deis (recommended as 4)
tea_NFE_list=(100)  # Explanation: Approximate NFE to obtain the teacher trajectory
tea_seeds_list=(0-4999)   # 0-9999  0-4999  Explanation: Number of teacher/ground truth trajectories
METHOD_list=(euler)     # euler ipndm deis  Explanation: Baseline solver used
METHOD_TEA_list=(heun)   # heun euler dpm  Explanation: Teacher solver used
PCA_num_list=(4)  # 1 2 3 4  Explanation: Number of PCA components used
use_xT_list=("yes")  # "yes" "no"  Explanation: Whether to use xT to span the trajectory space.
first_time_tau_list=(0.0001)  # 0.0001 0.01  Explanation: Tolerance for the first correction point
others_time_tau_list=(0.0001)  #  Explanation: Tolerance for the other correction points
schedule_type_list=("polynomial")  # "polynomial"  Explanation: Type of schedule used
loss_type_list=("L1")  # "L2" "L1" "LPIPS" "Pseudo_Huber"  Explanation: Type of loss used
learning_rate_list=(0.01)  # 10 1 0.1 0.01 0.001 0.0001  Explanation: Learning rate used
NFE_list=(10)  # 5 6 8 10  Explanation: Number of function evaluations (NFE) used  # [our_changes] 上游原为 (5 6 8 10)：先只跑主结果 10，之后再做 (5 10 20)

epochs=1000  # Explanation: Epochs for coordinate search via gradient descent
early_stop=10  # Explanation: Early stopping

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

if [ "$DATASET" = "ms_coco" ]; then
    GUIDANCE_FLAGS="--guidance_type=cfg --guidance_rate=7.5"
    seeds=0-9999
else
    GUIDANCE_FLAGS=""
    if [ "$QUICK_10K" = "1" ]; then
        seeds=0-9999  # [our_changes] 10k 快速检查
    else
        seeds=0-49999
    fi
fi

if [ "$DATASET" = "lsun_bedroom" ]; then
    BATCH_SIZE=16
elif [ "$DATASET" = "ms_coco" ]; then
    BATCH_SIZE=6
elif [ "$DATASET" = "cifar10" ]; then
    # [our_changes] CIFAR-10 在 8GB 显存下用 batch 16（上游原走 else 分支为 64）；OOM 时改 8
    BATCH_SIZE=16
else
    BATCH_SIZE=64
fi


para_name="$DATASET-$METHOD-$METHOD_TEA-$NFE-$use_xT-$get_pas-$first_time_tau-$others_time_tau-$tea_NFE-$tea_seeds-$PCA_num-$schedule_type-$learning_rate-$loss_type-$order"
if [ "$QUICK_10K" = "1" ]; then
    para_name="quick10k-$para_name"  # [our_changes] 10k 快速检查使用独立输出目录，避免覆盖 50k 结果
fi
out_dir=out/$DATASET/$para_name
tea_traj_dir="out/traj/$DATASET-$NFE-$METHOD_TEA-$tea_NFE-$tea_seeds/"

echo -e "\nDATASET-METHOD-METHOD_TEA-NFE-use_xT-get_pas-first_time_tau-others_time_tau-tea_NFE-tea_seeds_len-PCA_num-schedule_type-learning_rate-loss_type-order"
echo -e "para_name: $para_name\n"

    if [ "$get_pas" = "yes" ]; then
        SOLVER_FLAGS="--tea_solver=$METHOD_TEA --num_steps=$steps"
        SCHEDULE_FLAGS="--schedule_type=$schedule_type --schedule_rho=7"
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1\
        get_tea_traj.py --dataset_name=$DATASET --batch=$BATCH_SIZE --seeds=$tea_seeds --tea_NFE=$tea_NFE\
        --plug_solver=$METHOD --tea_traj_dir=$tea_traj_dir\
        $SOLVER_FLAGS $SCHEDULE_FLAGS $GUIDANCE_FLAGS
    
        SOLVER_FLAGS="--num_steps=$steps"
        ADDITIONAL_FLAGS="--max_order=$order" 
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1\
        search_by_pca.py --dataset_name=$DATASET --use_xT=$use_xT  --loss_type=$loss_type --plug_solver=$METHOD\
        --epochs=$epochs --early_stop=$early_stop --learning_rate=$learning_rate --PCA_num=$PCA_num\
        --first_time_tau=$first_time_tau  --others_time_tau=$others_time_tau  --para_name=$para_name --tea_traj_dir=$tea_traj_dir\
        $SOLVER_FLAGS $ADDITIONAL_FLAGS $GUIDANCE_FLAGS
    fi

    if [ "$cal_fid" = "yes" ]; then
        SOLVER_FLAGS="--solver=$METHOD --num_steps=$steps"
        SCHEDULE_FLAGS="--schedule_type=$schedule_type --schedule_rho=7"
        ADDITIONAL_FLAGS="--max_order=$order" 
        CUDA_VISIBLE_DEVICES=$GPU_INDEX torchrun --standalone --nproc_per_node=1\
        sample_by_pca.py --dataset_name=$DATASET --outdir=$out_dir  --seeds=$seeds  --batch=$BATCH_SIZE\
        --PCA_num=$PCA_num --get_pas=$get_pas --use_xT=$use_xT --para_name=$para_name\
        $SOLVER_FLAGS $SCHEDULE_FLAGS $ADDITIONAL_FLAGS $GUIDANCE_FLAGS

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
        fid.py calc --images=$out_dir --ref=$ref_path
    fi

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

# ' > log.out 2>&1 &
