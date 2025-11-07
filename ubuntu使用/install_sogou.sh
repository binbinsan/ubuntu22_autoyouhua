#!/bin/bash

# 搜狗拼音输入法安装脚本
# 使用方法: sudo bash install_sogou.sh

set -e

echo "=========================================="
echo "搜狗拼音输入法安装脚本"
echo "=========================================="
echo ""

# 检查是否以 root 权限运行
if [ "$EUID" -ne 0 ]; then 
    echo "❌ 请使用 sudo 运行此脚本"
    echo "   sudo bash $0"
    exit 1
fi

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
SOGOU_DEB="$SCRIPT_DIR/sogoupinyin_4.2.1.145_amd64.deb"

# 检查 deb 文件是否存在
if [ ! -f "$SOGOU_DEB" ]; then
    echo "❌ 未找到搜狗拼音安装包: $SOGOU_DEB"
    exit 1
fi

echo "✅ 找到安装包: $SOGOU_DEB"
echo ""

# 1. 检查并安装 fcitx 框架
echo "🔧 [1/6] 检查 fcitx 输入法框架..."
if dpkg -l | grep -q "^ii.*fcitx"; then
    echo "   ✅ fcitx 已安装"
else
    echo "   安装 fcitx 框架..."
    apt-get update
    apt-get install -y fcitx fcitx-bin fcitx-table fcitx-config-gtk
fi
echo ""

# 2. 安装依赖
echo "📦 [2/6] 安装依赖包..."
apt-get install -y \
    libqt5qml5 \
    libqt5quick5 \
    libqt5quickwidgets5 \
    qml-module-qtquick2 \
    libgsettings-qt1 \
    fcitx-frontend-qt5 \
    fcitx-frontend-gtk2 \
    fcitx-frontend-gtk3 \
    fcitx-ui-classic \
    fcitx-config-gtk
echo "   ✅ 依赖包安装完成"
echo ""

# 3. 卸载旧版本搜狗拼音（如果存在）
echo "🗑️  [3/6] 检查旧版本..."
if dpkg -l | grep -q "^ii.*sogoupinyin"; then
    echo "   卸载旧版本搜狗拼音..."
    apt-get remove --purge -y sogoupinyin
    apt-get autoremove -y
fi
echo "   ✅ 完成"
echo ""

# 4. 安装搜狗拼音
echo "📥 [4/6] 安装搜狗拼音..."
echo "   正在安装: $SOGOU_DEB"

# 使用 dpkg 安装，忽略依赖错误
dpkg -i "$SOGOU_DEB" 2>/dev/null || true

# 修复依赖问题
echo "   修复依赖关系..."
apt-get install -f -y

# 再次尝试安装
dpkg -i "$SOGOU_DEB"

echo "   ✅ 搜狗拼音安装完成"
echo ""

# 5. 配置输入法环境变量
echo "⚙️  [5/6] 配置输入法环境..."

# 创建或更新环境配置文件
ENV_FILE="/etc/profile.d/fcitx.sh"
cat > "$ENV_FILE" << 'EOF'
export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx
EOF

chmod +x "$ENV_FILE"

# 同时配置用户环境
USER_HOME="/home/$SUDO_USER"
if [ -n "$SUDO_USER" ] && [ -d "$USER_HOME" ]; then
    for config_file in "$USER_HOME/.bashrc" "$USER_HOME/.profile" "$USER_HOME/.xprofile"; do
        if [ -f "$config_file" ]; then
            # 删除旧的配置（如果存在）
            sed -i '/GTK_IM_MODULE/d' "$config_file"
            sed -i '/QT_IM_MODULE/d' "$config_file"
            sed -i '/XMODIFIERS/d' "$config_file"
            
            # 添加新配置
            echo "" >> "$config_file"
            echo "# Fcitx 输入法配置" >> "$config_file"
            echo "export GTK_IM_MODULE=fcitx" >> "$config_file"
            echo "export QT_IM_MODULE=fcitx" >> "$config_file"
            echo "export XMODIFIERS=@im=fcitx" >> "$config_file"
            
            chown "$SUDO_USER:$SUDO_USER" "$config_file"
        fi
    done
fi

echo "   ✅ 环境变量配置完成"
echo ""

# 6. 设置默认输入法为 fcitx
echo "🎯 [6/6] 设置默认输入法..."
im-config -n fcitx
echo "   ✅ 已设置 fcitx 为默认输入法"
echo ""

echo "=========================================="
echo "✅ 安装完成！"
echo "=========================================="
echo ""
echo "📋 安装摘要："
echo "   ✓ fcitx 输入法框架已安装"
echo "   ✓ 搜狗拼音输入法已安装"
echo "   ✓ 环境变量已配置"
echo "   ✓ 默认输入法已设置为 fcitx"
echo ""
echo "⚠️  重要提示："
echo "   1. 请注销并重新登录（或重启系统）以使配置生效"
echo "   2. 登录后，fcitx 会自动启动"
echo "   3. 使用 Ctrl+Space 切换输入法"
echo ""
echo "🔧 手动操作："
echo "   • 配置输入法: fcitx-config-gtk3"
echo "   • 重启 fcitx: fcitx -r"
echo "   • 检查 fcitx 状态: fcitx-diagnose"
echo ""
echo "💡 如果输入法无法使用："
echo "   1. 注销并重新登录"
echo "   2. 运行: fcitx-diagnose 查看诊断信息"
echo "   3. 确保在输入法配置中启用了搜狗拼音"
echo ""

