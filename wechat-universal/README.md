# WeChat Universal Skill

跨平台微信工具集，整合查询与发送能力。

## 功能

- **查询功能**（跨平台）：联系人、会话、聊天记录、未读、群成员、收藏、搜索
- **发送功能**（仅 macOS）：桌面自动化发送短消息

## 依赖

- `wechat-cli`：核心查询工具
- `osascript` + `cliclick`：macOS 桌面自动化（可选）

## 安装

1. 安装 wechat-cli：
   ```bash
   pip install wechat-cli
   # 或
   npm install -g @canghe_ai/wechat-cli
   ```

2. 初始化配置：
   ```bash
   wechat-cli init
   ```

3. macOS 发送功能（可选）：
   ```bash
   brew install cliclick
   ```
   然后在"系统设置 → 隐私与安全性 → 辅助功能"中授权终端程序。

## 使用

```bash
# 查询联系人
./scripts/wechat_universal.sh contact "张三"

# 查看最近会话
./scripts/wechat_universal.sh sessions 10

# 查看聊天记录
./scripts/wechat_universal.sh history "张三" 50

# 搜索消息
./scripts/wechat_universal.sh search "关键词" "张三" 20

# 发送消息（仅 macOS）
./scripts/wechat_universal.sh send "张三" "您好"
```

## 兼容性

- **查询**：Windows、macOS、Linux
- **发送**：仅 macOS

## 分发

此 skill 使用相对路径，可直接分发给其他用户使用。