# Kimi AI 聊天助手

一个基于 Flask 和 Moonshot AI 的网页聊天应用。

## 功能特点

- 💬 与 Kimi AI 进行智能对话
- 🎨 现代化的聊天界面设计
- 📱 响应式设计，支持移动端
- 🔄 支持多会话管理
- 🐳 Docker 容器化部署

## 技术栈

- **后端**: Flask, OpenAI API
- **前端**: HTML, CSS, JavaScript
- **部署**: Docker, Docker Compose

## 快速开始

### 本地运行

1. **安装依赖**
   ```bash
   pip install -r requirements.txt
   ```

2. **配置环境变量**
   ```bash
   cp .env.example .env
   # 编辑 .env 文件，添加你的 API 密钥
   ```

3. **运行应用**
   ```bash
   python app.py
   ```

4. **访问应用**
   打开浏览器访问: http://localhost:5000

### Docker 部署

1. **构建镜像**
   ```bash
   docker build -t kimi-chat .
   ```

2. **运行容器**
   ```bash
   docker run -p 5000:5000 --env-file .env kimi-chat
   ```

### Docker Compose 部署

1. **配置环境变量**
   ```bash
   cp .env.example .env
   # 编辑 .env 文件，添加你的 API 密钥
   ```

2. **启动服务**
   ```bash
   docker-compose up -d
   ```

3. **查看日志**
   ```bash
   docker-compose logs -f
   ```

4. **停止服务**
   ```bash
   docker-compose down
   ```

## API 接口

### 发送消息
- **URL**: `/api/chat`
- **方法**: `POST`
- **参数**:
  ```json
  {
    "message": "你的消息",
    "session_id": "会话ID"
  }
  ```

### 清除历史
- **URL**: `/api/clear`
- **方法**: `POST`
- **参数**:
  ```json
  {
    "session_id": "会话ID"
  }
  ```

### 健康检查
- **URL**: `/api/health`
- **方法**: `GET`

## 项目结构

```
.
├── app.py              # Flask 应用主文件
├── requirements.txt    # Python 依赖
├── .env               # 环境变量配置
├── .env.example       # 环境变量示例
├── Dockerfile         # Docker 镜像构建文件
├── docker-compose.yml # Docker Compose 配置
├── templates/         # HTML 模板
│   └── index.html    # 主页面
├── static/           # 静态文件
│   ├── css/         # 样式文件
│   │   └── style.css
│   └── js/          # JavaScript 文件
│       └── chat.js
└── README.md        # 项目说明
```

## 注意事项

1. **API 密钥安全**: 请妥善保管你的 API 密钥，不要将其提交到代码仓库
2. **网络连接**: 确保服务器能够访问 Moonshot AI API
3. **端口冲突**: 如果 5000 端口被占用，请修改配置文件中的端口

## 故障排除

### 应用无法启动
- 检查端口是否被占用
- 确认环境变量配置正确
- 查看应用日志获取详细错误信息

### API 调用失败
- 检查网络连接
- 确认 API 密钥有效
- 检查 API 配额是否用完

## 许可证

MIT License