#!/bin/bash

# ============================================================
# Docker 一键安装脚本
# 功能：自动识别系统、架构和依赖，一键安装 Docker
# 支持系统：Ubuntu, Debian, CentOS, RHEL, Fedora, AlmaLinux, Rocky Linux
# 支持架构：x86_64, aarch64 (ARM64)
# ============================================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# 打印横幅
print_banner() {
    echo -e "${CYAN}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║           Docker 一键安装脚本 v1.0                         ║"
    echo "║           支持主流 Linux 发行版                            ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# 检查是否为 root 用户
check_root() {
    if [[ $EUID -ne 0 ]]; then
        log_error "请使用 root 用户运行此脚本"
        log_info "可以使用: sudo bash $0"
        exit 1
    fi
}

# 检测系统架构
detect_arch() {
    local arch=$(uname -m)
    case $arch in
        x86_64)
            ARCH="amd64"
            ;;
        aarch64|arm64)
            ARCH="arm64"
            ;;
        armv7l)
            ARCH="armhf"
            ;;
        *)
            log_error "不支持的系统架构: $arch"
            exit 1
            ;;
    esac
    log_info "检测到系统架构: ${PURPLE}$arch${NC} (Docker 架构: ${PURPLE}$ARCH${NC})"
}

# 检测操作系统
detect_os() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$ID
        OS_VERSION=$VERSION_ID
        OS_NAME=$PRETTY_NAME
    elif [ -f /etc/redhat-release ]; then
        OS="centos"
        OS_VERSION=$(cat /etc/redhat-release | grep -oE '[0-9]+' | head -1)
        OS_NAME=$(cat /etc/redhat-release)
    else
        log_error "无法检测操作系统类型"
        exit 1
    fi
    
    log_info "检测到操作系统: ${PURPLE}$OS_NAME${NC}"
}

# 检查 Docker 是否已安装
check_docker_installed() {
    if command -v docker &> /dev/null; then
        local docker_version=$(docker --version 2>/dev/null | awk '{print $3}' | tr -d ',')
        log_warn "Docker 已安装，版本: ${PURPLE}$docker_version${NC}"
        read -p "是否继续重新安装？(y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log_info "取消安装"
            exit 0
        fi
    fi
}

# 卸载旧版本 Docker
remove_old_docker() {
    log_step "卸载旧版本 Docker（如有）..."
    
    case $OS in
        ubuntu|debian)
            apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
            ;;
        centos|rhel|fedora|almalinux|rocky)
            yum remove -y docker docker-client docker-client-latest docker-common \
                docker-latest docker-latest-logrotate docker-logrotate docker-engine 2>/dev/null || true
            ;;
    esac
}

# 安装依赖
install_dependencies() {
    log_step "安装必要依赖..."
    
    case $OS in
        ubuntu|debian)
            apt-get update -y
            apt-get install -y \
                apt-transport-https \
                ca-certificates \
                curl \
                gnupg \
                lsb-release \
                software-properties-common
            ;;
        centos|rhel|almalinux|rocky)
            yum install -y \
                yum-utils \
                device-mapper-persistent-data \
                lvm2 \
                curl \
                ca-certificates
            ;;
        fedora)
            dnf install -y \
                dnf-plugins-core \
                curl \
                ca-certificates
            ;;
    esac
    
    log_info "依赖安装完成"
}

# 配置 Docker 仓库
setup_docker_repo() {
    log_step "配置 Docker 官方仓库..."
    
    case $OS in
        ubuntu)
            # 添加 Docker 官方 GPG 密钥
            install -m 0755 -d /etc/apt/keyrings
            curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg --yes
            chmod a+r /etc/apt/keyrings/docker.gpg
            
            # 设置仓库
            echo \
                "deb [arch=$ARCH signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
                $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
                tee /etc/apt/sources.list.d/docker.list > /dev/null
            
            apt-get update -y
            ;;
        debian)
            # 添加 Docker 官方 GPG 密钥
            install -m 0755 -d /etc/apt/keyrings
            curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg --yes
            chmod a+r /etc/apt/keyrings/docker.gpg
            
            # 设置仓库
            echo \
                "deb [arch=$ARCH signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian \
                $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
                tee /etc/apt/sources.list.d/docker.list > /dev/null
            
            apt-get update -y
            ;;
        centos|rhel|almalinux|rocky)
            yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
            ;;
        fedora)
            dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo
            ;;
    esac
    
    log_info "Docker 仓库配置完成"
}

