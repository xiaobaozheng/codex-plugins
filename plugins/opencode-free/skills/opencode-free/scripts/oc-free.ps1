param(
  [Parameter(Position = 0)]
  [string]$Prompt,

  [string]$PromptFile,

  [string]$Model = "opencode/deepseek-v4.1-flash-free",

  [string]$Dir = (Get-Location).Path,

  [string]$Session,

  [switch]$Continue,

  [switch]$Auto,

  [ValidateSet("default", "json")]
  [string]$Format = "default"
)

$ErrorActionPreference = "Stop"

$opencode = Get-Command opencode -ErrorAction SilentlyContinue
if ($opencode) {
  $exe = $opencode.Source
} else {
  $fallback = Join-Path $env:LOCALAPPDATA "Programs\ai.opencode.desktop\opencode-cli.exe"
  if (Test-Path -LiteralPath $fallback) {
    $exe = $fallback
  } else {
    throw "opencode not found. Install OpenCode Desktop, or run: npm install -g @opencode/cli"
  }
}

if ($PromptFile) {
  $text = Get-Content -LiteralPath $PromptFile -Raw
} elseif ($Prompt) {
  $text = $Prompt
} else {
  throw "Provide -Prompt or -PromptFile."
}

$cliArgs = @("run", "--model", $Model, "--format", $Format)

if ($Session) {
  $cliArgs += @("--session", $Session)
} elseif ($Continue) {
  $cliArgs += "--continue"
}

if ($Auto) {
  $cliArgs += "--auto"
}

Push-Location -LiteralPath $Dir
try {
  $text | & $exe @cliArgs
  $code = $LASTEXITCODE
} finally {
  Pop-Location
}
exit $code
