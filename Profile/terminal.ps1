function Rename-TerminalTitle {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Title
    )

    if (-not $Title -or $Title.Count -eq 0) {
        Write-Error "Usage: tit <title>"
        return
    }

    $text = $Title -join " "
    $esc = [char]27
    $bel = [char]7

    Write-Host -NoNewline "$esc]0;$text$bel"
}

function Rename-TmuxWindow {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Name
    )

    if (-not $Name -or $Name.Count -eq 0) {
        Write-Error "Usage: twin <window-name>"
        return
    }

    if (-not (Get-Command tmux -ErrorAction SilentlyContinue)) {
        Write-Error "tmux not found"
        return
    }

    tmux rename-window -- ($Name -join " ")
}

function Rename-TmuxSession {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        [string[]]$Name
    )

    if (-not $Name -or $Name.Count -eq 0) {
        Write-Error "Usage: tsess <session-name>"
        return
    }

    if (-not (Get-Command tmux -ErrorAction SilentlyContinue)) {
        Write-Error "tmux not found"
        return
    }

    tmux rename-session -- ($Name -join " ")
}

Set-Alias -Name tit -Value Rename-TerminalTitle -Force
Set-Alias -Name twin -Value Rename-TmuxWindow -Force
Set-Alias -Name tsess -Value Rename-TmuxSession -Force

function Update-WezTermWorkingDirectory {
    try {
        $location = $ExecutionContext.SessionState.Path.CurrentFileSystemLocation
        if (-not $location) {
            return
        }

        $path = $location.ProviderPath
        if ([String]::IsNullOrWhiteSpace($path)) {
            return
        }

        $uriBuilder = [System.UriBuilder]::new()
        $uriBuilder.Scheme = "file"
        $uriBuilder.Host = [System.Net.Dns]::GetHostName()
        $uriBuilder.Path = $path

        $esc = [char]27
        $bel = [char]7
        [Console]::Write("$esc]7;$($uriBuilder.Uri.AbsoluteUri)$bel")
    }
    catch {
        # Prompt rendering should never fail because cwd reporting failed.
    }
}

if ($Host.Name -eq "ConsoleHost" -and $env:WEZTERM_PANE -and -not $env:TMUX -and -not $script:__WezTermCwdPromptHookInstalled) {
    $script:__WezTermOriginalPrompt = $function:prompt

    function global:prompt {
        Update-WezTermWorkingDirectory
        & $script:__WezTermOriginalPrompt
    }

    $script:__WezTermCwdPromptHookInstalled = $true
}
