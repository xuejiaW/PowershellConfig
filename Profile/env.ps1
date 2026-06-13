$secretsPath = Join-Path $PSScriptRoot "secrets.ps1"
if (Test-Path -LiteralPath $secretsPath) {
    . $secretsPath
}

if (-not $IsWindows) {
    $env:CLAUDE_CODE_DISABLE_AUTO_MEMORY = "0"
    $env:ANDROID_HOME = "$HOME/Library/Android/sdk"
    $env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
    $env:POSH_THEMES_PATH = "/opt/homebrew/opt/oh-my-posh/themes"
    $env:VISUAL = "nvim"
    $env:EDITOR = "nvim"
}

$env:JABBA_HOME = "$HOME/.jabba"
$javaHome = Join-Path $env:JABBA_HOME "jdk/openjdk@1.17.0/Contents/Home"

if (Test-Path -LiteralPath $javaHome) {
    $env:JAVA_HOME = $javaHome
}
