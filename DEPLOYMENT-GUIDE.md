# 🚀 Kimi Chat 应用 CentOS 7 部署完整指南

## 📋 部署概述

本指南提供了将 Kimi Chat 应用部署到 CentOS 7 服务器的完整步骤，包括 Docker 环境配置、应用部署、Nginx 反向代理和 HTTPS 设置。

## 🎯 快速开始（推荐）

### 方法一：自动化脚本部署（最简单）

1. **上传项目文件到服务器**
   ```bash
   # 在本地项目目录执行
   scp -r * username@your-server:/tmp/kimi-chat/
   ```

2. **在服务器上执行自动化部署**
   ```bash
   # 连接到服务器
   ssh username@your-server
   
   # 进入项目目录
   cd /tmp/kimi-chat
   
   # 给脚本添加执行权限
   chmod +x deploy.sh
   
   # 运行部署脚本
   ./deploy.sh
   ```

3. **配置 API 密钥**
   脚本会提示您编辑 `.env` 文件，添加您的 Moonshot AI API 密钥。

### 方法二：远程一键部署（从本地直接部署到服务器）

```bash
# 在本地项目目录执行
chmod +x deploy-remote.sh
./deploy-remote.sh username@your-server-ip
```

## 🔧 详细部署步骤

### 步骤 1: 系统准备

#### 1.1 更新系统
```bash
sudo yum update -y
sudo yum install -y epel-release git curl wget vim
```

#### 1.2 安装 Docker 和 Docker Compose
```bash
# 安装 Docker
sudo yum install -y yum-utils device-mapper-persistent-data lvm2
sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
sudo yum install -y docker-ce docker-ce-cli containerd.io
sudo systemctl start docker
sudo systemctl enable docker

# 安装 Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

#### 1.3 配置防火墙
```bash
# 开放端口
sudo firewall-cmd --permanent --add-port=5000/tcp
sudo firewall-cmd --reload
```

### 步骤 2: 应用部署

#### 2.1 准备项目文件
```bash
# 创建项目目录
sudo mkdir -p /opt/kimi-chat
cd /opt/kimi-chat

# 复制项目文件（从本地或其他来源）
# 确保包含以下文件：
# - app.py
# - docker-compose.yml
# - requirements.txt
# - Dockerfile
# - templates/ 目录
# - static/ 目录
```

#### 2.2 配置环境变量
```bash
# 创建环境变量文件
cp .env.example .env

# 编辑 .env 文件，添加您的 API 密钥
vim .env
```

#### 2.3 启动应用
```bash
# 使用 Docker Compose 启动
docker-compose up -d

# 验证部署
curl http://localhost:5000/api/health
```

### 步骤 3: Nginx 反向代理（可选但推荐）

#### 3.1 安装和配置 Nginx
```bash
# 使用提供的脚本快速配置
chmod +x setup-nginx.sh
sudo ./setup-nginx.sh your-domain.com
```

#### 3.2 配置 HTTPS
```bash
# 获取 SSL 证书
sudo certbot --nginx -d your-domain.com

# 测试自动续期
sudo certbot renew --dry-run
```

## 📁 项目文件说明

### 核心文件
- **`app.py`** - Flask 应用主文件
- **`docker-compose.yml`** - Docker Compose 配置
- **`requirements.txt`** - Python 依赖
- **`.env`** - 环境变量配置（需要您创建）

### 前端文件
- **`templates/index.html`** - 主页面
- **`static/css/style.css`** - 样式文件
- **`static/js/chat.js`** - JavaScript 功能

### 部署脚本
- **`deploy.sh`** - 自动化部署脚本
- **`deploy-remote.sh`** - 远程部署脚本
- **`setup-nginx.sh`** - Nginx 配置脚本

## 🔐 环境变量配置

创建 `.env` 文件并配置以下参数：

```bash
# API 配置
OPENAI_API_KEY=your_moonshot_api_key_here
OPENAI_BASE_URL=https://api.moonshot.cn/v1

# 应用配置（可选）
FLASK_ENV=production
FLASK_DEBUG=False
```

## 🚀 部署后验证

### 1. 检查容器状态
```bash
docker ps
docker-compose ps
```

### 2. 测试 API 接口
```bash
# 健康检查
curl http://localhost:5000/api/health

# 测试聊天接口
curl -X POST http://localhost:5000/api/chat \
  -H "Content-Type: application/json" \
  -d '{"message":"你好","session_id":"test"}'
```

### 3. 访问网页界面
打开浏览器访问：
- 直接访问：`http://your-server-ip:5000`
- 通过域名：`https://your-domain.com`（如果配置了 Nginx + HTTPS）

## 🔧 常用管理命令

### Docker 管理
```bash
# 查看日志
docker-compose logs -f

# 重启服务
docker-compose restart

# 停止服务
docker-compose down

# 更新镜像
docker-compose build --no-cache
docker-compose up -d
```

### 系统服务管理
```bash
# 查看服务状态
sudo systemctl status kimi-chat

# 重启服务
sudo systemctl restart kimi-chat

# 查看日志
sudo journalctl -u kimi-chat -f
```

## 🛡️ 安全建议

### 1. 网络安全
- 使用防火墙限制访问
- 配置 fail2ban 防止暴力攻击
- 定期更新系统和软件包

### 2. 应用安全
- 保护好 API 密钥
- 使用 HTTPS 加密通信
- 配置适当的 CORS 策略

### 3. 监控和日志
- 设置日志轮转
- 监控应用性能
- 配置告警机制

## 📊 性能优化

### 1. Docker 优化
在 `docker-compose.yml` 中添加资源限制：
```yaml
deploy:
  resources:
    limits:
      cpus: '0.5'
      memory: 512M
```

### 2. 系统优化
```bash
# 调整系统参数
echo "net.core.somaxconn = 1024" >> /etc/sysctl.conf
sysctl -p
```

## 🚨 故障排除

### 常见问题

**容器无法启动：**
```bash
# 查看详细日志
docker-compose logs --tail=50

# 检查端口冲突
netstat -tlnp | grep 5000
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

## 📞 获取帮助

如果遇到问题：

1. **查看日志**：`docker-compose logs -f`
2. **检查配置**：确保 `.env` 文件配置正确
3. **网络测试**：验证服务器能否访问 Moonshot AI API
4. **系统资源**：检查 CPU、内存、磁盘空间

## 🎉 部署完成！

恭喜！您的 Kimi AI 聊天应用已经成功部署到 CentOS 7 服务器上。

### 下一步建议：
1. 🧪 测试聊天功能
2. 🔒 配置 HTTPS（使用 Let's Encrypt）
3. 📊 设置监控和日志收集
4. 🚀 考虑使用 CDN 加速静态资源
5. 🔧 根据需求定制功能和界面

---

**祝您使用愉快！** 🎊