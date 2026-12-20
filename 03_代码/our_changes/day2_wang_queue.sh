#!/bin/bash
# =============================================================================
# day2_wang_queue.sh — 汪汝灵洁 Day 2 串行实验队列（E2b → E7 → E8）
# 用法：bash 03_代码/our_changes/day2_wang_queue.sh
# 每个实验一个原始日志，落在 results/raw_logs/<名字>.log；前一个失败就停（不污染后面的结果）。
# =============================================================================
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
cd "$HERE/../pas-official" || { echo "ERROR: cannot cd pas-official"; exit 1; }
LOG="../../results/raw_logs"
mkdir -p "$LOG"
export PYTHONUNBUFFERED=1

run() {
    local name="$1"; shift
    echo "=== START $name $(date '+%F %T') ==="
    "$@" 2>&1 | tee -a "$LOG/$name.log"
    local rc=${PIPESTATUS[0]}
    echo "=== END   $name rc=$rc $(date '+%F %T') ==="
    if [ "$rc" -ne 0 ]; then
        echo ">>> $name 失败（rc=$rc），队列中止" >&2
        exit "$rc"
    fi
}

# E2b：DDIM + PAS，50k，第二组采样 seeds（50000-99999），与 E1/E2 的 0-49999 完全不重叠
# 注意：RUN_STAGE 必须是 pas，用 both 会先白跑一遍 50k baseline
run E2b_wang_pas_50k_seed2 \
    env RUN_STAGE=pas SEEDS=50000-99999 OUT_TAG=e2b bash "$HERE/run_cifar10_wang.sh"

# E7：iPNDM baseline（无 PAS），NFE=10，50k，seeds 0-49999
run E7_wang_ipndm_baseline_50k \
    env RUN_STAGE=baseline SOLVER=ipndm ORDER=3 OUT_TAG=e7 bash "$HERE/run_cifar10_wang.sh"

# E8：iPNDM + PAS，NFE=10，50k，seeds 0-49999
run E8_wang_ipndm_pas_50k \
    env RUN_STAGE=pas SOLVER=ipndm ORDER=3 OUT_TAG=e8 bash "$HERE/run_cifar10_wang.sh"

echo "=== 队列全部完成 $(date '+%F %T') ==="
