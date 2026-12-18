---
name: opencode-free
description: Delegate self-contained analysis, summarization, review, or boilerplate work to the local OpenCode CLI so it runs on OpenCode free-model quota, and report OpenCode login state, free model list, and local token usage. Use when the user asks to use OpenCode, save Codex quota, or check OpenCode 额度/用量.
---

# OpenCode 免费额度

OpenCode 的免费模型只能在 OpenCode 自己的进程里调。不要把 Codex 的 `model_providers` 指向它的网关，外部会收到 403。正确做法是把 `opencode` 当子进程跑。

本插件带的两个脚本：

- `scripts/oc-status.ps1` — 版本、后台服务地址、登录状态、免费模型清单、今天和累计的 token 消耗。加 `-OpenClient` 会顺手把 OpenCode 客户端拉起来（`opencode://`）。`-Json` 输出机器可读版本。
- `scripts/oc-free.ps1` — 把活交给免费模型跑。

脚本用相对自己位置的路径解析，插件目录和缓存目录都能用。直接写全集路径：

```powershell
& "$env:USERPROFILE\.codex\local-marketplace\plugins\opencode-free\skills\opencode-free\scripts\oc-status.ps1"
```

## 查额度

先跑 `oc-status.ps1`。真正的剩余额度（OpenCode Go 额度、Console 预算）命令行拿不到，只有客户端里有：在客户端命令面板搜“查看用量”。如果 `auth list` 为空，说明没登录 Console，额度页只会显示未登录，要先点“连接提供商”登录。

## 派活给免费模型

```powershell
& "$env:USERPROFILE\.codex\local-marketplace\plugins\opencode-free\skills\opencode-free\scripts\oc-free.ps1" -Prompt "<task>" -Dir "<repo path>"
```

长提示写成临时文件：`-PromptFile "<prompt file>"`。

默认模型 `opencode/deepseek-v4.1-flash-free`。不可用时列免费模型换一个（ID 以 `-free` 结尾）：

```powershell
opencode models | Select-String free
```

## 适合派什么活

- 解释陌生代码、库、仓库结构。
- 总结 diff、日志、长文档。
- 写测试、注释、提交信息、样板代码。
- 给审阅意见做第二意见。

密码、凭证、机密数据不要放进提示词，免费模型可能留存或用于训练。

## 安全

默认不自动批准工具权限。需要改文件时得到用户同意后加 `-Auto`，完事自己 `git diff` 再审一遍并跑测试。不要让 OpenCode 提交或推送。

回报结果时要说清是 OpenCode 输出的，事实和代码改动要自己核验。
