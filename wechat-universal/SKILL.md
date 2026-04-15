---
name: wechat-universal
description: 跨平台微信工具集。整合 wechat-cli 查询能力与 macOS 桌面微信发送能力。通过 wechat-cli 提供微信会话、聊天记录、关键词搜索、联系人、群成员、导出、收藏、增量新消息、统计和未读会话能力，并在 macOS 具备辅助功能权限时直接控制桌面 WeChat 发送短消息。适用场景包括但不限于：查看最近聊天、搜索某句话、查看某人最近说了什么、导出聊天记录、查联系人、看群成员、查看收藏、检查未读和增量消息、发送消息。当用户提到「微信」「wechat」「聊天记录」「联系人」「群成员」「未读」「收藏」「发送消息」时优先使用本 skill。
metadata:
  openclaw:
    requires:
      bins:
        - wechat-cli
      platforms:
        - darwin
    emoji: "💬"
---

# WeChat Universal

WeChat Agent 助手。帮助用户通过 `wechat-cli` 查询和整理微信数据，包括会话、聊天记录、搜索、联系人、群成员、收藏、未读、增量消息、导出和统计。在 macOS 环境下还支持桌面自动化发送消息。

跨用户通用的微信工具集，整合两类能力：
- `wechat-cli`：查询微信数据（跨平台）
- `WeChat + AppleScript + cliclick`：桌面自动化发送消息（仅 macOS）

## 何时使用

当用户提到以下意图时使用：
- 查微信联系人、最近会话、聊天记录、未读、群成员、收藏、导出、搜索
- 直接打开桌面微信给某个联系人发送一句话
- 先确认联系人，再发送消息

## 能力边界

可以做：
- 搜索联系人
- 查看最近会话、未读、增量消息、聊天记录、群成员、收藏
- 按关键词搜索消息
- 导出聊天记录
- 统计分析聊天数据
- 在 macOS 权限齐备时控制桌面微信发送短消息

不能稳定保证：
- 批量群发
- 复杂富文本编辑
- 100% 获取微信桌面发送回执
- 在未开启辅助功能权限时强行桌面自动化

## 必须遵循的选择逻辑

1. 只查询数据时，优先使用 `wechat-cli`。
2. 需要发送消息时，先用 `wechat-cli contacts --query` 确认联系人。
3. 联系人确认后，再走桌面自动化发送。
4. 如缺少桌面权限，明确告知用户先开启权限，不要假装已发送。

## 安装与初始化

### 安装 wechat-cli

每次使用前，**必须先确保系统中存在 `wechat-cli` 命令，然后再执行任何 wechat-cli 命令**。

**第一步：检查 wechat-cli 是否可用**
```bash
command -v wechat-cli
```

如果 `wechat-cli` 不可用，提示用户先安装，然后停止执行后续命令。安装方式仅支持以下两种：

```bash
pip install wechat-cli
```

或：

```bash
npm install -g @canghe_ai/wechat-cli
```

**第二步：确认命令存在后，再执行后续 wechat-cli 命令。**

### 初始化配置

首次使用或配置缺失时，先初始化：

```bash
wechat-cli init
```

可选参数：

```bash
wechat-cli init --db-dir <微信数据目录>
wechat-cli init --force
```

如需指定配置文件，可在任意命令后追加：

```bash
--config <config.json路径>
```

适用场景：
- 首次初始化 wechat-cli
- 配置丢失或需要重新提取密钥
- 使用非默认配置文件

### macOS 桌面发送前置条件

发送前检查：

```bash
command -v osascript
command -v cliclick
osascript -e 'tell application "System Events" to return UI elements enabled'
ls -d /Applications/WeChat.app ~/Applications/WeChat.app 2>/dev/null || true
```

通过标准：
- `osascript` 存在
- `cliclick` 存在
- UI scripting 返回 `true`
- 微信桌面版已安装

如果 `cliclick` 缺失，可安装：

```bash
brew install cliclick
```

如果 UI scripting 为 `false`，让用户到：
- 系统设置 → 隐私与安全性 → 辅助功能
- 给实际运行宿主程序授权，例如 Terminal、iTerm、Warp、node 或 OpenClaw 宿主进程
- 授权后重启相关程序，再复查

## 会话与未读

**最近会话列表**
```bash
wechat-cli sessions
wechat-cli sessions --limit 10
wechat-cli sessions --format text
```

参数：
- `--limit`：返回会话数量
- `--format [json|text]`：输出格式

**未读会话**
```bash
wechat-cli unread
wechat-cli unread --limit 10
wechat-cli unread --format text
```

