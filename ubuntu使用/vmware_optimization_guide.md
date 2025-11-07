# Ubuntu 22.04 VMware 虚拟机优化指南

## 🚀 快速开始

### 自动优化（推荐）
```bash
sudo bash optimize_ubuntu_vm.sh
```

执行后重启系统：
```bash
sudo reboot
```

---

## 📋 优化项目说明

### 1. ✅ 已自动优化的项目

#### 系统参数优化
- **Swappiness**: 60 → 10（减少 swap 使用，提升响应速度）
- **VFS Cache Pressure**: 50（优化文件系统缓存）
- **Dirty Ratio**: 10（优化磁盘写入）

#### 禁用的服务
- `bluetooth.service` - 蓝牙（虚拟机不需要）
- `ModemManager.service` - 调制解调器管理
- `cups-browsed.service` - 打印机浏览
- `avahi-daemon.service` - 网络服务发现

#### 系统清理
- APT 缓存清理
- 日志文件清理（保留 7 天）
- 缩略图缓存清理

#### 启动优化
- GRUB 超时：2 秒
- 禁用不必要的自动启动应用

---

## 🔧 手动优化建议

### 2. VMware 虚拟机设置优化

#### 在 VMware 中调整（需要关闭虚拟机）：

1. **内存设置**
   - 当前：4GB
   - 建议：如果主机内存充足，增加到 6-8GB
   - 取消勾选 "预留所有客户机内存"（除非需要）

2. **CPU 设置**
   - 当前：2 核
   - 建议：根据主机 CPU 核心数，可增加到 4 核
   - 启用 "虚拟化 Intel VT-x/EPT 或 AMD-V/RVI"

3. **显示设置**
   - 启用 "加速 3D 图形"
   - 显存设置为最大值（通常 2GB）
   - 使用主机设置监视器

4. **硬盘优化**
   - 使用 SCSI 控制器（比 IDE 快）
   - 启用 "预分配磁盘空间"（提升性能，但占用空间）

5. **网络设置**
   - 使用 VMXNET3 网络适配器（性能最佳）

### 3. 图形界面优化

如果使用 GNOME 桌面，可以禁用动画效果：

```bash
# 安装 GNOME Tweaks
sudo apt install gnome-tweaks -y

# 使用命令行禁用动画
gsettings set org.gnome.desktop.interface enable-animations false
```

或者考虑使用更轻量的桌面环境：
```bash
# 安装 XFCE（轻量级桌面）
sudo apt install xfce4 xfce4-goodies -y
```

### 4. 禁用不需要的视觉效果

```bash
# 禁用桌面搜索索引（如果不需要）
sudo systemctl disable tracker-store.service tracker-miner-fs.service tracker-miner-rss.service
```

### 5. 优化 Firefox/Chrome 浏览器

在 `about:config` 或 Chrome 设置中：
- 禁用硬件加速（虚拟机中可能导致卡顿）
- 减少缓存大小
- 禁用预加载

### 6. 定期维护命令

```bash
# 每月运行一次清理
sudo apt-get autoremove -y
sudo apt-get autoclean
sudo journalctl --vacuum-time=30d

# 检查磁盘使用
df -h
du -sh /var/log/*
du -sh ~/.cache/*

# 清理用户缓存
rm -rf ~/.cache/*
```

### 7. 监控系统性能

```bash
# 安装系统监控工具
sudo apt install htop iotop -y

# 查看 CPU 和内存使用
htop

# 查看磁盘 I/O
sudo iotop

# 查看启动时间
systemd-analyze blame
```

---

## 🎯 性能检查清单

运行以下命令检查优化效果：

```bash
# 检查 swappiness
cat /proc/sys/vm/swappiness
# 应该显示: 10

# 检查禁用的服务
systemctl list-unit-files --state=disabled | grep -E "bluetooth|ModemManager|cups-browsed|avahi"

# 检查启动时间
systemd-analyze
systemd-analyze blame | head -20

# 检查内存使用
free -h

# 检查磁盘空间
df -h
```

---

## ⚠️ 注意事项

1. **备份重要数据**：优化前建议创建虚拟机快照
2. **打印功能**：如果需要打印，不要禁用 CUPS 服务
3. **蓝牙设备**：如果需要使用蓝牙，保持蓝牙服务启用
4. **网络发现**：如果需要在局域网中发现其他设备，保持 avahi-daemon

---

## 🔄 回滚优化

如果遇到问题，可以恢复默认设置：

```bash
# 恢复 swappiness
sudo sysctl vm.swappiness=60
sudo sed -i 's/vm.swappiness=10/vm.swappiness=60/' /etc/sysctl.conf

# 重新启用服务
sudo systemctl enable bluetooth.service
sudo systemctl enable ModemManager.service
```

---

## 📊 预期效果

优化后您应该注意到：
- ✅ 启动速度提升 20-30%
- ✅ 应用响应更快
- ✅ 内存使用更高效
- ✅ 减少磁盘 I/O
- ✅ 整体系统更流畅

---

## 🆘 故障排除

### 如果系统变慢
1. 检查内存使用：`free -h`
2. 检查 CPU 使用：`top` 或 `htop`
3. 检查磁盘 I/O：`sudo iotop`
4. 查看系统日志：`journalctl -xe`

### 如果某些功能不工作
1. 检查相关服务状态：`systemctl status <service-name>`
2. 重新启用服务：`sudo systemctl enable --now <service-name>`

---

**优化完成后记得重启系统！** 🔄

