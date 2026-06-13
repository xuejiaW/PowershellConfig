$profileRoot = Join-Path $PSScriptRoot "Profile"

$profileParts = @(
    "env.ps1"
    "path.ps1"
    "prompt.ps1"
    "psreadline.ps1"
    "modules.ps1"
    "tools.ps1"
    "proxy.ps1"
    "secrets.ps1"
    "agent.ps1"
    "terminal.ps1"
    "local.ps1"
)

foreach ($part in $profileParts) {
    $script = Join-Path $profileRoot $part

    if (Test-Path -LiteralPath $script) {
        . $script
    }
}
