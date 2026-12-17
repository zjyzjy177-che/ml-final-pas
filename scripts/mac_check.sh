#!/bin/bash
# Mac M4 小规模复核（E12）：1k 张，DDIM baseline，NFE=10
# 说明：
#   - 官方 sample_by_pca.py 默认 device=cuda，且 torch_utils/distributed.py 用 nccl；
#     本脚本生成/修改的副本只用于 Mac 本地（03_代码/pas-official 已被 .gitignore 忽略）。
#   - 需要 checkpoint：03_代码/pas-official/src/cifar10/edm-cifar10-32x32-uncond-vp.pkl（约 223MB）。
#     直接从 NVIDIA 下载很慢（实测 30–70 KB/s）；建议让游政航把他机器上的 checkpoint 传过来。
#   - 1k 张 MPS/CPU 预计 20–60 分钟；不替代 4060 的 50k 主结果。
#
# 用法（仓库根目录）：
#   bash scripts/mac_check.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OFFICIAL="$ROOT/03_代码/pas-official"
PATCHED_DIR="$ROOT/03_代码/mac_check"
PATCHED="$PATCHED_DIR/sample_by_pca_mac.py"
CKPT="$OFFICIAL/src/cifar10/edm-cifar10-32x32-uncond-vp.pkl"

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
s = s.replace(
    "device=torch.device('cuda')",
    "device=torch.device('mps' if torch.backends.mps.is_available() else 'cpu')",
)
open(dst, "w", encoding="utf-8").write(s)
PY

# 让 distributed.py 在 Mac 上用 gloo，并避免 torch.cuda.set_device
python3 - "$OFFICIAL/torch_utils/distributed.py" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding="utf-8").read()
s = s.replace("backend = 'gloo' if os.name == 'nt' else 'nccl'", "backend = 'gloo'")
if "if torch.cuda.is_available():" not in s:
    s = s.replace(
        "    torch.cuda.set_device(int(os.environ.get('LOCAL_RANK', '0')))",
        "    if torch.cuda.is_available():\n        torch.cuda.set_device(int(os.environ.get('LOCAL_RANK', '0')))",
    )
open(p, "w", encoding="utf-8").write(s)
PY

SIZE=$(python3 - "$CKPT" <<'PY'
import os, sys
p = sys.argv[1]
print(os.path.getsize(p) if os.path.exists(p) else 0)
PY
)
if [ "$SIZE" -lt 200000000 ]; then
  echo "checkpoint 不完整：$CKPT（当前 ${SIZE} bytes，需要约 223,173,327 bytes）"
  echo "请让游政航把 edm-cifar10-32x32-uncond-vp.pkl 传过来放到上面路径，再重跑本脚本。"
  echo "直接下载很慢：https://nvlabs-fi-cdn.nvidia.com/edm/pretrained/edm-cifar10-32x32-uncond-vp.pkl"
  exit 1
fi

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
