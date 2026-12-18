#!/bin/bash
# =============================================================================
# temp_guard.sh — Day2 无人值守温度看门狗（汪汝灵洁）
# 规则：GPU 温度 >= 88℃ 连续 2 次（约 40 秒）→ SIGSTOP 暂停训练进程；
#       降到 <= 80℃ → SIGCONT 自动续跑（进度不丢，tqdm 继续）。
#       队列进程消失（跑完或失败）→ 记一行 "queue finished" 后退出。
# 日志：results/raw_logs/temp_guard_1217.log
# =============================================================================
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
cd "$HERE/../pas-official" || exit 1
LOG="../../results/raw_logs/temp_guard_1217.log"
PATTERN='get_tea_traj|search_by_pca|sample_by_pca|fid\.py'
PAUSE_T=88
RESUME_T=80
INTERVAL=20
HOT_STREAK=2

hot=0
paused=0
beat=0
echo "$(date '+%F %T') guard start (pause>=${PAUSE_T}C, resume<=${RESUME_T}C)" >> "$LOG"

while true; do
    if ! pgrep -f 'day2_wang_queue\.sh' >/dev/null 2>&1 && ! pgrep -f "$PATTERN" >/dev/null 2>&1; then
        echo "$(date '+%F %T') queue finished or stopped, guard exit" >> "$LOG"
        break
    fi

    T=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>/dev/null | head -1 | tr -d ' \r')
    U=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -1 | tr -d ' \r')
    if [ -z "$T" ]; then
        sleep "$INTERVAL"; continue
    fi

    if [ "$T" -ge "$PAUSE_T" ]; then
        hot=$((hot + 1))
    else
        hot=0
    fi

    if [ "$hot" -ge "$HOT_STREAK" ] && [ "$paused" -eq 0 ]; then
        pkill -STOP -f "$PATTERN" 2>/dev/null
        paused=1
        echo "$(date '+%F %T') HOT ${T}C (gpu ${U}%) -> PAUSED" >> "$LOG"
    fi

    if [ "$paused" -eq 1 ] && [ "$T" -le "$RESUME_T" ]; then
        pkill -CONT -f "$PATTERN" 2>/dev/null
        paused=0
        hot=0
        echo "$(date '+%F %T') COOL ${T}C -> RESUMED" >> "$LOG"
    fi

    beat=$((beat + 1))
    if [ $((beat % 15)) -eq 0 ]; then      # 每 ~5 分钟记一次心跳
        echo "$(date '+%F %T') heartbeat temp=${T}C util=${U}% paused=${paused}" >> "$LOG"
    fi

    sleep "$INTERVAL"
done
