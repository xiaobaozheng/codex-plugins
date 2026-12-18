# codex-plugins

Codex 插件合集。

## opencode-free

把分析、总结、审阅、样板代码这类自包含的活丢给本机 OpenCode CLI 的免费模型跑，省 Codex 额度；同时能报出 OpenCode 的登录状态、免费模型清单和本地 token 消耗。

### 目录

- `plugins/opencode-free/.codex-plugin/plugin.json` — 插件清单（名称、图标、分类、默认提示词）
- `plugins/opencode-free/skills/opencode-free/SKILL.md` — 用法说明
- `plugins/opencode-free/skills/opencode-free/scripts/oc-status.ps1` — 版本、后台服务地址、登录状态、免费模型、今天与累计 token 消耗
- `plugins/opencode-free/skills/opencode-free/scripts/oc-free.ps1` — 把活交给免费模型跑

### 安装（两种）

作为本地市场：

```powershell
git clone https://github.com/<你的账号>/codex-plugins.git "$env:USERPROFILE\.codex\codex-plugins"
```

然后在 Codex 里把插件来源指向那个目录（或直接把 `plugins/opencode-free` 拷进 `%USERPROFILE%\.codex\local-marketplace\plugins`）。

### 用法

```powershell
& "$env:USERPROFILE\.codex\local-marketplace\plugins\opencode-free\skills\opencode-free\scripts\oc-status.ps1"
& "$env:USERPROFILE\.codex\local-marketplace\plugins\opencode-free\skills\opencode-free\scripts\oc-free.ps1" -PromptFile <提示文件> -Dir <仓库路径> [email protected]

### 注意

- OpenCode 的免费模型只能在 OpenCode 自己的进程里调；把 Codex 的 `model_providers` 指向它的网关会收到 403。
- 密码、凭证、机密数据不要写进提示词，免费模型可能留存或用于训练。
- 默认不自动批准工具权限；需要改文件时显式加 `-Auto`，完事自己 `git diff` 再审一遍。

## License

未声明。
