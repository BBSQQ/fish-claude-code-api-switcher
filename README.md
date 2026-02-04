# Fish Claude Code API Switcher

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

## 📦 安装

### 依赖项

```bash
# 安装 Fish Shell（如果还没有）
brew install fish

# 安装 jq（JSON 处理）
brew install jq

# 安装 gum（TUI 界面，可选）
brew install gum

# 安装 SwiftBar（菜单栏集成，可选）
brew install swiftbar
```

### 安装脚本

1. **克隆仓库**
```bash
git clone git@github.com:BBSQQ/fish-claude-code-api-switcher.git
cd fish-claude-code-api-switcher
```

2. **安装 Fish 函数**
```bash
# 复制函数到 Fish 配置目录
cp fish/functions/*.fish ~/.config/fish/functions/

# 重新加载 Fish 配置
exec fish
```

3. **创建配置文件**
```bash
# 复制示例配置文件
cp .anthropic_profiles.example.json ~/.anthropic_profiles.json

# 编辑配置文件，添加你的 API 信息
nano ~/.anthropic_profiles.json
```

4. **配置 Fish config.fish**

在 `~/.config/fish/config.fish` 中添加以下标记块：

```fish
# BEGIN ANTHROPIC_PROFILE_MANAGER - DO NOT EDIT MANUALLY
# Managed by anthropic-switch tool
# END ANTHROPIC_PROFILE_MANAGER
```

5. **安装 SwiftBar 插件（可选）**
```bash
# 复制插件到 SwiftBar 目录
cp swiftbar/*.sh ~/Library/Application\ Support/SwiftBar/Plugins/

# 设置执行权限
chmod +x ~/Library/Application\ Support/SwiftBar/Plugins/*.sh

# 编辑 token-quota.5m.sh，填入你的 API 信息（如果需要）
nano ~/Library/Application\ Support/SwiftBar/Plugins/token-quota.5m.sh
```

## 🚀 使用方法

### 命令行使用

#### anthropic-switch（命令行工具）

```bash
# 显示当前配置
anthropic-switch

# 列出所有配置
anthropic-switch list

# 切换到指定配置
anthropic-switch <profile-name>

# 查看配置详情
anthropic-switch show <profile-name>

# 添加新配置
anthropic-switch add <profile-name>

# 编辑配置
anthropic-switch edit <profile-name>

# 重命名配置
anthropic-switch rename <old-name> <new-name>

# 删除配置
anthropic-switch delete <profile-name>
```

#### anthropic-ui（TUI 界面）

```bash
# 启动交互式界面
anthropic-ui
```

然后通过菜单选择操作：
- 🔄 Switch Profile - 切换配置
- 📋 List All Profiles - 列出所有配置
- ➕ Add New Profile - 添加新配置
- ✏️  Edit Profile - 编辑配置
- 📝 Rename Profile - 重命名配置
- 🗑️  Delete Profile - 删除配置
- 🔍 Show Profile Details - 查看配置详情

### SwiftBar 使用

安装后，SwiftBar 会在菜单栏显示：`🤖 <当前配置名>`

点击菜单图标可以：
- 快速切换配置
- 查看配置详情
- 管理配置（添加/编辑/删除）
- 查看 Token 使用情况（如果配置了 token-quota 插件）

## 📝 配置文件格式

`~/.anthropic_profiles.json`:

```json
{
  "profiles": {
    "default": {
      "ANTHROPIC_BASE_URL": "https://api.anthropic.com",
      "ANTHROPIC_API_KEY": "your-api-key-here"
    },
    "custom-provider": {
      "ANTHROPIC_BASE_URL": "https://your-provider.com/api",
      "ANTHROPIC_AUTH_TOKEN": "your-auth-token"
    }
  },
  "current": "default"
}
```

### 字段说明

- `ANTHROPIC_BASE_URL` - API 基础 URL（必需）
- `ANTHROPIC_API_KEY` - API Key（可选）
- `ANTHROPIC_AUTH_TOKEN` - 认证 Token（可选）
- **注意**：`ANTHROPIC_API_KEY` 和 `ANTHROPIC_AUTH_TOKEN` 至少需要提供一个

## 🔧 高级配置

### 自定义 SwiftBar 刷新间隔

重命名插件文件以更改刷新间隔：
- `anthropic.10s.sh` - 每 10 秒
- `anthropic.30s.sh` - 每 30 秒（默认）
- `anthropic.1m.sh` - 每 1 分钟
- `anthropic.5m.sh` - 每 5 分钟

### Fish Shell 路径

如果你的 Fish 安装在非默认位置，需要更新 SwiftBar 脚本中的 `FISH_PATH` 变量：

```bash
# 查找 Fish 路径
which fish

# 编辑 SwiftBar 脚本
nano ~/Library/Application\ Support/SwiftBar/Plugins/anthropic.30s.sh
```

## 🐛 故障排除

### Fish 函数未找到

```bash
# 检查函数是否安装
ls ~/.config/fish/functions/anthropic-*.fish

# 重新加载 Fish
exec fish
```

### 配置切换后环境变量未更新

```bash
# 检查 Fish 配置中是否有标记块
grep "ANTHROPIC_PROFILE_MANAGER" ~/.config/fish/config.fish

# 手动重启 Fish
exec fish
```

### SwiftBar 插件未显示

```bash
# 检查脚本权限
ls -la ~/Library/Application\ Support/SwiftBar/Plugins/anthropic*.sh

# 设置执行权限
chmod +x ~/Library/Application\ Support/SwiftBar/Plugins/anthropic*.sh

# 检查 SwiftBar 日志
```

## 📚 项目结构

```
fish-claude-code-api-switcher/
├── fish/
│   └── functions/
│       ├── anthropic-switch.fish  # 命令行工具
│       └── anthropic-ui.fish      # TUI 界面
├── swiftbar/
│   ├── anthropic.30s.sh           # SwiftBar 主插件
│   ├── anthropic-helper.sh        # SwiftBar 辅助脚本
│   └── token-quota.5m.sh          # Token 监控插件
├── .anthropic_profiles.example.json # 配置文件示例
├── .gitignore
├── LICENSE
└── README.md
```

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

## 🙏 致谢

- [Fish Shell](https://fishshell.com/) - 友好的命令行 shell
- [jq](https://stedolan.github.io/jq/) - 轻量级 JSON 处理器
- [gum](https://github.com/charmbracelet/gum) - 优雅的终端 UI 工具
- [SwiftBar](https://github.com/swiftbar/SwiftBar) - macOS 菜单栏管理工具

## 📞 联系方式

如有问题或建议，请通过 GitHub Issues 联系。

---

Made with ❤️ for Claude Code users
