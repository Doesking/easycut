#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# EasyCut 易剪辑 - 一键启动脚本 (macOS)
# 双击此文件即可启动 EasyCut 服务，无需打开终端/输入命令。
# 特性: venv 已存在则跳过重建 · FFmpeg 平台化指引 · 依赖已装则跳过安装
# ═══════════════════════════════════════════════════════════════

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的消息
print_info() {
    echo -e "${BLUE}[EasyCut]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[EasyCut]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[EasyCut]${NC} $1"
}

print_error() {
    echo -e "${RED}[EasyCut]${NC} $1"
}

# 清屏并显示欢迎信息
clear
echo "╔════════════════════════════════════════════════════════════╗"
echo "║           🎬 EasyCut 易剪辑 v2.9 启动器                   ║"
echo "║         AI 智能视频剪辑 · 一键启动 · 即开即用             ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# ── Homebrew 的 FFmpeg 常装在 /opt/homebrew/bin (Apple Silicon)，不在默认 PATH ──
# web_server / core 直接调用 `ffmpeg`/`ffprobe`，必须把它加进 PATH，否则渲染会失败。
if [ -d "/opt/homebrew/bin" ]; then
    export PATH="/opt/homebrew/bin:$PATH"
fi
# Intel Mac 的 Homebrew 装在 /usr/local/bin（通常已在 PATH，这里兜底）
if [ -d "/usr/local/bin" ]; then
    case ":$PATH:" in
        *":/usr/local/bin:"*) ;;
        *) export PATH="/usr/local/bin:$PATH" ;;
    esac
fi

# 检查 Python 版本
print_info "检查 Python 环境..."
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
    PYTHON_CMD="python3"
elif command -v python &> /dev/null; then
    PYTHON_VERSION=$(python --version 2>&1 | awk '{print $2}')
    PYTHON_CMD="python"
else
    print_error "未找到 Python！请先安装 Python 3.9+"
    print_info "下载地址: https://www.python.org/downloads/"
    read -p "按回车键退出..."
    exit 1
fi

# 检查 Python 版本是否满足要求
PYTHON_MAJOR=$(echo $PYTHON_VERSION | cut -d. -f1)
PYTHON_MINOR=$(echo $PYTHON_VERSION | cut -d. -f2)
if [ "$PYTHON_MAJOR" -lt 3 ] || ([ "$PYTHON_MAJOR" -eq 3 ] && [ "$PYTHON_MINOR" -lt 9 ]); then
    print_error "Python 版本过低: $PYTHON_VERSION"
    print_info "EasyCut 需要 Python 3.9+，请升级 Python"
    read -p "按回车键退出..."
    exit 1
fi
print_success "Python $PYTHON_VERSION ✓"

# ── FFmpeg：先确认 PATH 里有，没有就给出平台化安装指引 ──
print_info "检查 FFmpeg 环境..."
if command -v ffmpeg &> /dev/null; then
    FFMPEG_VERSION=$(ffmpeg -version 2>&1 | head -1 | awk '{print $3}')
    print_success "FFmpeg $FFMPEG_VERSION ✓"
else
    # PATH 找不到，再试 Homebrew 常见路径
    if [ -x "/opt/homebrew/bin/ffmpeg" ]; then
        export PATH="/opt/homebrew/bin:$PATH"
        FFMPEG_VERSION=$(ffmpeg -version 2>&1 | head -1 | awk '{print $3}')
        print_success "FFmpeg $FFMPEG_VERSION ✓ (Homebrew 路径)"
    else
        print_warning "未找到 FFmpeg，视频处理功能将受限"
        print_info "安装方法（任选其一）:"
        print_info "  1) Homebrew:  brew install ffmpeg"
        print_info "  2) 官方下载:  https://ffmpeg.org/download.html"
        print_info "     (macOS 也可用静态版: https://evermeet.cx/ffmpeg/)"
        print_info "安装后请重新双击本脚本。"
    fi
fi

# ── 虚拟环境：已存在且可用则跳过重建，否则才创建 ──
VENV_DIR="$SCRIPT_DIR/venv"
PYTHON_BIN="$VENV_DIR/bin/python"

venv_usable() {
    # venv/bin/python 存在且能跑 --version 才算可用
    [ -x "$PYTHON_BIN" ] && "$PYTHON_BIN" --version >/dev/null 2>&1
}

if venv_usable; then
    print_success "虚拟环境已存在，跳过创建 ✓"
