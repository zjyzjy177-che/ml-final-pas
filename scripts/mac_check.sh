#!/bin/bash
# Mac M4 小规模复核（E12）：1k 张，DDIM baseline，NFE=10，CPU（安全）
# 说明：
#   1) 先 clone 官方代码到 03_代码/pas-official/（被 .gitignore 忽略）
#   2) 官方 sample_by_pca.py 默认 device=torch.device('cuda')，这里生成一份改成 CPU 的副本，
#      不改官方原文件；CPU 上跑 1k 张 32x32 图，预计十几分钟到半小时。
#   3) 需要 03_代码/our_changes/solvers.py（已在仓库里）解决上游缺 solvers.py 的 import。
#
# 用法（仓库根目录）：
#   bash scripts/mac_check.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OFFICIAL="$ROOT/03_代码/pas-official"
PATCHED_DIR="$ROOT/03_代码/mac_check"
PATCHED="$PATCHED_DIR/sample_by_pca_mac.py"

if [ ! -d "$OFFICIAL" ]; then
  echo "找不到 $OFFICIAL"
  echo "先执行：git clone https://github.com/onefly123/PAS.git \"$OFFICIAL\""
  exit 1
fi
if [ ! -f "$ROOT/03_代码/our_changes/solvers.py" ]; then
  echo "找不到 03_代码/our_changes/solvers.py"
  exit 1
fi

mkdir -p "$PATCHED_DIR"
python3 - "$OFFICIAL/sample_by_pca.py" "$PATCHED" <<'PY'
import sys
src, dst = sys.argv[1], sys.argv[2]
s = open(src, encoding="utf-8").read()
s = s.replace("device=torch.device('cuda')", "device=torch.device('cpu')")
open(dst, "w", encoding="utf-8").write(s)
PY

cd "$OFFICIAL"
export PYTORCH_ENABLE_MPS_FALLBACK=1
export PYTHONPATH="$ROOT/03_代码/our_changes:${PYTHONPATH:-}"

python3 "$PATCHED" \
  --dataset_name=cifar10 \
  --outdir="$OFFICIAL/out/cifar10/mac-1k-nfe10" \
  --seeds=0-999 --batch=8 --PCA_num=4 \
  --get_pas=no --use_xT=yes \
  --para_name=mac-1k-nfe10 \
  --solver=euler --num_steps=11 \
  --schedule_type=polynomial --schedule_rho=7 --max_order=3

echo "[mac_check] done: $OFFICIAL/out/cifar10/mac-1k-nfe10"
echo "[mac_check] 注意：这是 E12 小规模跨硬件复核，1k 张，不替代 4060 的 50k 主结果"
