# ⚡ Kimi Chat 快速部署指南

## 🚀 5分钟快速部署

### 前提条件
- CentOS 7 服务器
- 具有 sudo 权限的用户
- 服务器能够访问互联网

### 一键部署命令

```bash
# 1. 连接到您的 CentOS 7 服务器
ssh username@your-server-ip

# 2. 下载并运行部署脚本
curl -fsSL https://raw.githubusercontent.com/your-repo/kimi-chat/main/deploy.sh -o deploy.sh
chmod +x deploy.sh
./deploy.sh
```

或者使用本地文件：

```bash
# 在服务器上执行
chmod +x deploy.sh
sudo ./deploy.sh
```

### 配置 API 密钥

部署脚本会提示您配置 API 密钥：

1. 编辑 `.env` 文件：
   ```bash
   vim /opt/kimi-chat/.env
   ```

2. 添加您的 Moonshot AI API 密钥：
   ```
   OPENAI_API_KEY=your_actual_api_key_here
   OPENAI_BASE_URL=https://api.moonshot.cn/v1
   ```

### 验证部署

```bash
# 检查容器状态
docker ps

# 测试 API
curl http://localhost:5000/api/health

# 查看日志
docker-compose logs -f
```

### 访问应用

打开浏览器访问：
- `http://your-server-ip:5000`

## 📋 完整部署流程

### 1. 系统准备（如果一键脚本失败）

```bash
# 更新系统
sudo yum update -y

# 安装 Docker
sudo yum install -y docker docker-compose
sudo systemctl start docker
sudo systemctl enable docker

# 开放端口
sudo firewall-cmd --permanent --add-port=5000/tcp
sudo firewall-cmd --reload
```

### 2. 手动部署

```bash
# 创建项目目录
sudo mkdir -p /opt/kimi-chat
cd /opt/kimi-chat

# 复制项目文件（上传或下载）
# ... 复制您的项目文件 ...

# 配置环境变量
cp .env.example .env
vim .env  # 添加 API 密钥

# 启动应用
docker-compose up -d
```

### 3. 配置域名和 HTTPS（可选）

```bash
# 安装 Nginx
sudo yum install -y nginx

# 运行 Nginx 配置脚本
chmod +x setup-nginx.sh
sudo ./setup-nginx.sh your-domain.com

# 获取 SSL 证书
sudo certbot --nginx -d your-domain.com
```

## 🔧 常用命令

```bash
# 查看状态
docker-compose ps

# 查看日志
docker-compose logs -f

# 重启服务
docker-compose restart

# 停止服务
docker-compose down

# 更新应用
docker-compose pull
docker-compose up -d
```

## 🚨 常见问题

### 端口被占用
```bash
# 检查端口使用情况
netstat -tlnp | grep 5000
# 或
ss -tlnp | grep 5000
```

### 容器无法启动
```bash
# 查看详细日志
docker-compose logs --tail=100

# 检查配置文件
vim /opt/kimi-chat/.env
```

### API 连接失败
```bash
# 测试网络连接
curl https://api.moonshot.cn/v1

# 检查 API 密钥
docker exec kimi-chat env | grep OPENAI
```

## 📞 获取帮助

如果部署遇到问题：

1. 查看详细部署指南：`DEPLOYMENT-GUIDE.md`
2. 检查日志：`docker-compose logs -f`
3. 验证配置：确保 `.env` 文件中的 API 密钥正确
4. 网络测试：确认服务器能访问 Moonshot AI API

---

**🎉 部署完成后，您就可以通过浏览器访问您的 AI 聊天应用了！**