elif [ -d "$VENV_DIR" ]; then
    # 目录在但 python 不可用（损坏/不完整）——删掉重建一次，而不是每次报错
    print_warning "检测到不完整的虚拟环境，正在重建..."
    rm -rf "$VENV_DIR"
    print_info "正在创建虚拟环境..."
    "$PYTHON_CMD" -m venv "$VENV_DIR"
    if ! venv_usable; then
        print_error "创建虚拟环境失败！"
        print_info "请尝试手动执行: $PYTHON_CMD -m venv \"$VENV_DIR\""
        read -p "按回车键退出..."
        exit 1
    fi
    print_success "虚拟环境创建成功 ✓"
else
    print_info "首次运行，正在创建虚拟环境..."
    "$PYTHON_CMD" -m venv "$VENV_DIR"
    if ! venv_usable; then
        print_error "创建虚拟环境失败！"
        print_info "请尝试手动执行: $PYTHON_CMD -m venv \"$VENV_DIR\""
        read -p "按回车键退出..."
        exit 1
    fi
    print_success "虚拟环境创建成功 ✓"
fi

# 激活虚拟环境（让 `python`/`pip` 指到 venv；后续依赖与启动统一用 $PYTHON_BIN）
source "$VENV_DIR/bin/activate"

# ── 依赖：已装齐则跳过 pip install，实现快速二次启动 ──
print_info "检查依赖包..."
REQUIREMENTS_FILE="$SCRIPT_DIR/requirements.txt"
if [ -f "$REQUIREMENTS_FILE" ]; then
    if "$PYTHON_BIN" -c "import fastapi, uvicorn, cv2, yaml, PIL, pymediainfo" &> /dev/null; then
        print_success "依赖包已就绪，跳过安装 ✓"
    else
        print_info "正在安装依赖（首次运行需要下载，请稍候）..."
        if ! "$PYTHON_BIN" -m pip install -r "$REQUIREMENTS_FILE" --quiet --disable-pip-version-check; then
            print_warning "默认源安装失败，尝试阿里云镜像..."
            if ! "$PYTHON_BIN" -m pip install -r "$REQUIREMENTS_FILE" --quiet --index-url https://mirrors.aliyun.com/pypi/simple/; then
                print_error "依赖安装失败！"
                print_info "请手动执行以下命令后重试:"
                print_info "  $PYTHON_BIN -m pip install -r \"$REQUIREMENTS_FILE\""
                print_info "若网络受限，可改用镜像源:"
                print_info "  $PYTHON_BIN -m pip install -r \"$REQUIREMENTS_FILE\" --index-url https://mirrors.aliyun.com/pypi/simple/"
                read -p "按回车键退出..."
                exit 1
            fi
        fi
        print_success "依赖安装完成 ✓"
    fi
fi

# 创建必要的目录
print_info "检查目录结构..."
for dir in "uploads" "output" "assets/music" "uploads/covers" "uploads/logos" "uploads/luts"; do
    mkdir -p "$SCRIPT_DIR/$dir"
done
print_success "目录结构就绪 ✓"

# 检查端口是否被占用
PORT=9090
if command -v lsof &> /dev/null; then
    if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
        print_warning "端口 $PORT 已被占用，尝试使用其他端口..."
        PORT=9091
        if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
            PORT=9092
        fi
    fi
fi

# 更新服务端口
# 注意：以前这里用 `sed -i '' "s/port=[0-9]*/port=$PORT/g" web_server.py` 就地改写源码，
# 会把默认端口 9090 硬编码改到源文件里，直接污染 git 工作区、破坏版本库。
# 现在改为通过命令行参数 --port 传入，web_server.py 内部用 argparse 接住，源码零污染。
print_info "配置服务端口: $PORT"

# 启动服务器
print_info "正在启动 EasyCut 服务..."
echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║  🌐 服务地址: http://127.0.0.1:$PORT                      ║"
echo "║  📱 支持浏览器: Chrome / Safari / Firefox                  ║"
echo "║  ⏹️  停止服务: 关闭此终端窗口                              ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# 延迟打开浏览器
(sleep 3 && open "http://127.0.0.1:$PORT") &

# 启动 FastAPI 服务器（用 venv 里的 python，避免依赖装错环境）
"$PYTHON_BIN" web_server.py --port "$PORT"

# 如果服务器退出，显示提示
echo ""
print_info "EasyCut 服务已停止"
read -p "按回车键退出..."
