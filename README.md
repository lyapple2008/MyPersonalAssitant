# EnglishBuddy

一个英语学习助手，模拟真人老师进行对话练习，实时指出表达和发音问题。

## 功能特性

- **情景对话练习** - 餐厅订座、机场问路、购物对话、工作面试等场景
- **语音识别** - 使用 Whisper.cpp 本地语音转文字
- **语音合成** - 使用 eSpeak NG 本地文字转语音
- **AI 纠错** - Claude API 扮演角色并纠正语法错误
- **实时反馈** - 显示纠错信息和改进建议

## 技术架构

| 组件 | 技术 |
|------|------|
| UI 框架 | SwiftUI |
| 语音识别 (ASR) | Whisper.cpp (C++ 库) |
| 文字转语音 (TTS) | eSpeak NG (C 库) |
| AI 后端 | Claude API |
| 平台 | macOS 14.0+ |

## 项目结构

```
EnglishBuddy/
├── EnglishBuddy/
│   ├── App/                 # 应用入口
│   ├── Models/              # 数据模型
│   ├── Views/               # SwiftUI 视图
│   ├── ViewModels/          # 视图模型
│   └── Services/            # 服务层
│       ├── ASR/             # Whisper.cpp 封装
│       ├── TTS/             # eSpeak NG 封装
│       └── AI/              # Claude API 封装
├── whisper.cpp/             # Whisper.cpp 源码 (需要 clone)
└── espeak-ng/               # eSpeak NG 源码 (需要 clone)
```

## 依赖安装

### 1. Clone Whisper.cpp

```bash
git clone https://github.com/ggerganov/whisper.cpp.git
cd whisper.cpp
mkdir -p build && cd build
cmake ..
make -j4

# 下载英文模型
cd ..
./models/download-models.sh base.en
```

### 2. Clone eSpeak NG

```bash
git clone https://github.com/espeak-ng/espeak-ng.git
cd espeak-ng
./configure --prefix=/usr/local
make -j4
sudo make install
```

## 依赖安装

### 1. Clone Whisper.cpp

```bash
git clone https://github.com/ggerganov/whisper.cpp.git
cd whisper.cpp
mkdir -p build && cd build
cmake ..
make -j4

# 下载英文模型
cd ..
./models/download-models.sh base.en
```

### 2. Clone eSpeak NG

```bash
git clone https://github.com/espeak-ng/espeak-ng.git
cd espeak-ng
./configure --prefix=/usr/local
make -j4
sudo make install
```

### 3. 配置 LLM API

创建配置文件 `~/.englishbuddy/config.json`：

```json
{
    "baseURL": "https://api.anthropic.com/v1/messages",
    "apiKey": "sk-ant-your-api-key-here"
}
```

**注意**：此文件包含 API 密钥，不要提交到 git！

## 运行

1. 打开 `EnglishBuddy.xcodeproj`
2. 设置 `ANTHROPIC_API_KEY` 环境变量
3. Build and Run (⌘R)

## 使用方法

1. 从左侧选择对话情景（如"餐厅订座"）
2. 按住麦克风按钮说出英文
3. AI 会扮演相应角色进行对话
4. 语法错误会被高亮显示并提供纠正建议
5. AI 角色会用语音回应