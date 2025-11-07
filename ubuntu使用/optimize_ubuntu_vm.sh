#!/bin/bash

# Ubuntu 22.04 VMware 虚拟机优化脚本
# 使用方法: sudo bash optimize_ubuntu_vm.sh

set -e

echo "=========================================="
echo "Ubuntu 22.04 VMware 虚拟机优化脚本"
echo "=========================================="
echo ""

# 检查是否以 root 权限运行
if [ "$EUID" -ne 0 ]; then 
    echo "❌ 请使用 sudo 运行此脚本"
    exit 1
fi

echo "📊 当前系统状态："
echo "---"
free -h
echo "---"
df -h /
echo ""

# 1. 优化 Swappiness（虚拟机建议值 10-20）
echo "🔧 [1/14] 优化 Swappiness 设置..."
current_swappiness=$(cat /proc/sys/vm/swappiness)
echo "   当前 swappiness: $current_swappiness"
echo "   设置为: 10（减少 swap 使用，提升性能）"
sysctl vm.swappiness=10
if ! grep -q "vm.swappiness" /etc/sysctl.conf; then
    echo "vm.swappiness=10" >> /etc/sysctl.conf
else
    sed -i 's/^vm.swappiness.*/vm.swappiness=10/' /etc/sysctl.conf
fi
echo "   ✅ 完成"
echo ""

# 2. 禁用不必要的服务（虚拟机通常不需要）
echo "🚫 [2/14] 禁用不必要的服务..."
services_to_disable=(
    "bluetooth.service"           # 蓝牙（虚拟机不需要）
    "ModemManager.service"        # 调制解调器管理
    "cups-browsed.service"        # 打印机浏览（如果不需要打印）
    "avahi-daemon.service"        # 网络服务发现（通常不需要）
)

for service in "${services_to_disable[@]}"; do
    if systemctl is-enabled "$service" &>/dev/null; then
        echo "   禁用: $service"
        systemctl disable "$service" --now 2>/dev/null || true
    fi
done
echo "   ✅ 完成"
echo ""

# 3. 清理系统
echo "🧹 [3/14] 清理系统..."
echo "   清理 APT 缓存..."
apt-get clean
apt-get autoclean
apt-get autoremove -y

echo "   清理日志文件..."
journalctl --vacuum-time=7d

