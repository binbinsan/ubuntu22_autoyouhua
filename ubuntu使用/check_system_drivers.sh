#!/bin/bash

# Ubuntu 系统驱动和优化检查脚本
# 使用方法: bash check_system_drivers.sh

echo "=========================================="
echo "Ubuntu 系统驱动和优化检查"
echo "=========================================="
echo ""

# 颜色定义
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检查状态函数
check_status() {
    if [ $1 -eq 0 ]; then
        echo -e "${GREEN}✓${NC} $2"
    else
        echo -e "${RED}✗${NC} $2"
    fi
}

echo "📊 系统信息："
echo "---"
lsb_release -d | sed 's/Description:/  /'
uname -r | sed 's/^/  内核: /'
echo "  架构: $(uname -m)"
echo "---"
echo ""

# 1. VMware 驱动检查
echo -e "${BLUE}🖥️  VMware 驱动状态:${NC}"
echo ""

# 检查 VMware 工具
if systemctl is-active --quiet open-vm-tools.service; then
    echo -e "${GREEN}✓${NC} open-vm-tools 服务运行中"
    vmware-toolbox-cmd -v 2>/dev/null | sed 's/^/  版本: /'
else
    echo -e "${RED}✗${NC} open-vm-tools 服务未运行"
fi

# 检查 VMware 内核模块
echo ""
echo "VMware 内核模块:"
vmware_modules=("vmwgfx" "vmw_balloon" "vmw_vmci" "vmw_vsock_vmci_transport")
for module in "${vmware_modules[@]}"; do
    if lsmod | grep -q "^$module"; then
        echo -e "  ${GREEN}✓${NC} $module 已加载"
    else
        echo -e "  ${RED}✗${NC} $module 未加载"
    fi
done

# 检查显卡驱动
echo ""
echo "显卡驱动:"
vga_driver=$(lspci -k | grep -A 3 "VGA" | grep "Kernel driver in use" | awk '{print $5}')
if [ -n "$vga_driver" ]; then
    echo -e "  ${GREEN}✓${NC} 显卡驱动: $vga_driver"
    lspci | grep VGA | sed 's/^/  /'
else
    echo -e "  ${RED}✗${NC} 未检测到显卡驱动"
fi

echo ""

# 2. 硬件驱动检查
echo -e "${BLUE}🔌 硬件驱动状态:${NC}"
echo ""

# 网卡驱动
net_driver=$(lspci -k | grep -A 3 "Ethernet" | grep "Kernel driver in use" | awk '{print $5}')
if [ -n "$net_driver" ]; then
    echo -e "${GREEN}✓${NC} 网卡驱动: $net_driver"
else
    echo -e "${RED}✗${NC} 未检测到网卡驱动"
fi

# 声卡驱动
audio_driver=$(lspci -k | grep -A 3 "Audio" | grep "Kernel driver in use" | awk '{print $5}')
if [ -n "$audio_driver" ]; then
    echo -e "${GREEN}✓${NC} 声卡驱动: $audio_driver"
else
    echo -e "${YELLOW}⚠${NC} 未检测到声卡驱动"
fi

# 检查固件
echo ""
if dpkg -l | grep -q "^ii.*linux-firmware"; then
    echo -e "${GREEN}✓${NC} linux-firmware 已安装"
else
    echo -e "${RED}✗${NC} linux-firmware 未安装"
fi

echo ""

# 3. 图形系统检查
echo -e "${BLUE}🎨 图形系统状态:${NC}"
echo ""

# Mesa 驱动
if dpkg -l | grep -q "^ii.*libgl1-mesa-dri"; then
    echo -e "${GREEN}✓${NC} Mesa OpenGL 驱动已安装"
    mesa_version=$(dpkg -l | grep "^ii.*libgl1-mesa-dri" | awk '{print $3}')
    echo "  版本: $mesa_version"
else
    echo -e "${RED}✗${NC} Mesa OpenGL 驱动未安装"
