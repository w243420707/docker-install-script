# Docker 一键安装脚本

自动识别 VPS 系统、架构和依赖，一键安装 Docker。

## 功能特点

- ✅ **自动识别系统**：Ubuntu、Debian、CentOS、RHEL、Fedora、AlmaLinux、Rocky Linux
- ✅ **自动识别架构**：x86_64 (AMD64)、ARM64 (aarch64)、ARMv7
- ✅ **自动安装依赖**：根据不同系统自动安装所需依赖
- ✅ **配置镜像加速**：自动配置国内镜像加速源
- ✅ **安装 Docker Compose**：同时安装 Docker Compose 插件
- ✅ **彩色输出**：安装过程清晰可见
- ✅ **安装验证**：自动运行 hello-world 容器验证安装

## 支持的系统

| 系统 | 版本 | 架构 |
|------|------|------|
| Ubuntu | 18.04+ | x86_64, ARM64 |
| Debian | 10+ | x86_64, ARM64 |
| CentOS | 7+ | x86_64, ARM64 |
| RHEL | 7+ | x86_64, ARM64 |
| Fedora | 35+ | x86_64, ARM64 |
| AlmaLinux | 8+ | x86_64, ARM64 |
| Rocky Linux | 8+ | x86_64, ARM64 |

## 使用方法

### 方法一：直接运行

```bash
# 下载并运行脚本
curl -fsSL https://your-url/install-docker.sh | bash
```

### 方法二：下载后运行

```bash
# 下载脚本
curl -O https://your-url/install-docker.sh

# 添加执行权限
chmod +x install-docker.sh

# 使用 root 权限运行
sudo ./install-docker.sh
```

### 方法三：本地运行

```bash
# 添加执行权限
chmod +x install-docker.sh

# 使用 root 权限运行
sudo bash install-docker.sh
```

## 安装内容

脚本会安装以下组件：

- **docker-ce**：Docker 社区版引擎
- **docker-ce-cli**：Docker 命令行工具
- **containerd.io**：容器运行时
- **docker-buildx-plugin**：Docker 构建扩展
- **docker-compose-plugin**：Docker Compose 插件

## 配置说明

安装完成后，Docker 配置文件位于 `/etc/docker/daemon.json`，包含：

```json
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
```

### 配置项说明

- **log-driver**: 日志驱动，使用 JSON 文件格式
- **log-opts**: 日志选项，限制单个日志文件最大 100MB，最多保留 3 个文件
- **storage-driver**: 存储驱动，使用 overlay2（推荐）
- **registry-mirrors**: 镜像加速地址

## 常用命令

```bash
# 查看 Docker 版本
docker --version

# 查看 Docker 详细信息
docker info

# 运行一个容器
docker run -d nginx

# 查看运行中的容器
docker ps

# 查看所有容器
docker ps -a

# 查看镜像列表
docker images

# 使用 Docker Compose
docker compose up -d

# 查看 Docker Compose 版本
docker compose version
```

## 卸载 Docker

如需卸载 Docker，可以运行以下命令：

### Ubuntu/Debian

```bash
sudo apt-get purge docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo rm -rf /var/lib/docker
sudo rm -rf /var/lib/containerd
```

### CentOS/RHEL/AlmaLinux/Rocky

```bash
sudo yum remove docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo rm -rf /var/lib/docker
sudo rm -rf /var/lib/containerd
```

### Fedora

```bash
sudo dnf remove docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo rm -rf /var/lib/docker
sudo rm -rf /var/lib/containerd
```

## 常见问题

### 1. 权限不足

确保使用 root 用户或 sudo 运行脚本：

```bash
sudo bash install-docker.sh
```

### 2. 普通用户无法使用 docker 命令

将用户添加到 docker 组后需要重新登录：

```bash
sudo usermod -aG docker $USER
# 然后重新登录
```

### 3. 网络问题导致安装失败

如果遇到网络问题，可以尝试：

- 检查网络连接
- 使用代理
- 手动配置 Docker 官方源

## 许可证

MIT License
