param([switch]$Json, [switch]$OpenClient)

$ErrorActionPreference = "Continue"

function Q($cmd, $argList) {
  try { (& $cmd @argList 2>&1 | Out-String).Trim() } catch { "ERR: $($_.Exception.Message)" }
}

$exe = (Get-Command opencode -ErrorAction SilentlyContinue).Source
if (-not $exe) {
  $fallback = Join-Path $env:LOCALAPPDATA "Programs\ai.opencode.desktop\opencode-cli.exe"
  if (Test-Path -LiteralPath $fallback) { $exe = $fallback }
}

$out = [ordered]@{
  cliPath = $exe
  version = if ($exe) { Q $exe @("--version") } else { "not installed" }
  serviceUrl = if ($exe) { Q $exe @("service", "status") } else { "" }
  auth = if ($exe) { Q $exe @("auth", "list") } else { "" }
}

$free = if ($exe) { Q $exe @("models") }
$out.freeModels = if ($free) { ($free -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -like "*-free" }) } else { @() }

$out.statsToday = if ($exe) { Q $exe @("stats", "--days", "0", "--cost") } else { "" }
$out.statsAll = if ($exe) { Q $exe @("stats", "--all", "--cost") } else { "" }

if ($OpenClient) {
  try { Start-Process "opencode://" | Out-Null; $out.clientOpened = $true } catch { $out.clientOpened = $false }
}

if ($Json) {
  $out | ConvertTo-Json -Depth 4
  exit 0
}

"OpenCode CLI   : $($out.version)"
"路径            : $($out.cliPath)"
"后台服务        : $($out.serviceUrl)"
"登录状态        : $(if ($out.auth -match 'No authenticated') { '未登录（额度页看不到数字，需要先在客户端“连接提供商”登录 OpenCode Console）' } else { $out.auth -replace "`r?`n", ' ' })"
"免费模型（$($out.freeModels.Count) 个）:"
$out.freeModels | ForEach-Object { "  - $_" }
""
"本地消耗（今天）:"
$out.statsToday
""
"本地消耗（累计）:"
$out.statsAll