fi

# X.Org 驱动
if dpkg -l | grep -q "^ii.*xserver-xorg-video-vmware"; then
    echo -e "${GREEN}✓${NC} VMware X.Org 驱动已安装"
else
    echo -e "${YELLOW}⚠${NC} VMware X.Org 驱动未安装"
fi

# glxinfo 工具
if ! command -v glxinfo &> /dev/null; then
    echo -e "${YELLOW}⚠${NC} mesa-utils 未安装 (建议安装以检查 OpenGL)"
fi

echo ""

# 4. 系统优化检查
echo -e "${BLUE}⚡ 系统优化状态:${NC}"
echo ""

# Swappiness
swappiness=$(cat /proc/sys/vm/swappiness)
if [ "$swappiness" -le 20 ]; then
    echo -e "${GREEN}✓${NC} Swappiness: $swappiness (已优化)"
else
    echo -e "${YELLOW}⚠${NC} Swappiness: $swappiness (建议设置为 10-20)"
fi

# ZRAM
if systemctl is-enabled --quiet zram-config 2>/dev/null; then
    echo -e "${GREEN}✓${NC} ZRAM 已启用"
    zram_size=$(swapon --show | grep zram | awk '{print $3}')
    [ -n "$zram_size" ] && echo "  大小: $zram_size"
else
    echo -e "${YELLOW}⚠${NC} ZRAM 未启用"
fi

# Preload
if systemctl is-enabled preload 2>/dev/null | grep -q "enabled"; then
    echo -e "${GREEN}✓${NC} Preload 已启用"
else
    echo -e "${YELLOW}⚠${NC} Preload 未启用"
fi

# fstrim
if systemctl is-enabled --quiet fstrim.timer 2>/dev/null; then
    echo -e "${GREEN}✓${NC} fstrim 定时任务已启用"
else
    echo -e "${YELLOW}⚠${NC} fstrim 定时任务未启用"
fi

echo ""

# 5. 内存和交换分区检查
echo -e "${BLUE}💾 内存和交换分区:${NC}"
echo ""
free -h | grep -E "Mem|Swap|交换" | sed 's/^/  /'
echo ""
echo "交换设备:"
swapon --show | sed 's/^/  /'

echo ""

# 6. 磁盘和文件系统检查
echo -e "${BLUE}💿 磁盘和文件系统:${NC}"
echo ""
df -h / | sed 's/^/  /'
echo ""

# 检查文件系统类型
fs_type=$(df -T / | tail -1 | awk '{print $2}')
echo "文件系统类型: $fs_type"

# 检查 I/O 调度器
root_disk=$(df / | tail -1 | awk '{print $1}' | sed 's/[0-9]*$//' | sed 's/\/dev\///')
if [ -f "/sys/block/$root_disk/queue/scheduler" ]; then
    scheduler=$(cat /sys/block/$root_disk/queue/scheduler)
    echo "I/O 调度器: $scheduler"
fi

echo ""

# 7. 服务状态检查
echo -e "${BLUE}🚫 不必要服务状态:${NC}"
echo ""

unnecessary_services=("bluetooth" "cups" "avahi-daemon" "ModemManager")
for service in "${unnecessary_services[@]}"; do
    if systemctl is-enabled --quiet "$service" 2>/dev/null; then
        echo -e "  ${YELLOW}⚠${NC} $service 已启用 (虚拟机可能不需要)"
    else
        echo -e "  ${GREEN}✓${NC} $service 已禁用"
    fi
done

echo ""

# 8. 内核参数检查
echo -e "${BLUE}⚙️  内核参数优化:${NC}"
echo ""

# 检查关键参数
params=(
    "vm.swappiness:10"
    "vm.vfs_cache_pressure:50"
    "vm.dirty_ratio:10"
    "vm.dirty_background_ratio:5"
    "fs.inotify.max_user_watches:524288"
)

