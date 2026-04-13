from flask import Flask, request, jsonify, render_template
from flask_cors import CORS
from dotenv import load_dotenv
import os
from openai import OpenAI

load_dotenv()

app = Flask(__name__)
CORS(app)

client = OpenAI(
    api_key=os.getenv('OPENAI_API_KEY', '你自己的APIKEY'),
    base_url=os.getenv('OPENAI_BASE_URL', 'https://api.moonshot.cn/v1'),
)

class ChatSession:
    def __init__(self):
        self.history = [
            {"role": "system",
             "content": "你是 Kimi，由 Moonshot AI 提供的人工智能助手，你更擅长中文和英文的对话。你会为用户提供安全，有帮助，准确的回答。同时，你会拒绝一切涉及恐怖主义，种族歧视，黄色暴力等问题的回答。Moonshot AI 为专有名词，不可翻译成其他语言。"}
        ]
    
    def chat(self, query):
        self.history.append({
            "role": "user",
            "content": query
        })
        
        try:
            completion = client.chat.completions.create(
                model="kimi-k2-0905-preview",
                messages=self.history
            )
            result = completion.choices[0].message.content
            self.history.append({
                "role": "assistant",
                "content": result
            })
            return result
        except Exception as e:
            return f"抱歉，出现了错误: {str(e)}"

chat_sessions = {}

@app.route('/api/chat', methods=['POST'])
def chat():
    data = request.get_json()
    message = data.get('message', '')
    session_id = data.get('session_id', 'default')
    
    if not message:
        return jsonify({'error': '消息不能为空'}), 400
    
    if session_id not in chat_sessions:
        chat_sessions[session_id] = ChatSession()
    
    response = chat_sessions[session_id].chat(message)
    return jsonify({'response': response})

@app.route('/api/clear', methods=['POST'])
def clear_history():
    data = request.get_json()
    session_id = data.get('session_id', 'default')
    
    if session_id in chat_sessions:
        chat_sessions[session_id] = ChatSession()
    
    return jsonify({'message': '历史记录已清除'})

@app.route('/api/health', methods=['GET'])
def health_check():
    return jsonify({'status': 'healthy'})

@app.route('/')
def index():
    return render_template('index.html')

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)