echo "   清理缩略图缓存..."
rm -rf /home/*/.cache/thumbnails/* 2>/dev/null || true

echo "   ✅ 完成"
echo ""

# 4. 优化系统参数
echo "⚙️  [4/14] 优化系统参数..."

# 减少 inotify watches（如果不需要大量文件监控）
if ! grep -q "fs.inotify.max_user_watches" /etc/sysctl.conf; then
    echo "fs.inotify.max_user_watches=524288" >> /etc/sysctl.conf
fi

# 优化文件系统缓存
if ! grep -q "vm.vfs_cache_pressure" /etc/sysctl.conf; then
    echo "vm.vfs_cache_pressure=50" >> /etc/sysctl.conf
fi

# 优化脏页回写
if ! grep -q "vm.dirty_ratio" /etc/sysctl.conf; then
    echo "vm.dirty_ratio=10" >> /etc/sysctl.conf
    echo "vm.dirty_background_ratio=5" >> /etc/sysctl.conf
fi

# 优化脏页回写频率（虚拟机优化）
if ! grep -q "vm.dirty_writeback_centisecs" /etc/sysctl.conf; then
    echo "vm.dirty_writeback_centisecs=1500" >> /etc/sysctl.conf
fi

sysctl -p
echo "   ✅ 完成"
echo ""

# 5. 禁用不必要的启动应用
echo "🚀 [5/14] 优化启动项..."
if [ -d /etc/xdg/autostart ]; then
    # 禁用一些常见的不必要启动项
    autostart_disable=(
        "gnome-software-service.desktop"
        "update-notifier.desktop"
        "tracker-miner-fs.desktop"
        "tracker-miner-rss.desktop"
    )
    
    for app in "${autostart_disable[@]}"; do
        if [ -f "/etc/xdg/autostart/$app" ]; then
            echo "   禁用启动项: $app"
            echo "Hidden=true" >> "/etc/xdg/autostart/$app"
        fi
    done
fi
echo "   ✅ 完成"
echo ""

# 6. 优化 GRUB 启动速度
echo "⏱️  [6/14] 优化 GRUB 启动..."
if [ -f /etc/default/grub ]; then
    sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=2/' /etc/default/grub
    update-grub
    echo "   ✅ GRUB 超时设置为 2 秒"
fi
echo ""

# 7. 禁用不必要的内核模块
echo "🔌 [7/14] 优化内核模块..."
modules_to_blacklist=(
    "pcspkr"    # PC 扬声器
    "bluetooth" # 蓝牙
)

for module in "${modules_to_blacklist[@]}"; do
    if ! grep -q "blacklist $module" /etc/modprobe.d/blacklist.conf 2>/dev/null; then
        echo "blacklist $module" >> /etc/modprobe.d/blacklist.conf
        echo "   黑名单: $module"
    fi
done
echo "   ✅ 完成"
echo ""

# 8. 卸载不必要的软件
echo "🗑️  [8/14] 卸载不必要的软件..."

# 游戏类软件（虚拟机通常不需要）
games_to_remove=(
    "aisleriot"           # 纸牌游戏
    "gnome-mahjongg"      # 麻将
    "gnome-mines"         # 扫雷
    "gnome-sudoku"        # 数独
)

# 其他可选卸载的软件（根据需要调整）
optional_remove=(
    "thunderbird"         # 邮件客户端（如果不用）
    "rhythmbox"          # 音乐播放器（可用其他替代）
    "cheese"             # 摄像头应用（虚拟机通常不需要）
    "totem"              # 视频播放器（可用 VLC 替代）
)

echo "   卸载游戏软件..."
for game in "${games_to_remove[@]}"; do
    if dpkg -l | grep -q "^ii.*$game"; then
        echo "   - 卸载: $game"
        apt-get remove -y "$game" 2>/dev/null || true
    fi
done

echo "   卸载其他不必要软件..."
for app in "${optional_remove[@]}"; do
    if dpkg -l | grep -q "^ii.*$app"; then
        echo "   - 卸载: $app"
        apt-get remove -y "$app" 2>/dev/null || true
    fi
done

# 清理残留
apt-get autoremove -y
echo "   ✅ 完成"
echo ""

# 9. 卸载不必要的输入法（保留 fcitx）
echo "⌨️  [9/14] 优化输入法配置..."

# 检查 fcitx 是否已安装
if dpkg -l | grep -q "^ii.*fcitx"; then
    echo "   ✓ 检测到 fcitx 已安装"
    fcitx_installed=true
else
    echo "   ⚠️  未检测到 fcitx"
    fcitx_installed=false
fi

# 卸载 IBus 及相关组件（如果使用 fcitx）
if [ "$fcitx_installed" = true ]; then
    echo "   卸载 IBus 输入法框架..."
    ibus_packages=(
        "ibus"
        "ibus-gtk"
        "ibus-gtk3"
        "ibus-gtk4"
        "ibus-table"
        "ibus-pinyin"
        "ibus-libpinyin"
        "ibus-rime"
        "ibus-sunpinyin"
        "ibus-chewing"
        "ibus-hangul"
        "ibus-anthy"
        "ibus-mozc"
    )

    for pkg in "${ibus_packages[@]}"; do
        if dpkg -l | grep -q "^ii.*$pkg"; then
            echo "   - 卸载: $pkg"
            apt-get remove -y "$pkg" 2>/dev/null || true
        fi
    done

    # 清理残留配置
    apt-get autoremove -y
    echo "   ✅ IBus 已卸载"
else
    echo "   ℹ️  保留 IBus（fcitx 未安装）"
    echo "   💡 提示: 如需使用 fcitx，请手动安装："
    echo "      sudo apt install fcitx fcitx-pinyin fcitx-googlepinyin fcitx-sunpinyin"
fi

echo "   ✅ 完成"
echo ""

# 10. 安装必备软件
echo "📥 [10/14] 安装必备软件..."

# 更新软件源
echo "   更新软件源..."
apt-get update

# VMware 工具（优先安装）
echo "   安装 VMware 优化工具..."
if ! dpkg -l | grep -q "^ii.*open-vm-tools"; then
    apt-get install -y open-vm-tools open-vm-tools-desktop
    echo "   ✅ open-vm-tools 已安装"
else
    echo "   ✓ open-vm-tools 已安装"
fi

# 系统工具
echo "   安装系统工具..."
apt-get install -y \
    htop \
    iotop \
    neofetch \
    curl \
    wget \
    git \
    vim \
    tree \
    net-tools \
    openssh-server \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release \
    tmux \
    screen \
    jq \
    rsync \
    ncdu \
    duf

# 压缩工具
echo "   安装压缩工具..."
apt-get install -y \
    p7zip-full \
    p7zip-rar \
    unrar \
    zip \
    unzip \
    rar \
    bzip2 \
    xz-utils

# 开发工具基础
echo "   安装开发工具基础..."
apt-get install -y \
    build-essential \
    gdb \
    cmake \
    make \
    autoconf \
    automake \
    libtool \
    pkg-config \
    clang \
    lldb

# Python 开发环境
echo "   安装 Python 开发环境..."
apt-get install -y \
    python3 \
    python3-pip \
    python3-dev \
    python3-venv \
    python3-setuptools \
    python3-wheel \
    libssl-dev \
    libffi-dev \
    libsqlite3-dev \
    libreadline-dev \
    libbz2-dev \
    libncurses5-dev \
    libgdbm-dev \
    liblzma-dev \
    tk-dev \
    uuid-dev

# Node.js 和 npm（已安装最新版）
if ! command -v node &> /dev/null; then
    echo "   安装 Node.js 和 npm..."
    curl -fsSL https://deb.nodesource.com/setup_lts.x | bash -
    apt-get install -y nodejs
    echo "   ✅ Node.js $(node --version) 和 npm $(npm --version) 已安装"
else
    echo "   ✓ Node.js $(node --version) 和 npm $(npm --version) 已安装"
fi

# 数据库客户端工具
echo "   安装数据库工具..."
apt-get install -y \
    sqlite3 \
    mysql-client \
    postgresql-client

# 网络工具
echo "   安装网络工具..."
apt-get install -y \
    nmap \
    netcat \
    telnet \
    traceroute \
    whois \
    dnsutils \
    iputils-ping

# 媒体工具
echo "   安装媒体工具..."
apt-get install -y \
    vlc \
    ffmpeg \
    imagemagick

# 系统优化工具
echo "   安装系统优化工具..."
apt-get install -y \
    bleachbit \
    dconf-editor

# ZRAM（压缩内存交换，提升虚拟机性能）
echo "   安装 ZRAM 优化工具..."
if ! dpkg -l | grep -q "^ii.*zram-config"; then
    apt-get install -y zram-config
    echo "   ✅ ZRAM 已安装（重启后生效）"
else
    echo "   ✓ ZRAM 已安装"
fi

# 安装常用 Python 包
echo "   安装常用 Python 包..."
pip3 install --upgrade pip
pip3 install \
    virtualenv \
    pipenv \
    requests \
    numpy \
    pandas \
    matplotlib \
    jupyter

# 安装常用 npm 全局包
echo "   安装常用 npm 全局包..."
npm install -g \
    yarn \
    pnpm \
    typescript \
    ts-node \
    nodemon \
    pm2 \
    http-server

echo "   ✅ 完成"
echo ""

# 11. 安装 Google Chrome 最新版
echo "🌐 [11/14] 安装 Google Chrome 最新版..."

if command -v google-chrome &> /dev/null; then
    echo "   Chrome 已安装，版本: $(google-chrome --version)"
else
    echo "   下载 Chrome 安装包..."
    cd /tmp
    wget -q https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb

    echo "   安装 Chrome..."
    apt-get install -y ./google-chrome-stable_current_amd64.deb

    echo "   清理安装包..."
    rm -f google-chrome-stable_current_amd64.deb

    echo "   ✅ Chrome 安装完成: $(google-chrome --version)"
fi
echo ""

# 12. 安装 Preload（提升应用启动速度）
echo "⚡ [12/14] 安装 Preload（提升性能）..."
if ! dpkg -l | grep -q "^ii.*preload"; then
    apt-get install -y preload
    systemctl enable preload
    systemctl start preload
    echo "   ✅ Preload 已安装并启动"
else
    echo "   Preload 已安装"
fi
echo ""

# 13. 启用 SSD 优化（fstrim）
echo "💾 [13/14] 启用 SSD 优化..."
if systemctl list-unit-files | grep -q "fstrim.timer"; then
    systemctl enable fstrim.timer
    systemctl start fstrim.timer
    echo "   ✅ fstrim 定时任务已启用（每周自动优化 SSD）"
else
    echo "   ℹ️  fstrim 不可用"
fi
echo ""

# 14. 优化 Snap（如果使用）
echo "📦 [14/14] 优化 Snap 包管理..."
if command -v snap &> /dev/null; then
    echo "   清理旧版本 Snap 包..."
    snap list --all | awk '/disabled/{print $1, $3}' | while read snapname revision; do
        snap remove "$snapname" --revision="$revision" 2>/dev/null || true
    done
    echo "   ✅ 完成"
else
    echo "   系统未安装 Snap"
fi
echo ""



echo "=========================================="
echo "✅ 优化完成！"
echo "=========================================="
echo ""
echo "📋 优化摘要："
echo "   ✓ Swappiness 设置为 10（减少 swap 使用）"
echo "   ✓ 禁用了不必要的服务（蓝牙、打印机等）"
echo "   ✓ 清理了系统缓存和日志"
echo "   ✓ 优化了系统参数（I/O、缓存等）"
echo "   ✓ 优化了启动项"
echo "   ✓ GRUB 启动时间减少到 2 秒"
echo "   ✓ 禁用了不必要的内核模块"
echo "   ✓ 卸载了游戏和不必要的软件"
echo "   ✓ 优化了输入法配置（卸载 IBus，保留 fcitx）"
echo "   ✓ 安装了 VMware 优化工具（open-vm-tools）"
echo "   ✓ 安装了必备系统工具"
echo "   ✓ 安装了完整的开发环境"
echo "   ✓ 安装了 Google Chrome 最新版"
echo "   ✓ 安装了 Preload 性能优化"
echo "   ✓ 安装了 ZRAM 内存压缩优化"
echo "   ✓ 启用了 SSD 优化（fstrim）"
echo "   ✓ 优化了 Snap 包管理"
echo ""
echo "📦 已安装的软件："
echo ""
echo "   🔧 系统工具:"
echo "      • VMware: open-vm-tools, open-vm-tools-desktop"
echo "      • 监控: htop, iotop, neofetch, ncdu, duf"
echo "      • 终端: tmux, screen"
echo "      • 版本控制: git"
echo "      • 编辑器: vim"
echo "      • 网络: curl, wget, nmap, netcat, telnet"
echo "      • 其他: tree, jq, rsync"
echo ""
echo "   📦 压缩工具:"
echo "      • 7zip, rar, unrar, zip, unzip, bzip2, xz-utils"
echo ""
echo "   💻 开发环境:"
echo "      • C/C++: gcc $(gcc --version | head -1 | awk '{print $4}'), g++, clang, gdb, lldb"
echo "      • 构建工具: make, cmake, autoconf, automake"
echo "      • Python: $(python3 --version | awk '{print $2}'), pip3, virtualenv, pipenv"
echo "      • Python 库: requests, numpy, pandas, matplotlib, jupyter"
echo "      • Node.js: $(node --version), npm $(npm --version)"
echo "      • npm 工具: yarn, pnpm, typescript, nodemon, pm2"
echo "      • 数据库: sqlite3, mysql-client, postgresql-client"
echo ""
echo "   🎬 媒体工具:"
echo "      • VLC, FFmpeg, ImageMagick"
echo ""
echo "   🌐 浏览器:"
echo "      • Google Chrome (最新版)"
echo ""
echo "   ⚡ 优化工具:"
echo "      • Preload, BleachBit, ZRAM, dconf-editor"
echo ""
echo "⚠️  建议重启系统以应用所有更改："
echo "   sudo reboot"
echo ""
echo "💡 常用命令："
echo "   • neofetch          - 查看系统信息"
echo "   • htop              - 查看 CPU/内存使用"
echo "   • iotop             - 查看磁盘 I/O"
echo "   • ncdu              - 磁盘空间分析"
echo "   • duf               - 磁盘使用情况（美化版）"
echo "   • google-chrome     - 启动 Chrome 浏览器"
echo "   • bleachbit         - 深度清理系统"
echo "   • tmux              - 终端复用器"
echo ""
echo "� 开发环境验证："
echo "   • gcc --version     - 查看 GCC 版本"
echo "   • python3 --version - 查看 Python 版本"
echo "   • node --version    - 查看 Node.js 版本"
echo "   • npm --version     - 查看 npm 版本"
echo "   • git --version     - 查看 Git 版本"
echo ""
echo "�📌 输入法说明："
echo "   • 如果使用 fcitx，IBus 已被卸载"
echo "   • 如需安装 fcitx: sudo apt install fcitx fcitx-pinyin"
echo "   • 搜狗拼音需要 fcitx 框架支持"
echo ""
echo "🐍 Python 虚拟环境："
echo "   • 创建虚拟环境: python3 -m venv myenv"
echo "   • 激活虚拟环境: source myenv/bin/activate"
echo "   • 或使用 pipenv: pipenv install"
echo ""
echo "📦 Node.js 包管理："
echo "   • npm install <package>  - 使用 npm"
echo "   • yarn add <package>     - 使用 yarn"
echo "   • pnpm add <package>     - 使用 pnpm"
echo ""

