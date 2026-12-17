#!/usr/bin/env bash
# 一键配置 PAS 复现环境（WSL2 Ubuntu + RTX 4060 8GB）
#
# 用法（在仓库根目录）：
#   bash env/setup_wsl_pas.sh
#
# 预期：磁盘约 8 GB，时间 10~20 分钟（取决于网速）
# 实测：曲慧怡 2026-12-16，torch 2.3.1+cu121，cuda_available=True
#
# 本脚本已经把三个坑处理掉了，原因见下面每一处注释。

set -euo pipefail

CONDA_DIR="$HOME/miniconda3"
ENV_NAME="pas"
HERE="$(cd "$(dirname "$0")" && pwd)"
REQ="$HERE/requirements-pas-py39-cu121.txt"
PYTORCH_INDEX="https://download.pytorch.org/whl/cu121"
TUNA="https://pypi.tuna.tsinghua.edu.cn/simple"

echo "== [1/6] 检查 WSL 里的 GPU =="
if ! command -v nvidia-smi >/dev/null 2>&1; then
  echo "找不到 nvidia-smi：请先在 Windows 装 NVIDIA 驱动，并在 WSL 里执行 wsl --update" >&2
  exit 1
fi
nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader

echo "== [2/6] 检查 Miniconda =="
if [ ! -x "$CONDA_DIR/bin/conda" ]; then
  echo "未检测到 Miniconda，开始安装到 $CONDA_DIR"
  curl -sL --retry 3 -o /tmp/miniconda.sh \
    https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh
  bash /tmp/miniconda.sh -b -p "$CONDA_DIR"
fi
CONDA="$CONDA_DIR/bin/conda"
"$CONDA" --version

echo "== [3/6] 接受 conda 通道条款 =="
# 坑 1：Miniconda 25+ 在非交互模式下必须显式接受 ToS，
# 否则 conda create 直接报 CondaToSNonInteractiveError 退出。
"$CONDA" tos accept --override-channels --channel https://repo.anaconda.com/pkgs/main || true
"$CONDA" tos accept --override-channels --channel https://repo.anaconda.com/pkgs/r || true

echo "== [4/6] 创建环境 $ENV_NAME (Python 3.9) =="
if [ -d "$CONDA_DIR/envs/$ENV_NAME" ]; then
  echo "环境已存在，跳过创建"
else
  "$CONDA" create -n "$ENV_NAME" python=3.9 -y
fi
PIP="$CONDA_DIR/envs/$ENV_NAME/bin/pip"
PY="$CONDA_DIR/envs/$ENV_NAME/bin/python"

echo "== [5/6] 安装依赖 =="
# 坑 2：numpy 必须先钉到 1.26。torch 2.3.1 用 NumPy 1.x 编译，
# 装成 numpy 2.x 后 import torch 会报 "A module that was compiled
# using NumPy 1.x cannot be run in NumPy 2.x"。
"$PIP" install numpy==1.26.4 pillow -i "$TUNA"

# 坑 3：torch 这组大包只走官方索引，不要加 --extra-index-url 清华。
# 清华镜像对大文件限速约 229 kB/s（cudnn 731MB 要 24 分钟）；
# 走官方索引时 nvidia-* 依赖会指向 pypi.nvidia.com，实测 14 MB/s。
"$PIP" install torch==2.3.1 torchvision==0.18.1 --index-url "$PYTORCH_INDEX"

# 其余小包走清华，快
"$PIP" install scipy click psutil requests tqdm imageio imageio-ffmpeg \
  pandas einops lpips pytorch-fid omegaconf -i "$TUNA"

echo "== [6/6] 验证 =="
"$PY" - <<'PYEOF'
import torch, numpy
print("torch          ", torch.__version__)
print("numpy          ", numpy.__version__)
print("cuda_available ", torch.cuda.is_available())
print("cuda_version   ", torch.version.cuda)
print("gpu            ", torch.cuda.get_device_name(0) if torch.cuda.is_available() else "N/A")
print("capability     ", torch.cuda.get_device_capability(0))
a = torch.randn(4096, 4096, device="cuda")
b = a @ a
torch.cuda.synchronize()
print("matmul smoke   ", "ok")
PYEOF

echo
echo "完成。激活环境："
echo "  source $CONDA_DIR/etc/profile.d/conda.sh && conda activate $ENV_NAME"
echo "固定清单在 $REQ"
