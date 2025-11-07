#!/bin/bash

# VMware 共享文件夹挂载脚本
# 使用方法: sudo bash mount_shared_folder.sh

echo "=========================================="
echo "VMware 共享文件夹挂载脚本"
echo "=========================================="
echo ""

# 检查是否以 root 权限运行
if [ "$EUID" -ne 0 ]; then 
    echo "❌ 请使用 sudo 运行此脚本"
    echo "   sudo bash $0"
    exit 1
fi

# 检查 VMware Tools 是否安装
if ! command -v vmware-hgfsclient &> /dev/null; then
    echo "❌ VMware Tools 未安装"
    echo "   请先安装: sudo apt install open-vm-tools open-vm-tools-desktop"
    exit 1
fi

# 检查共享文件夹
echo "🔍 检查可用的共享文件夹..."
SHARED_FOLDERS=$(vmware-hgfsclient)

if [ -z "$SHARED_FOLDERS" ]; then
    echo "❌ 未检测到共享文件夹"
    echo "   请在 VMware 中配置共享文件夹:"
    echo "   虚拟机 -> 设置 -> 选项 -> 共享文件夹"
    exit 1
fi

echo "✅ 检测到以下共享文件夹:"
echo "$SHARED_FOLDERS"
echo ""

# 创建挂载点
MOUNT_POINT="/mnt/hgfs"
echo "📁 创建挂载点: $MOUNT_POINT"
mkdir -p "$MOUNT_POINT"

# 检查是否已挂载
if mount | grep -q "$MOUNT_POINT"; then
    echo "⚠️  共享文件夹已挂载,先卸载..."
    umount "$MOUNT_POINT"
fi

# 挂载共享文件夹
echo "🔧 挂载共享文件夹..."
/usr/bin/vmhgfs-fuse .host:/ "$MOUNT_POINT" -o subtype=vmhgfs-fuse,allow_other

# 检查挂载结果
if mount | grep -q "$MOUNT_POINT"; then
    echo "✅ 挂载成功!"
    echo ""
    echo "📂 共享文件夹内容:"
    ls -lh "$MOUNT_POINT/"
    echo ""
    echo "📍 挂载位置: $MOUNT_POINT"
else
    echo "❌ 挂载失败"
    exit 1
fi

# 设置权限
echo "🔐 设置权限..."
chmod 755 "$MOUNT_POINT"

# 询问是否创建桌面快捷方式
echo ""
read -p "是否在桌面创建快捷方式? (y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    DESKTOP_PATH="/home/$SUDO_USER/桌面"
    if [ ! -d "$DESKTOP_PATH" ]; then
        DESKTOP_PATH="/home/$SUDO_USER/Desktop"
    fi
    
    if [ -d "$DESKTOP_PATH" ]; then
        LINK_NAME="$DESKTOP_PATH/共享文件夹"
        if [ -L "$LINK_NAME" ]; then
            rm "$LINK_NAME"
        fi
        ln -s "$MOUNT_POINT" "$LINK_NAME"
        chown -h "$SUDO_USER:$SUDO_USER" "$LINK_NAME"
        echo "✅ 桌面快捷方式已创建: $LINK_NAME"
    else
        echo "⚠️  未找到桌面目录"
    fi
fi

# 询问是否配置自动挂载
echo ""
read -p "是否配置开机自动挂载? (y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    FSTAB_ENTRY=".host:/ $MOUNT_POINT fuse.vmhgfs-fuse allow_other,defaults 0 0"
    
    if grep -q "vmhgfs-fuse" /etc/fstab; then
        echo "⚠️  /etc/fstab 中已存在 vmhgfs-fuse 配置"
    else
        echo "$FSTAB_ENTRY" >> /etc/fstab
        echo "✅ 已添加到 /etc/fstab,下次开机自动挂载"
    fi
fi

echo ""
echo "=========================================="
echo "✅ 完成!"
echo "=========================================="
echo ""
echo "💡 使用提示:"
echo "   - 访问共享文件夹: cd $MOUNT_POINT"
echo "   - 手动卸载: sudo umount $MOUNT_POINT"
echo "   - 重新挂载: sudo bash $0"
echo ""

