if (Get-Command Set-PSReadLineOption -ErrorAction SilentlyContinue) {
    $psReadLineOptions = (Get-Command Set-PSReadLineOption).Parameters
    $supportsVirtualTerminal = -not [Console]::IsOutputRedirected

    if ($supportsVirtualTerminal -and $psReadLineOptions.ContainsKey("PredictionSource")) {
        Set-PSReadLineOption -PredictionSource History
    }

    if ($supportsVirtualTerminal -and $psReadLineOptions.ContainsKey("PredictionViewStyle")) {
        Set-PSReadLineOption -PredictionViewStyle ListView
    }

    Set-PSReadLineOption -EditMode vi

    if ($supportsVirtualTerminal -and $psReadLineOptions.ContainsKey("Colors") -and $PSStyle) {
        Set-PSReadLineOption -Colors @{
            Command          = $PSStyle.Foreground.FromRgb(0xE5C07B)
            Parameter        = $PSStyle.Foreground.FromRgb(0x61AFEF)
            Default          = $PSStyle.Foreground.FromRgb(0xD7DAE0)
            Operator         = $PSStyle.Foreground.FromRgb(0x56B6C2)
            String           = $PSStyle.Foreground.FromRgb(0x98C379)
            Variable         = $PSStyle.Foreground.FromRgb(0xE06C75)
            Number           = $PSStyle.Foreground.FromRgb(0xD19A66)
            Type             = $PSStyle.Foreground.FromRgb(0xE5C07B)
            Comment          = $PSStyle.Foreground.FromRgb(0x7F848E)
            Keyword          = $PSStyle.Foreground.FromRgb(0xC678DD)
            Member           = $PSStyle.Foreground.FromRgb(0x56B6C2)
            InlinePrediction = $PSStyle.Foreground.FromRgb(0x7F848E)
        }
    }

    if ($IsWindows) {
        Set-PSReadLineKeyHandler -Chord "Ctrl+h" -Function BackwardKillWord
    }

    function OnViModeChange {
        if ($args[0] -eq "Command") {
            Write-Host -NoNewLine "`e[1 q"
        }
        else {
            Write-Host -NoNewLine "`e[5 q"
        }
    }

    if ($supportsVirtualTerminal -and $psReadLineOptions.ContainsKey("ViModeIndicator")) {
        Set-PSReadLineOption -ViModeIndicator Script -ViModeChangeHandler $Function:OnViModeChange
    }

    Set-PSReadLineKeyHandler -Chord Ctrl+Q, Ctrl+q -Function MenuComplete
}
