[Console]::OutputEncoding = [Text.Encoding]::Utf8

if ($IsWindows) {
    chcp 65001 > $null
}

if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH/paradox.omp.json" | Invoke-Expression
}
