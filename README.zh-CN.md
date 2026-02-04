# Fish Claude Code API 切换器

[English](README.md) | 简体中文

🚀 一个强大的 Claude Code API 配置管理工具，支持多配置快速切换，包含命令行工具和 macOS 菜单栏集成。

## ✨ 功能特性

### 核心功能
- 🔄 **多配置管理** - 轻松管理多个 Claude Code API 配置文件
- ⚡ **快速切换** - 一键切换不同的 API 提供商
- 🎨 **双界面** - 命令行工具 + macOS 菜单栏集成
- 💾 **持久化存储** - 配置自动保存到 JSON 文件
- 🔐 **安全管理** - 支持 API Key 和 Auth Token

### 命令行工具
- `anthropic-switch` - 简洁的命令行界面
- `anthropic-ui` - 美观的 TUI 交互界面（基于 gum）

### SwiftBar 集成
- 📊 **菜单栏显示** - 实时显示当前配置
- 🔔 **切换通知** - 切换成功时显示系统通知
- 💰 **Token 监控** - 实时监控 API token 使用情况
- 🎯 **快捷操作** - 菜单栏快速访问所有功能

## 📸 截图

### 命令行界面
```
$ anthropic-switch list
Available profiles:
  * default (current)
    custom-provider
    another-profile
```

### TUI 界面
使用 `gum` 提供的美观交互式菜单。

### SwiftBar 菜单栏
在 macOS 菜单栏显示 `🤖 当前配置名`，点击可快速切换和管理配置。

## 📦 安装

### 依赖项

```bash
# 安装 Fish Shell（如果还没有）
brew install fish

# 安装 jq（JSON 处理，必需）
brew install jq

# 安装 gum（TUI 界面，推荐）
brew install gum

# 安装 SwiftBar（菜单栏集成，可选）
brew install swiftbar
```

### 快速安装

1. **克隆仓库**
```bash
git clone git@github.com:BBSQQ/fish-claude-code-api-switcher.git
cd fish-claude-code-api-switcher
```

2. **安装 Fish 函数**
```bash
# 创建函数目录（如果不存在）
mkdir -p ~/.config/fish/functions

# 复制函数文件
cp fish/functions/*.fish ~/.config/fish/functions/

# 重新加载 Fish
exec fish
```

3. **创建配置文件**
```bash
# 复制示例配置
cp .anthropic_profiles.example.json ~/.anthropic_profiles.json

# 编辑配置文件
nano ~/.anthropic_profiles.json
```

配置文件示例：
```json
{
  "profiles": {
    "官方API": {
      "ANTHROPIC_BASE_URL": "https://api.anthropic.com",
      "ANTHROPIC_API_KEY": "sk-ant-你的API密钥"
    },
    "第三方代理": {
      "ANTHROPIC_BASE_URL": "https://your-proxy.com/api",
      "ANTHROPIC_AUTH_TOKEN": "your-token"
    }
  },
  "current": "官方API"
}
```

4. **配置 Fish config**

编辑 `~/.config/fish/config.fish`，添加标记块：

```fish
# BEGIN ANTHROPIC_PROFILE_MANAGER - DO NOT EDIT MANUALLY
# Managed by anthropic-switch tool
# END ANTHROPIC_PROFILE_MANAGER
```

5. **安装 SwiftBar 插件（可选）**
```bash
# 复制插件
mkdir -p ~/Library/Application\ Support/SwiftBar/Plugins
cp swiftbar/*.sh ~/Library/Application\ Support/SwiftBar/Plugins/

# 设置执行权限
chmod +x ~/Library/Application\ Support/SwiftBar/Plugins/*.sh
```

## 🚀 使用方法

### 命令行工具

#### 基本命令

```bash
# 查看当前配置
anthropic-switch

# 列出所有配置
anthropic-switch list

# 切换配置
anthropic-switch 配置名

# 查看配置详情
anthropic-switch show 配置名
```

#### 管理配置

```bash
# 添加新配置
anthropic-switch add 新配置名

# 编辑配置
anthropic-switch edit 配置名

# 重命名配置
anthropic-switch rename 旧名称 新名称

# 删除配置
anthropic-switch delete 配置名
```

### TUI 交互界面

```bash
# 启动交互式界面
anthropic-ui
```

使用方向键选择菜单项，回车确认：
- 🔄 Switch Profile - 切换配置
- 📋 List All Profiles - 查看所有配置
- ➕ Add New Profile - 添加新配置
- ✏️  Edit Profile - 编辑配置
- 📝 Rename Profile - 重命名配置
- 🗑️  Delete Profile - 删除配置
- 🔍 Show Profile Details - 查看详情
- Exit - 退出

### SwiftBar 菜单栏

安装 SwiftBar 插件后：

1. 菜单栏会显示：`🤖 当前配置名`
2. 点击图标查看菜单：
   - 🔄 Switch Profile - 快速切换（带 ★ 标记当前配置）
   - 📋 List All Profiles - 在终端查看所有配置
   - 🔍 Show Profile Details - 查看具体配置详情
   - ➕ Add New Profile - 添加配置
   - ✏️  Edit Profile - 编辑配置
   - 📝 Rename Profile - 重命名
   - 🗑️  Delete Profile - 删除
   - 🔄 Refresh - 手动刷新
   - 🎨 Open Full UI - 打开完整 TUI 界面