for param in "${params[@]}"; do
    key="${param%%:*}"
    recommended="${param##*:}"
    current=$(sysctl -n "$key" 2>/dev/null)

    if [ -n "$current" ]; then
        if [ "$current" = "$recommended" ]; then
            echo -e "  ${GREEN}✓${NC} $key = $current (推荐值)"
        else
            echo -e "  ${YELLOW}⚠${NC} $key = $current (推荐: $recommended)"
        fi
    else
        echo -e "  ${RED}✗${NC} $key 未设置"
    fi
done

echo ""

# 9. GRUB 启动优化检查
echo -e "${BLUE}⏱️  GRUB 启动配置:${NC}"
echo ""

if [ -f /etc/default/grub ]; then
    grub_timeout=$(grep "^GRUB_TIMEOUT=" /etc/default/grub | cut -d= -f2)
    if [ "$grub_timeout" -le 3 ]; then
        echo -e "${GREEN}✓${NC} GRUB 超时: $grub_timeout 秒 (已优化)"
    else
        echo -e "${YELLOW}⚠${NC} GRUB 超时: $grub_timeout 秒 (建议设置为 2-3 秒)"
    fi
fi

echo ""

# 10. 网络状态检查
echo -e "${BLUE}🌐 网络状态:${NC}"
echo ""

# 检查网络接口
active_interfaces=$(ip -br link | grep UP | awk '{print $1}' | grep -v "^lo")
if [ -n "$active_interfaces" ]; then
    echo "活动网络接口:"
    echo "$active_interfaces" | sed 's/^/  ✓ /'
else
    echo -e "${RED}✗${NC} 未检测到活动网络接口"
fi

echo ""

# 检查 DNS
if [ -f /etc/resolv.conf ]; then
    dns_servers=$(grep "^nameserver" /etc/resolv.conf | awk '{print $2}')
    if [ -n "$dns_servers" ]; then
        echo "DNS 服务器:"
        echo "$dns_servers" | sed 's/^/  /'
    fi
fi

echo ""

# 11. 缺失的优化工具
echo -e "${BLUE}📦 建议安装的工具:${NC}"
echo ""

missing_tools=()

# 检查 mesa-utils
if ! command -v glxinfo &> /dev/null; then
    missing_tools+=("mesa-utils")
fi

# 检查 inxi
if ! command -v inxi &> /dev/null; then
    missing_tools+=("inxi")
fi

# 检查 hardinfo
if ! command -v hardinfo &> /dev/null; then
    missing_tools+=("hardinfo")
fi

if [ ${#missing_tools[@]} -eq 0 ]; then
    echo -e "${GREEN}✓${NC} 所有推荐工具已安装"
else
    echo "建议安装以下工具:"
    for tool in "${missing_tools[@]}"; do
        echo -e "  ${YELLOW}⚠${NC} $tool"
    done
    echo ""
    echo "安装命令:"
    echo "  sudo apt install -y mesa-utils inxi hardinfo"
fi

echo ""

# 12. 总结
echo "=========================================="
echo "检查完成！"
echo "=========================================="
echo ""

# 统计问题
issues=0

# 检查关键问题
if ! systemctl is-active --quiet open-vm-tools.service; then
    ((issues++))
fi

if [ "$swappiness" -gt 20 ]; then
    ((issues++))
fi

if ! systemctl is-enabled --quiet zram-config 2>/dev/null; then
    ((issues++))
fi

if [ $issues -eq 0 ]; then
    echo -e "${GREEN}✓ 系统状态良好，所有关键优化已应用${NC}"
else
    echo -e "${YELLOW}⚠ 发现 $issues 个可优化项${NC}"
    echo ""
    echo "建议操作:"
    echo "  1. 运行优化脚本: sudo bash ubuntu使用/optimize_ubuntu_vm.sh"
    echo "  2. 安装缺失驱动: sudo ubuntu-drivers autoinstall"
    echo "  3. 重启系统应用更改: sudo reboot"
fi

echo ""
