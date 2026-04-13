#!/bin/bash
set -e

# 远程部署脚本 - 从本地部署到 CentOS 7 服务器
# 使用方法: ./deploy-remote.sh username@server-ip

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 检查参数
if [ $# -eq 0 ]; then
    echo -e "${RED}❌ 请提供服务器地址${NC}"
    echo -e "${YELLOW}使用方法: $0 username@server-ip${NC}"
    echo -e "${YELLOW}示例: $0 root@192.168.1.100${NC}"
    exit 1
fi

SERVER=$1
echo -e "${BLUE}🚀 开始远程部署到 $SERVER${NC}"

# 检查本地文件
echo -e "${YELLOW}📋 检查本地项目文件...${NC}"
required_files=("app.py" "docker-compose.yml" "requirements.txt" "Dockerfile" ".env.example")

for file in "${required_files[@]}"; do
    if [ ! -f "$file" ]; then
        echo -e "${RED}❌ 缺少必要文件: $file${NC}"
        exit 1
    fi
done

# 检查前端文件
if [ ! -d "templates" ] || [ ! -d "static" ]; then
    echo -e "${RED}❌ 缺少前端文件目录${NC}"
    exit 1
fi

echo -e "${GREEN}✅ 本地文件检查通过${NC}"

# 创建临时打包目录
TEMP_DIR="kimi-chat-deploy-$(date +%Y%m%d-%H%M%S)"
mkdir -p $TEMP_DIR

# 复制项目文件
echo -e "${YELLOW}📦 打包项目文件...${NC}"
cp -r app.py docker-compose.yml requirements.txt Dockerfile .env.example deploy.sh $TEMP_DIR/
cp -r templates static $TEMP_DIR/

# 创建部署包
tar -czf $TEMP_DIR.tar.gz $TEMP_DIR
rm -rf $TEMP_DIR

echo -e "${GREEN}✅ 项目打包完成: $TEMP_DIR.tar.gz${NC}"

# 检查 SSH 连接
echo -e "${YELLOW}🔑 测试 SSH 连接...${NC}"
if ! ssh -o ConnectTimeout=10 -o StrictHostKeyChecking=no $SERVER "echo 'SSH 连接成功'" 2>/dev/null; then
    echo -e "${RED}❌ SSH 连接失败，请检查:${NC}"
    echo -e "  - 服务器地址是否正确"
    echo -e "  - SSH 服务是否运行"
    echo -e "  - 是否有访问权限"
    echo -e "  - 防火墙设置"
    exit 1
fi

echo -e "${GREEN}✅ SSH 连接成功${NC}"

# 上传文件
echo -e "${YELLOW}☁️  上传文件到服务器...${NC}"
scp -o StrictHostKeyChecking=no $TEMP_DIR.tar.gz $SERVER:/tmp/

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 文件上传失败${NC}"
    exit 1
fi

echo -e "${GREEN}✅ 文件上传成功${NC}"

# 远程执行部署命令
echo -e "${YELLOW}🎯 在服务器上执行部署...${NC}"
ssh -o StrictHostKeyChecking=no $SERVER << 'ENDSSH'
set -e

echo "🚀 开始在远程服务器上部署..."

# 创建部署目录
DEPLOY_DIR="/opt/kimi-chat"
sudo mkdir -p $DEPLOY_DIR

# 解压文件
echo "📦 解压项目文件..."
cd /tmp
tar -xzf kimi-chat-deploy-*.tar.gz
cd kimi-chat-deploy-*

# 复制文件到部署目录
sudo cp -r * $DEPLOY_DIR/
sudo chown -R $USER:$USER $DEPLOY_DIR

# 清理临时文件
cd /
rm -rf /tmp/kimi-chat-deploy-*

# 进入部署目录
cd $DEPLOY_DIR

# 检查环境变量
if [ ! -f ".env" ]; then
    echo "⚠️  创建环境变量文件，请配置 API 密钥"
    cp .env.example .env
fi

# 检查 API 密钥
if grep -q "your_api_key_here" .env; then
    echo "❌ 请先配置 API 密钥在 .env 文件中"
    echo "文件位置: $DEPLOY_DIR/.env"
    exit 1
fi

# 给部署脚本添加执行权限
chmod +x deploy.sh

# 运行部署脚本
echo "🔧 执行部署脚本..."
./deploy.sh

echo "✅ 远程部署完成！"

ENDSSH

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ 远程部署失败${NC}"
    exit 1
fi

# 清理本地临时文件
rm -f $TEMP_DIR.tar.gz

echo -e "${GREEN}🎉 远程部署成功！${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}部署地址:${NC} http://$SERVER:5000"
echo -e "${GREEN}健康检查:${NC} http://$SERVER:5000/api/health"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

echo -e "${YELLOW}后续操作:${NC}"
echo -e "  - 在浏览器中访问应用"
echo -e "  - 测试聊天功能"
echo -e "  - 配置域名和HTTPS（可选）"
echo -e "  - 设置监控和日志"

echo -e "${GREEN}✨ 远程部署脚本执行完成！${NC}"