3. 切换配置后会：
   - 自动更新环境变量
   - 修改 Fish 配置文件
   - 显示 macOS 通知确认

## 💰 Token 监控（可选）

`token-quota.5m.sh` 插件可以监控 API token 使用情况：

1. 编辑插件文件：
```bash
nano ~/Library/Application\ Support/SwiftBar/Plugins/token-quota.5m.sh
```

2. 修改 API 配置：
```bash
API_URL="你的API查询地址"
API_KEY="你的API密钥"
```

3. 菜单栏会显示：`💰 剩余百分比`
   - 绿色（≥50%）
   - 橙色（20-50%）
   - 红色（<20%）

## 🔧 高级配置

### 自定义 Fish 路径

如果 Fish 不在默认位置 `/opt/homebrew/bin/fish`：

```bash
# 查找 Fish 路径
which fish

# 编辑 SwiftBar 脚本，修改 FISH_PATH 变量
nano ~/Library/Application\ Support/SwiftBar/Plugins/anthropic.30s.sh
```

### 自定义刷新间隔

重命名 SwiftBar 插件文件：
- `anthropic.10s.sh` - 每 10 秒刷新
- `anthropic.30s.sh` - 每 30 秒刷新（默认）
- `anthropic.1m.sh` - 每 1 分钟刷新
- `anthropic.5m.sh` - 每 5 分钟刷新

### 自定义菜单栏图标

编辑 `anthropic.30s.sh` 第 38 行：
```bash
echo "🤖 $CURRENT"  # 将 🤖 改为你喜欢的图标
```

## 🐛 故障排除

### 问题：Fish 函数未找到

```bash
# 检查函数是否安装
ls ~/.config/fish/functions/anthropic-*.fish

# 如果文件存在，重新加载 Fish
exec fish
```

### 问题：切换配置后环境变量未更新

确保 `~/.config/fish/config.fish` 中有以下标记块：

```fish
# BEGIN ANTHROPIC_PROFILE_MANAGER - DO NOT EDIT MANUALLY
# END ANTHROPIC_PROFILE_MANAGER
```

然后重启 Fish：
```bash
exec fish
```

### 问题：SwiftBar 插件不显示

```bash
# 1. 检查文件权限
ls -la ~/Library/Application\ Support/SwiftBar/Plugins/anthropic*.sh

# 2. 添加执行权限
chmod +x ~/Library/Application\ Support/SwiftBar/Plugins/anthropic*.sh

# 3. 重启 SwiftBar
```

### 问题：gum 命令未找到

```bash
# 安装 gum
brew install gum

# 或者只使用 anthropic-switch（不需要 gum）
anthropic-switch list
```

## 📚 工作原理

### 配置切换流程

1. 读取 `~/.anthropic_profiles.json` 获取配置
2. 使用 `awk` 更新 `~/.config/fish/config.fish` 中的标记块
3. 使用 Fish 的 `set -Ux` 设置全局环境变量
4. 更新 JSON 文件中的 `current` 字段
5. 新开的 Fish shell 会自动使用新配置

### 环境变量

工具管理以下环境变量：
- `ANTHROPIC_BASE_URL` - API 基础地址
- `ANTHROPIC_AUTH_TOKEN` - 认证令牌（可选）
- `ANTHROPIC_API_KEY` - API 密钥（可选）

## 🤝 贡献

欢迎贡献代码、报告问题或提出建议！

1. Fork 本仓库
2. 创建特性分支：`git checkout -b feature/新功能`
3. 提交更改：`git commit -m '添加某某功能'`
4. 推送到分支：`git push origin feature/新功能`
5. 提交 Pull Request

## 📝 更新日志

### v1.0.0 (2026-02-04)
- ✨ 初始版本发布
- ✅ 支持多配置管理
- ✅ 命令行工具（anthropic-switch）
- ✅ TUI 界面（anthropic-ui）
- ✅ SwiftBar 集成
- ✅ Token 监控

## 📄 许可证

本项目采用 MIT 许可证 - 详见 [LICENSE](LICENSE) 文件

## 🙏 致谢

- [Fish Shell](https://fishshell.com/) - 友好的命令行 shell
- [jq](https://stedolan.github.io/jq/) - 命令行 JSON 处理器
- [gum](https://github.com/charmbracelet/gum/) - Shell 脚本的优雅 TUI 工具
- [SwiftBar](https://github.com/swiftbar/SwiftBar) - macOS 菜单栏工具

## 💬 支持

- 🐛 报告问题：[GitHub Issues](https://github.com/BBSQQ/fish-claude-code-api-switcher/issues)
- 💡 功能建议：[GitHub Discussions](https://github.com/BBSQQ/fish-claude-code-api-switcher/discussions)

---

用 ❤️ 为 Claude Code 用户打造
