# CentOS 7 Docker 部署指南

## 1. 系统环境准备

### 1.1 更新系统
```bash
sudo yum update -y
sudo yum install -y epel-release
sudo yum install -y git curl wget vim
```

### 1.2 安装 Docker
```bash
# 卸载旧版本
sudo yum remove docker docker-client docker-client-latest docker-common docker-latest docker-latest-logrotate docker-logrotate docker-engine

# 安装依赖
sudo yum install -y yum-utils device-mapper-persistent-data lvm2

# 添加 Docker 仓库
sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo

# 安装 Docker CE
sudo yum install -y docker-ce docker-ce-cli containerd.io

# 启动 Docker 服务
sudo systemctl start docker
sudo systemctl enable docker

# 验证安装
docker --version
sudo docker run hello-world
```

### 1.3 安装 Docker Compose
```bash
# 下载 Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose

# 添加执行权限
sudo chmod +x /usr/local/bin/docker-compose

# 验证安装
docker-compose --version
```

### 1.4 配置用户权限（可选）
```bash
# 将当前用户添加到 docker 组，避免每次使用 sudo
sudo usermod -aG docker $USER
# 重新登录或执行以下命令使更改生效
newgrp docker
```

## 2. 项目部署

### 2.1 克隆或上传项目
```bash
# 创建项目目录
mkdir -p /opt/kimi-chat
cd /opt/kimi-chat

# 方式1：如果您有 Git 仓库
git clone your-repo-url .

# 方式2：直接上传文件（使用 SCP 或其他方式）
# 从本地复制到服务器
scp -r * username@your-server-ip:/opt/kimi-chat/
```

### 2.2 配置环境变量
```bash
# 复制环境变量模板
cp .env.example .env

# 编辑环境变量文件
vim .env
```

在 `.env` 文件中添加您的 API 密钥：
```
OPENAI_API_KEY=your_actual_api_key_here
OPENAI_BASE_URL=https://api.moonshot.cn/v1
```

### 2.3 构建和运行
```bash
# 使用 Docker Compose 启动
docker-compose up -d

# 或者使用 Docker 直接构建和运行
docker build -t kimi-chat .
docker run -d -p 5000:5000 --name kimi-chat --env-file .env kimi-chat
```

## 3. 防火墙配置

### 3.1 开放端口
```bash
# 开放 5000 端口
sudo firewall-cmd --permanent --add-port=5000/tcp
sudo firewall-cmd --reload

# 验证端口是否开放
sudo firewall-cmd --list-ports
```

### 3.2 SELinux 配置（如果启用）
```bash
# 检查 SELinux 状态
getenforce

# 如果启用，可以临时设置为宽容模式
sudo setenforce 0

# 或者永久禁用（需要重启）
sudo sed -i 's/SELINUX=enforcing/SELINUX=disabled/g' /etc/selinux/config
```

## 4. 服务管理

### 4.1 创建 Systemd 服务（推荐）
创建 `/etc/systemd/system/kimi-chat.service`：

```bash
sudo vim /etc/systemd/system/kimi-chat.service
```

内容如下：
```ini
[Unit]
Description=Kimi Chat Application
Requires=docker.service
After=docker.service

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory=/opt/kimi-chat
ExecStart=/usr/local/bin/docker-compose up -d
ExecStop=/usr/local/bin/docker-compose down
TimeoutStartSec=0

[Install]
WantedBy=multi-user.target
```

启用和启动服务：
```bash
sudo systemctl daemon-reload
sudo systemctl enable kimi-chat
sudo systemctl start kimi-chat
```

### 4.2 常用命令
```bash
# 查看服务状态
sudo systemctl status kimi-chat

# 停止服务
sudo systemctl stop kimi-chat

# 重启服务
sudo systemctl restart kimi-chat

# 查看日志
sudo journalctl -u kimi-chat -f
```

## 5. 监控和维护

### 5.1 查看容器状态
```bash
# 查看运行中的容器
docker ps

# 查看容器日志
docker logs kimi-chat

# 实时查看日志
docker logs -f kimi-chat
```

### 5.2 更新应用
```bash
# 停止当前容器
docker-compose down

# 拉取最新代码（如果是git仓库）
git pull origin main

# 重新构建镜像
docker-compose build

# 启动新容器
docker-compose up -d
```

### 5.3 备份和恢复
```bash
# 备份当前配置
tar -czf kimi-chat-backup-$(date +%Y%m%d).tar.gz /opt/kimi-chat

# 恢复备份
tar -xzf kimi-chat-backup-YYYYMMDD.tar.gz -C /
```

