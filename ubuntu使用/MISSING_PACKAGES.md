# 系统缺失软件清单

根据检查结果,以下软件包当前未安装:

## 🔧 基础系统工具
- [ ] tmux - 终端复用器
- [ ] screen - 终端会话管理
- [ ] jq - JSON 处理工具
- [ ] ncdu - 磁盘空间分析工具
- [ ] duf - 磁盘使用情况查看工具(美化版)

## 🛠️ 编译工具
- [ ] clang - LLVM C/C++ 编译器
- [ ] lldb - LLVM 调试器
- [ ] autoconf - 自动配置工具
- [ ] automake - 自动化构建工具
- [ ] pkg-config - 包配置工具

## 🐍 Python 开发库
- [ ] python3-venv - Python 虚拟环境
- [ ] python3-setuptools - Python 安装工具
- [ ] python3-wheel - Python wheel 包支持
- [ ] libssl-dev - OpenSSL 开发库
- [ ] libffi-dev - FFI 开发库
- [ ] libsqlite3-dev - SQLite3 开发库
- [ ] libreadline-dev - Readline 开发库
- [ ] libbz2-dev - Bzip2 开发库
- [ ] libncurses5-dev - Ncurses 开发库
- [ ] libgdbm-dev - GDBM 开发库
- [ ] liblzma-dev - LZMA 开发库
- [ ] tk-dev - Tk 开发库
- [ ] uuid-dev - UUID 开发库

## 📦 Node.js 工具
- [ ] yarn - 快速的包管理器
- [ ] pnpm - 高效的包管理器
- [ ] typescript - TypeScript 编译器
- [ ] ts-node - TypeScript 执行环境
- [ ] nodemon - 自动重启工具
- [ ] pm2 - 进程管理器
- [ ] http-server - 简单的 HTTP 服务器

## 🗄️ 数据库工具
- [ ] sqlite3 - SQLite 数据库
- [ ] mysql-client - MySQL 客户端
- [ ] postgresql-client - PostgreSQL 客户端

## 🌐 网络工具
- [ ] nmap - 网络扫描工具
- [ ] traceroute - 路由追踪工具
- [ ] whois - 域名查询工具

## 🐍 Python 常用包
- [ ] virtualenv - 虚拟环境管理
- [ ] pipenv - Python 包和虚拟环境管理
- [ ] requests - HTTP 库
- [ ] numpy - 数值计算库
- [ ] pandas - 数据分析库
- [ ] matplotlib - 数据可视化库
- [ ] jupyter - 交互式笔记本

## 安装方法

### 方法一: 运行优化脚本(推荐)
```bash
sudo bash ubuntu使用/optimize_ubuntu_vm.sh
```

### 方法二: 手动安装

#### 系统工具
```bash
sudo apt install -y tmux screen jq ncdu duf
```

#### 编译工具
```bash
sudo apt install -y clang lldb autoconf automake pkg-config
```

#### Python 开发库
```bash
sudo apt install -y python3-venv python3-setuptools python3-wheel \
    libssl-dev libffi-dev libsqlite3-dev libreadline-dev \
    libbz2-dev libncurses5-dev libgdbm-dev liblzma-dev \
    tk-dev uuid-dev
```

#### Node.js 全局工具
```bash
npm install -g yarn pnpm typescript ts-node nodemon pm2 http-server
```

#### 数据库工具
```bash
sudo apt install -y sqlite3 mysql-client postgresql-client
```

#### 网络工具
```bash
sudo apt install -y nmap traceroute whois
```

#### Python 包
```bash
pip3 install virtualenv pipenv requests numpy pandas matplotlib jupyter
```

## 检查安装状态

运行检查脚本查看当前安装状态:
```bash
bash ubuntu使用/check_system_requirements.sh
```

