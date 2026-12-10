#!/bin/bash
# ============================================================================
# macOS（Apple Silicon）一键安装脚本 —— MLX 版 Whisper
# 与 install-windows.ps1 对应：装好 venv、依赖、ffmpeg 并验证可运行。
#
# 用法：
#   ./install-mac.sh
#
# 模型下载默认走国内镜像（hf-mirror.com），如需直连官方：
#   HF_ENDPOINT=https://huggingface.co ./install-mac.sh
# ============================================================================

set -e
cd "$(dirname "$0")"

step() { echo "==> $1"; }

step "Python 版本"
python3 --version

# 网络模型下载走国内镜像，与 batchWhisper.ps1 的逻辑保持一致
if [ -z "$HF_ENDPOINT" ]; then
    export HF_ENDPOINT="https://hf-mirror.com"
    echo "模型下载: 使用镜像 $HF_ENDPOINT（可用 HF_ENDPOINT 覆盖）"
fi

# 创建/复用虚拟环境（macOS 惯例用 venv，Windows 用 .venv）
if [ ! -x "venv/bin/python" ]; then
    step "创建虚拟环境 venv"
    python3 -m venv venv
fi

step "升级 pip 并换清华源"
venv/bin/python -m pip install --upgrade pip
venv/bin/pip config set global.index-url https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple

step "安装 MLX 依赖（requirements.txt）"
venv/bin/pip install -r requirements.txt

step "检查 ffmpeg"
if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "⚠️  未找到 ffmpeg，请执行: brew install ffmpeg" >&2
else
    ffmpeg -version | head -1
fi

step "验证安装"
venv/bin/python -c "import mlx_whisper, mlx.core; print('mlx_whisper OK, mlx', mlx.core.__version__)"

echo ""
echo "完成。下一步: ./batchWhisper.sh <目录> <语言>   例: ./batchWhisper.sh . ja"
