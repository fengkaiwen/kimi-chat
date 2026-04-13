#!/bin/bash
set -e

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 开始部署 Kimi Chat 应用到 CentOS 7...${NC}"

# 检查是否为 root 用户
if [[ $EUID -eq 0 ]]; then
   echo -e "${RED}❌ 请不要以 root 用户运行此脚本${NC}"
   exit 1
fi

# 检查操作系统
if [[ ! -f /etc/centos-release ]] && [[ ! -f /etc/redhat-release ]]; then
    echo -e "${RED}❌ 此脚本仅支持 CentOS/RHEL 系统${NC}"
    exit 1
fi

echo -e "${YELLOW}📋 步骤 1: 检查系统环境...${NC}"

# 检查 Docker
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker 未安装，请先安装 Docker${NC}"
    exit 1
else
    echo -e "${GREEN}✅ Docker 已安装${NC}"
fi

# 检查 Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo -e "${YELLOW}Docker Compose 未安装，正在安装...${NC}"
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
    echo -e "${GREEN}✅ Docker Compose 安装完成${NC}"
else
    echo -e "${GREEN}✅ Docker Compose 已安装${NC}"
fi

# 验证安装
echo -e "${YELLOW}正在验证 Docker 安装...${NC}"
docker --version
docker-compose --version

echo -e "${YELLOW}📋 步骤 2: 配置防火墙...${NC}"
if systemctl is-active --quiet firewalld; then
    echo -e "${YELLOW}配置防火墙规则...${NC}"
    sudo firewall-cmd --permanent --add-port=5000/tcp || true
    sudo firewall-cmd --reload || true
    echo -e "${GREEN}✅ 防火墙配置完成${NC}"
else
    echo -e "${YELLOW}⚠️  firewalld 未运行，跳过防火墙配置${NC}"
fi

echo -e "${YELLOW}📋 步骤 3: 准备项目文件...${NC}"

# 项目目录
PROJECT_DIR="/opt/kimi-chat"
sudo mkdir -p $PROJECT_DIR
sudo chmod -R 777 /opt/kimi-chat

# 复制文件
if [ -f "docker-compose.yml" ] && [ -f "app.py" ]; then
    echo -e "${YELLOW}复制项目文件到 $PROJECT_DIR...${NC}"
    cp -r . $PROJECT_DIR/
else
    echo -e "${RED}❌ 当前目录缺少必要的项目文件${NC}"
    exit 1
fi

cd $PROJECT_DIR

echo -e "${YELLOW}📋 步骤 4: 配置环境变量...${NC}"
if [ ! -f ".env" ]; then
    echo -e "${YELLOW}创建环境变量文件...${NC}"
    if [ -f ".env.example" ]; then
        cp .env.example .env
    else
        echo "API_KEY=demo" > .env
    fi
fi

echo -e "${YELLOW}📋 步骤 5: 构建和启动容器...${NC}"
docker-compose down 2>/dev/null || true

echo -e "${YELLOW}正在构建 Docker 镜像...${NC}"
docker-compose build || true

echo -e "${YELLOW}正在启动容器...${NC}"
docker-compose up -d --remove-orphans

sleep 10

echo -e "${YELLOW}检查服务状态...${NC}"
docker-compose ps

echo -e "${GREEN}🎉 部署完成！${NC}"
SERVER_IP=$(hostname -I | awk '{print $1}')
echo -e "${GREEN}访问地址：http://$SERVER_IP:5000${NC}"
