#!/bin/bash

# 安装缺失的系统工具和驱动
# 使用方法: sudo bash install_missing_tools.sh

set -e

echo "=========================================="
echo "安装缺失的系统工具和驱动"
echo "=========================================="
echo ""

# 检查是否以 root 权限运行
if [ "$EUID" -ne 0 ]; then 
    echo "❌ 请使用 sudo 运行此脚本"
    exit 1
fi

echo "📥 更新软件源..."
apt-get update

echo ""
echo "🔧 [1/5] 安装系统诊断工具..."
apt-get install -y \
    mesa-utils \
    inxi \
    hardinfo \
    lm-sensors \
    cpufrequtils \
    powertop \
    iotop \
    sysstat

echo ""
echo "🎨 [2/5] 优化图形驱动..."

# 确保 VMware 图形驱动完整
apt-get install -y \
    xserver-xorg-video-vmware \
    libgl1-mesa-dri \
    libgl1-mesa-glx \
    mesa-vulkan-drivers

echo ""
echo "🌐 [3/5] 安装网络诊断工具..."
apt-get install -y \
    net-tools \
    nmap \
    traceroute \
    whois \
    dnsutils \
    iftop \
    nethogs \
    mtr

echo ""
echo "📦 [4/5] 安装压缩和文件工具..."
apt-get install -y \
    p7zip-full \
    p7zip-rar \
    unrar \
    zip \
    unzip \
    rar \
    bzip2 \
    xz-utils \
    ncdu \
    duf

echo ""
echo "⚡ [5/5] 禁用不必要的服务..."

# 禁用 CUPS (打印服务)
if systemctl is-enabled --quiet cups 2>/dev/null; then
    echo "  禁用 CUPS 打印服务..."
    systemctl disable cups --now 2>/dev/null || true
    systemctl disable cups-browsed --now 2>/dev/null || true
fi

echo ""
echo "🔍 运行系统传感器检测..."
sensors-detect --auto 2>/dev/null || true

echo ""
echo "=========================================="
echo "✅ 安装完成！"
echo "=========================================="
echo ""
echo "📋 已安装的工具："
echo "   • mesa-utils - OpenGL 信息查看 (glxinfo, glxgears)"
echo "   • inxi - 系统信息工具"
echo "   • hardinfo - 硬件信息查看器 (GUI)"
echo "   • lm-sensors - 硬件传感器监控"
echo "   • cpufrequtils - CPU 频率管理"
echo "   • powertop - 电源管理分析"
echo "   • iotop - I/O 监控"
echo "   • sysstat - 系统性能统计"
echo "   • 网络工具: nmap, traceroute, iftop, nethogs, mtr"
echo "   • 压缩工具: 7zip, rar, unrar, zip, unzip"
echo "   • 磁盘工具: ncdu, duf"
echo ""
echo "💡 常用命令："
echo "   • glxinfo | grep OpenGL  - 查看 OpenGL 信息"
echo "   • inxi -Fxz              - 查看完整系统信息"
echo "   • hardinfo               - 打开硬件信息查看器"
echo "   • sensors                - 查看硬件传感器数据"
echo "   • iotop                  - 查看 I/O 使用情况"
echo "   • iftop                  - 查看网络流量"
echo "   • nethogs                - 查看进程网络使用"
echo "   • ncdu /                 - 分析磁盘空间使用"
echo "   • duf                    - 查看磁盘使用情况"
echo ""
echo "🔍 验证安装："
echo "   运行检查脚本: bash ubuntu使用/check_system_drivers.sh"
echo ""