参数：
- `--limit`：返回会话数量
- `--format [json|text]`：输出格式

**增量新消息**
```bash
wechat-cli new-messages
wechat-cli new-messages --format text
```

参数：
- `--format [json|text]`：输出格式

说明：
- 首次调用返回当前未读消息并记录状态
- 后续调用仅返回新增消息
- 状态文件位于 `~/.wechat-cli/last_check.json`
- 删除状态文件可重置增量游标

适用场景：
- 先列出最近聊天对象
- 先看未读会话，再决定查看谁的消息
- 查询"自上次检查以来"的增量消息

## 消息检索

**查看某个联系人或群聊的聊天记录**
```bash
wechat-cli history "<聊天名>"
wechat-cli history "<聊天名>" --limit 100 --offset 50
wechat-cli history "<聊天名>" --start-time "2026-04-01" --end-time "2026-04-02"
wechat-cli history "<聊天名>" --type image --media --format text
```

参数：
- `CHAT_NAME`：联系人名、备注名或群名
- `--limit`：返回消息数量
- `--offset`：分页偏移量
- `--start-time` / `--end-time`：时间范围，格式 `YYYY-MM-DD [HH:MM[:SS]]`
- `--format [json|text]`：输出格式
- `--type [text|image|voice|video|sticker|location|link|file|call|system]`：消息类型过滤
- `--media`：解析媒体文件路径

**按关键词搜索消息**
```bash
wechat-cli search "<关键词>"
wechat-cli search "<关键词>" --chat "<群名>"
wechat-cli search "<关键词>" --chat "<群A>" --chat "<群B>"
wechat-cli search "<关键词>" --start-time "2026-04-01" --limit 50 --format text
```

参数：
- `KEYWORD`：搜索关键词
- `--chat`：限定聊天对象，可多次传入
- `--start-time` / `--end-time`：时间范围
- `--limit`：返回数量，最大 500
- `--offset`：分页偏移量
- `--format [json|text]`：输出格式
- `--type [text|image|voice|video|sticker|location|link|file|call|system]`：消息类型过滤

适用场景：
- 看某个人或某个群最近说了什么
- 全局搜索某个关键词
- 在指定群里检索某个话题
- 按时间窗口排查消息

## 联系人与群成员

**搜索联系人或查看联系人详情**
```bash
wechat-cli contacts
wechat-cli contacts --query "李"
wechat-cli contacts --detail "张三"
wechat-cli contacts --detail "wxid_xxx" --format text
```

参数：
- `--query`：搜索关键词，匹配昵称、备注、wxid
- `--detail`：查看联系人详情，可传昵称、备注或 wxid
- `--limit`：返回数量
- `--format [json|text]`：输出格式

**查看群成员列表**
```bash
wechat-cli members "<群名>"
wechat-cli members "<群名>" --format text
```

参数：
- `GROUP_NAME`：群聊名称
- `--format [json|text]`：输出格式

适用场景：
- 模糊查找联系人
- 查看联系人详情
- 查看某个群的成员组成

## 导出与收藏

**导出聊天记录**
```bash
wechat-cli export "<聊天名>" --format markdown
wechat-cli export "<聊天名>" --format txt --output chat.txt
wechat-cli export "<聊天名>" --start-time "2026-04-01" --limit 1000
```

参数：
- `CHAT_NAME`：联系人名或群名
- `--format [markdown|txt]`：导出格式
- `--output`：输出文件路径；不传时输出到 stdout
- `--start-time` / `--end-time`：时间范围
- `--limit`：导出消息数量

**查看微信收藏**
```bash
wechat-cli favorites
wechat-cli favorites --type article
wechat-cli favorites --query "计算机网络"
wechat-cli favorites --limit 5 --format text
```

参数：
- `--limit`：返回数量
- `--type [text|image|article|card|video]`：按收藏类型过滤
- `--query`：关键词搜索
- `--format [json|text]`：输出格式

适用场景：
- 导出聊天记录归档或分享
- 搜索某篇收藏文章或某个收藏内容

## 统计分析

```bash
wechat-cli stats "<聊天名>"
wechat-cli stats "<聊天名>" --start-time "2026-04-01" --end-time "2026-04-03"
wechat-cli stats "<聊天名>" --format text
```

参数：
- `CHAT_NAME`：联系人名或群名
- `--start-time` / `--end-time`：时间范围
- `--format [json|text]`：输出格式

适用场景：
- 分析某个群或联系人在一段时间内的活跃度
- 快速查看聊天统计摘要

## 常见工作流

