#!/bin/bash
set -e

# Nginx 配置脚本 - 为 Kimi Chat 应用设置反向代理和 HTTPS

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🚀 开始配置 Nginx 反向代理${NC}"

# 检查是否为 root 用户
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}❌ 请以 root 用户运行此脚本${NC}"
   exit 1
fi

# 检查参数
if [ $# -eq 0 ]; then
    echo -e "${RED}❌ 请提供域名${NC}"
    echo -e "${YELLOW}使用方法: $0 your-domain.com${NC}"
    exit 1
fi

DOMAIN=$1
echo -e "${YELLOW}将为域名: $DOMAIN 配置 Nginx${NC}"

# 安装 Nginx
echo -e "${YELLOW}📦 安装 Nginx...${NC}"
if command -v yum &> /dev/null; then
    yum install -y nginx
elif command -v apt-get &> /dev/null; then
    apt-get update
    apt-get install -y nginx
else
    echo -e "${RED}❌ 不支持的操作系统${NC}"
    exit 1
fi

# 启动 Nginx
systemctl start nginx
systemctl enable nginx

echo -e "${GREEN}✅ Nginx 安装完成${NC}"

# 配置防火墙
echo -e "${YELLOW}🔥 配置防火墙...${NC}"
if systemctl is-active --quiet firewalld; then
    firewall-cmd --permanent --add-service=http
    firewall-cmd --permanent --add-service=https
    firewall-cmd --reload
    echo -e "${GREEN}✅ 防火墙配置完成${NC}"
else
    echo -e "${YELLOW}⚠️  firewalld 未运行，跳过防火墙配置${NC}"
fi

# 创建 Nginx 配置文件
echo -e "${YELLOW}⚙️  创建 Nginx 配置文件...${NC}"
cat > /etc/nginx/conf.d/kimi-chat.conf << EOF
server {
    listen 80;
    server_name $DOMAIN;

    # 安全头
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "no-referrer-when-downgrade" always;
    add_header Content-Security-Policy "default-src 'self' http: https: data: blob: 'unsafe-inline'" always;

    # 限制请求大小
    client_max_body_size 10M;

    # 代理设置
    location / {
        proxy_pass http://localhost:5000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_cache_bypass \$http_upgrade;
        
        # 超时设置
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # 健康检查
    location /health {
        access_log off;
        return 200 "healthy\n";
        add_header Content-Type text/plain;
    }

    # 静态文件缓存（如果有）
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
EOF

# 测试 Nginx 配置
nginx -t
if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Nginx 配置测试失败${NC}"
    exit 1
fi

# 重载 Nginx
systemctl reload nginx

echo -e "${GREEN}✅ Nginx 配置完成${NC}"

# 安装 Certbot（用于 HTTPS）
echo -e "${YELLOW}🔒 安装 Certbot...${NC}"
if command -v yum &> /dev/null; then
    yum install -y epel-release
    yum install -y certbot python3-certbot-nginx
elif command -v apt-get &> /dev/null; then
    apt-get install -y certbot python3-certbot-nginx
fi

echo -e "${GREEN}✅ Certbot 安装完成${NC}"

# 配置自动续期
echo -e "${YELLOW}⏰ 配置 SSL 自动续期...${NC}"
(crontab -l 2>/dev/null; echo "0 2 * * * certbot renew --quiet && systemctl reload nginx") | crontab -

echo -e "${GREEN}✅ 自动续期配置完成${NC}"

echo -e "${GREEN}🎉 Nginx 配置完成！${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}HTTP 地址:${NC} http://$DOMAIN"
echo -e "${GREEN}配置 HTTPS:${NC} certbot --nginx -d $DOMAIN"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

echo -e "${YELLOW}下一步操作:${NC}"
echo -e "  1. 确保域名解析指向此服务器"
echo -e "  2. 运行: certbot --nginx -d $DOMAIN 获取 SSL 证书"
echo -e "  3. 测试 HTTPS 访问"
echo -e "  4. 配置防火墙（如需要）"

echo -e "${GREEN}✨ Nginx 配置脚本执行完成！${NC}"