## 6. 安全建议

### 6.1 使用 Nginx 反向代理（推荐）
安装和配置 Nginx：
```bash
sudo yum install -y nginx
sudo systemctl start nginx
sudo systemctl enable nginx
```

创建配置文件 `/etc/nginx/conf.d/kimi-chat.conf`：
```nginx
server {
    listen 80;
    server_name your-domain.com;  # 替换为您的域名

    location / {
        proxy_pass http://localhost:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # 可选：添加基本认证
    # auth_basic "Restricted Content";
    # auth_basic_user_file /etc/nginx/.htpasswd;
}
```

测试和重载配置：
```bash
sudo nginx -t
sudo systemctl reload nginx
```

### 6.2 配置 HTTPS
```bash
# 安装 Certbot
sudo yum install -y certbot python3-certbot-nginx

# 获取 SSL 证书
sudo certbot --nginx -d your-domain.com

# 自动续期
sudo crontab -e
# 添加：0 12 * * * /usr/bin/certbot renew --quiet
```

## 7. 故障排除

### 7.1 常见问题

**容器无法启动：**
```bash
# 检查日志
docker logs kimi-chat

# 检查端口占用
netstat -tlnp | grep 5000

# 检查防火墙
sudo firewall-cmd --list-all
```

**API 连接失败：**
```bash
# 测试网络连接
curl https://api.moonshot.cn/v1

# 检查 API 密钥
docker exec kimi-chat env | grep OPENAI
```

**性能问题：**
```bash
# 查看系统资源
top
htop

# 查看容器资源使用
docker stats
```

### 7.2 日志查看
```bash
# Docker 容器日志
docker logs -f --tail 100 kimi-chat

# 系统日志
sudo journalctl -f

# Nginx 日志（如果使用）
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log
```

## 8. 性能优化

### 8.1 Docker 优化
在 `docker-compose.yml` 中添加资源限制：
```yaml
services:
  web:
    build: .
    ports:
      - "5000:5000"
    environment:
      - OPENAI_API_KEY=${OPENAI_API_KEY}
      - OPENAI_BASE_URL=${OPENAI_BASE_URL}
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 512M
        reservations:
          cpus: '0.25'
          memory: 256M
    restart: unless-stopped
```

### 8.2 系统优化
```bash
# 调整系统参数
echo "net.core.somaxconn = 1024" >> /etc/sysctl.conf
echo "net.ipv4.tcp_max_syn_backlog = 1024" >> /etc/sysctl.conf
sysctl -p
```

## 9. 自动化脚本

创建部署脚本 `deploy.sh`：
```bash
#!/bin/bash
set -e

echo "开始部署 Kimi Chat 应用..."

# 检查 Docker 和 Docker Compose
if ! command -v docker &> /dev/null; then
    echo "Docker 未安装，请先安装 Docker"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "Docker Compose 未安装，请先安装 Docker Compose"
    exit 1
fi

# 创建项目目录
PROJECT_DIR="/opt/kimi-chat"
mkdir -p $PROJECT_DIR
cd $PROJECT_DIR

# 复制项目文件（假设当前目录有项目文件）
if [ -f "docker-compose.yml" ]; then
    echo "项目文件已存在"
else
    echo "请确保项目文件已复制到 $PROJECT_DIR"
    exit 1
fi

# 检查环境变量
if [ ! -f ".env" ]; then
    echo "创建环境变量文件..."
    cp .env.example .env
    echo "请编辑 .env 文件，添加您的 API 密钥"
    exit 1
fi

# 构建和启动容器
echo "构建 Docker 镜像..."
docker-compose build

echo "启动容器..."
docker-compose up -d

# 等待服务启动
echo "等待服务启动..."
sleep 10

# 检查服务状态
if docker-compose ps | grep -q "Up"; then
    echo "✅ 部署成功！"
    echo "应用地址: http://localhost:5000"
else
    echo "❌ 部署失败，请检查日志："
    docker-compose logs
    exit 1
fi
```

给脚本添加执行权限：
```bash
chmod +x deploy.sh
```

## 10. 验证部署

部署完成后，进行以下验证：

1. **检查容器状态**：
   ```bash
   docker ps
   ```

2. **测试 API**：
   ```bash
   curl http://localhost:5000/api/health
   ```

3. **测试网页**：
   打开浏览器访问 `http://your-server-ip:5000`

4. **测试聊天功能**：
   在网页界面发送消息测试

---

🎉 **恭喜！您的 Kimi AI 聊天应用已经成功部署到 CentOS 7 服务器上！**