# 安装 Docker
install_docker() {
    log_step "安装 Docker Engine..."
    
    case $OS in
        ubuntu|debian)
            apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
            ;;
        centos|rhel|almalinux|rocky)
            yum install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
            ;;
        fedora)
            dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
            ;;
    esac
    
    log_info "Docker 安装完成"
}

# 配置 Docker
configure_docker() {
    log_step "配置 Docker..."
    
    # 创建 Docker 配置目录
    mkdir -p /etc/docker
    
    # 配置 Docker daemon（包含镜像加速）
    cat > /etc/docker/daemon.json <<EOF
{
    "log-driver": "json-file",
    "log-opts": {
        "max-size": "100m",
        "max-file": "3"
    },
    "storage-driver": "overlay2",
    "registry-mirrors": [
        "https://docker.1ms.run",
        "https://docker.xuanyuan.me"
    ]
}
EOF
    
    log_info "Docker 配置完成"
}

# 启动 Docker 服务
start_docker() {
    log_step "启动 Docker 服务..."
    
    systemctl daemon-reload
    systemctl enable docker
    systemctl start docker
    
    # 等待 Docker 完全启动
    sleep 3
    
    if systemctl is-active --quiet docker; then
        log_info "Docker 服务启动成功"
    else
        log_error "Docker 服务启动失败"
        systemctl status docker
        exit 1
    fi
}

# 验证安装
verify_installation() {
    log_step "验证 Docker 安装..."
    
    # 检查 Docker 版本
    local docker_version=$(docker --version 2>/dev/null)
    log_info "Docker 版本: ${PURPLE}$docker_version${NC}"
    
    # 检查 Docker Compose 版本
    local compose_version=$(docker compose version 2>/dev/null)
    log_info "Docker Compose 版本: ${PURPLE}$compose_version${NC}"
    
    # 运行 hello-world 测试
    log_info "运行 hello-world 测试容器..."
    if docker run --rm hello-world &>/dev/null; then
        log_info "Docker 运行测试成功！"
    else
        log_warn "hello-world 测试失败，可能是网络问题，但 Docker 已安装"
    fi
}

# 添加当前用户到 docker 组（可选）
add_user_to_docker_group() {
    if [ -n "$SUDO_USER" ] && [ "$SUDO_USER" != "root" ]; then
        log_step "将用户 $SUDO_USER 添加到 docker 组..."
        usermod -aG docker $SUDO_USER
        log_info "用户 $SUDO_USER 已添加到 docker 组"
        log_warn "请重新登录以使 docker 组权限生效"
    fi
}

# 打印安装结果
print_result() {
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║              Docker 安装成功！                             ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}常用命令：${NC}"
    echo -e "  查看版本:    ${YELLOW}docker --version${NC}"
    echo -e "  查看信息:    ${YELLOW}docker info${NC}"
    echo -e "  运行容器:    ${YELLOW}docker run -d nginx${NC}"
    echo -e "  查看容器:    ${YELLOW}docker ps -a${NC}"
    echo -e "  查看镜像:    ${YELLOW}docker images${NC}"
    echo -e "  Compose:     ${YELLOW}docker compose up -d${NC}"
    echo ""
    echo -e "${CYAN}配置文件位置：${NC} /etc/docker/daemon.json"
    echo -e "${CYAN}镜像加速已配置${NC}"
    echo ""
}

# 主函数
main() {
    print_banner
    check_root
    detect_arch
    detect_os
    check_docker_installed
    remove_old_docker
    install_dependencies
    setup_docker_repo
    install_docker
    configure_docker
    start_docker
    verify_installation
    add_user_to_docker_group
    print_result
}

# 运行主函数
main "$@"