**工作流 1：先找会话，再看聊天记录**
```bash
# 1. 先列出最近会话
wechat-cli sessions --limit 20

# 2. 再查看某个联系人或群的最近消息
wechat-cli history "AI交流群" --limit 50
```

**工作流 2：先搜索关键词，再看上下文**
```bash
# 1. 先全局或在指定群搜索关键词
wechat-cli search "Claude" --chat "AI交流群" --limit 20

# 2. 再查看该群最近消息或指定时间范围消息
wechat-cli history "AI交流群" --start-time "2026-04-01" --end-time "2026-04-02"
```

**工作流 3：先看未读/增量，再决定是否导出**
```bash
# 1. 查看未读会话
wechat-cli unread --limit 10

# 2. 查看新增消息
wechat-cli new-messages --format text

# 3. 如需归档，再导出指定聊天记录
wechat-cli export "项目群" --format markdown
```

## 自然语言路由建议

当用户提出以下意图时，优先映射到对应命令：

- "最近有哪些聊天 / 最近联系人 / 最近会话" → `sessions`
- "看某个人 / 某个群最近说了什么" → `history`
- "搜一下某个关键词 / 某句话" → `search`
- "找联系人 / 查联系人详情" → `contacts`
- "看某个群有哪些人" → `members`
- "把聊天记录导出来" → `export`
- "查微信收藏" → `favorites`
- "看看新消息 / 增量消息" → `new-messages`
- "分析一下某个群最近活跃度 / 统计" → `stats`
- "有哪些未读会话" → `unread`
- "先初始化 / 配置 wechat-cli" → `init`

## 发送消息的推荐流程

当用户要求"给某某发送消息"时：

1. 先运行：
```bash
wechat-cli contacts --query "目标名" --format text
```
2. 若能唯一确认联系人，再调用桌面发送脚本。
3. 若查到多个候选，先让用户确认具体联系人。
4. 若查不到联系人，如实告知，不要盲发。

发送流程：
1. 激活微信
2. `Command+F` 打开搜索
3. 剪贴板粘贴联系人名称
4. 回车进入聊天
5. 剪贴板粘贴消息
6. 回车发送

关键经验：
- 组合键优先用 AppleScript 的 `keystroke ... using command down`
- 中文输入优先用剪贴板 + `Command+V`
- 不要依赖 `cliclick t:'中文'`
- 不要依赖 `cliclick` 发送复杂组合键

## 统一脚本

使用相对路径的统一脚本：

```bash
# 获取 skill 目录
SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# 查询联系人
"$SKILL_DIR/scripts/wechat_universal.sh" contact "张三"

# 发送消息
"$SKILL_DIR/scripts/wechat_universal.sh" send "张三" "您好"

# 查看最近会话
"$SKILL_DIR/scripts/wechat_universal.sh" sessions 10

# 查看未读
"$SKILL_DIR/scripts/wechat_universal.sh" unread 10

# 查看聊天记录
"$SKILL_DIR/scripts/wechat_universal.sh" history "张三" 50

# 搜索消息
"$SKILL_DIR/scripts/wechat_universal.sh" search "关键词" "张三" 20

# 查看群成员
"$SKILL_DIR/scripts/wechat_universal.sh" members "AI交流群"

# 查看收藏
"$SKILL_DIR/scripts/wechat_universal.sh" favorites 10
```

## 桌面发送脚本核心逻辑

```applescript
tell application "WeChat" to activate
delay 1.2
tell application "System Events"
  tell process "WeChat"
    set frontmost to true
    keystroke "f" using command down
    delay 1
    set the clipboard to "张三"
    keystroke "v" using command down
    delay 1
    key code 36
    delay 1.5
    set the clipboard to "您好"
    keystroke "v" using command down
    delay 0.8
    key code 36
  end tell
end tell
```

## Rules

- 每次使用前先确认 `wechat-cli` 命令存在；如果不存在，停止并提示用户安装，不要继续执行。
- 如果不知道精确聊天名，不要猜，先用 `sessions` 或 `contacts` 查找。
- `new-messages` 是带状态的增量读取，不要把它当成稳定的全量查询。
- `export --output` 会写文件；除非用户明确要求落盘，否则优先直接输出到 stdout。
- 含中文、空格或特殊字符的 `CHAT_NAME`、`GROUP_NAME`、关键词应保留引号。
- 时间参数建议使用 `YYYY-MM-DD` 或 `YYYY-MM-DD HH:MM:SS` 格式。
- 不要编造未查询到的联系人、群名、消息内容或统计结果。