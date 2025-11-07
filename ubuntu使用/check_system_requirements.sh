#!/bin/bash

# Ubuntu 系统必备软件检查脚本
# 使用方法: bash check_system_requirements.sh

echo "=========================================="
echo "Ubuntu 系统必备软件检查"
echo "=========================================="
echo ""

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查命令是否存在
check_command() {
    if command -v "$1" &> /dev/null; then
        echo -e "${GREEN}✓${NC} $1 已安装"
        if [ -n "$2" ]; then
            version=$($1 $2 2>&1 | head -1)
            echo "  版本: $version"
        fi
        return 0
    else
        echo -e "${RED}✗${NC} $1 未安装"
        return 1
    fi
}

# 检查包是否安装
check_package() {
    if dpkg -l | grep -q "^ii.*$1"; then
        echo -e "${GREEN}✓${NC} $1 已安装"
        return 0
    else
        echo -e "${RED}✗${NC} $1 未安装"
        return 1
    fi
}

echo "📊 系统信息："
echo "---"
lsb_release -d | sed 's/Description:/  /'
uname -r | sed 's/^/  内核: /'
echo "---"
echo ""

# 1. 基础系统工具
echo "🔧 基础系统工具："
check_command "curl" "--version"
check_command "wget" "--version"
check_command "git" "--version"
check_command "vim" "--version"
check_command "tree" "--version"
check_command "htop" "--version"
check_command "tmux" "-V"
check_command "screen" "--version"
check_command "jq" "--version"
check_command "rsync" "--version"
check_command "ncdu" "--version"
echo ""

# 2. 编译工具
echo "🛠️  编译工具："
check_command "gcc" "--version"
check_command "g++" "--version"
check_command "make" "--version"
check_command "cmake" "--version"
check_command "clang" "--version"
check_package "build-essential"
check_package "autoconf"
check_package "automake"
check_package "libtool"
check_package "pkg-config"
echo ""

# 3. Python 环境
echo "🐍 Python 环境："
check_command "python3" "--version"
check_command "pip3" "--version"
check_package "python3-dev"
check_package "python3-venv"
check_package "libssl-dev"
check_package "libffi-dev"
check_package "libsqlite3-dev"
check_package "libreadline-dev"
echo ""

# 4. Node.js 环境
echo "📦 Node.js 环境："
check_command "node" "--version"
check_command "npm" "--version"
check_command "yarn" "--version"
check_command "pnpm" "--version"
echo ""

# 5. 数据库工具
echo "🗄️  数据库工具："
check_command "sqlite3" "--version"
check_command "mysql" "--version"
check_command "psql" "--version"
echo ""

# 6. 网络工具
echo "🌐 网络工具："
check_command "nmap" "--version"
check_command "netcat" "-h"
check_command "telnet" ""
check_command "traceroute" "--version"
check_command "dig" "-v"
check_package "net-tools"
check_package "openssh-server"
echo ""

# 7. 压缩工具
echo "📦 压缩工具："
check_package "p7zip-full"
check_package "unrar"
check_package "zip"
check_package "unzip"
check_package "bzip2"
check_package "xz-utils"
echo ""

# 8. 媒体工具
echo "🎬 媒体工具："
check_command "vlc" "--version"
check_command "ffmpeg" "-version"
check_command "convert" "--version"
echo ""

# 9. VMware 工具
echo "💻 VMware 工具："
check_package "open-vm-tools"
check_package "open-vm-tools-desktop"
echo ""

# 10. 优化工具
echo "⚡ 优化工具："
check_package "preload"
check_package "zram-config"
check_package "bleachbit"
echo ""

echo "=========================================="
echo "检查完成！"
echo "=========================================="
echo ""
echo "💡 提示："
echo "   运行优化脚本安装缺失的软件："
echo "   sudo bash optimize_ubuntu_vm.sh"
echo ""

