if ($IsMacOS) {
    $global:YaziBin = "/opt/homebrew/bin/yazi"

    function yazi {
        $oldPwd = $env:PWD
        $env:PWD = $PWD.Path

        try {
            & $global:YaziBin @args
        }
        finally {
            $env:PWD = $oldPwd
        }
    }
}

function y {
    $tmp = (New-TemporaryFile).FullName

    try {
        yazi @args --cwd-file="$tmp"

        $cwd = Get-Content -Path $tmp -Encoding UTF8
        if (-not [String]::IsNullOrEmpty($cwd) -and $cwd -ne $PWD.Path) {
            Set-Location -LiteralPath (Resolve-Path -LiteralPath $cwd).Path
        }
    }
    finally {
        Remove-Item -Path $tmp -ErrorAction SilentlyContinue
    }
}

function ya {
    y @args
}

function Invoke-NvimClipboardDraft {
    [CmdletBinding()]
    param()

    if (-not (Get-Command nvim -ErrorAction SilentlyContinue)) {
        Write-Error "nvim not found"
        return
    }

    if (-not (Get-Command Set-Clipboard -ErrorAction SilentlyContinue)) {
        Write-Error "Set-Clipboard not found"
        return
    }

    $tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("nvim-clipboard-{0}" -f [guid]::NewGuid().ToString("N"))
    $draftFile = Join-Path $tempDir "draft.md"
    $sessionFile = Join-Path $tempDir "clipquit.vim"

    try {
        $null = New-Item -ItemType Directory -Path $tempDir -Force
        $null = New-Item -ItemType File -Path $draftFile -Force

        $vimDraftFile = ($draftFile -replace "\\", "/") -replace "'", "''"

        @"
let g:clipboard_draft_file = '$vimDraftFile'

function! s:ClipQuit() abort
  execute 'silent! write! ' . fnameescape(g:clipboard_draft_file)
  qall!
endfunction

command! ClipQuit call <SID>ClipQuit()
nnoremap <silent> <C-Z> :<C-U>call <SID>ClipQuit()<CR>
inoremap <silent> <C-Z> <Esc>:<C-U>call <SID>ClipQuit()<CR>
xnoremap <silent> <C-Z> <Esc>:<C-U>call <SID>ClipQuit()<CR>

setlocal noswapfile
"@ | Set-Content -LiteralPath $sessionFile -Encoding utf8

        Push-Location -LiteralPath $tempDir

        try {
            & nvim -n -S $sessionFile $draftFile
        }
        finally {
            Pop-Location
        }

        $content = Get-Content -LiteralPath $draftFile -Raw -ErrorAction SilentlyContinue
        if ($null -eq $content) {
            $content = ""
        }

        Set-Clipboard -Value $content
    }
    finally {
        if (Test-Path -LiteralPath $tempDir) {
            Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

Set-Alias -Name nn -Value Invoke-NvimClipboardDraft -Force

function Invoke-RsyncProgress {
    rsync -ah --progress @args
}

New-Alias -Name rs -Value Invoke-RsyncProgress -Force

function Invoke-YaziVolumes {
    yazi "/Volumes" @args
}

New-Alias -Name yv -Value Invoke-YaziVolumes -Force

function brewp {
    Set-Proxy
    brew @args
    Remove-Proxy
}

$global:DocfxBin = "$HOME/.dotnet/tools/docfx"

function docfx {
    try {
        brew unlink mono 2>&1 | Out-Null
        & $global:DocfxBin @args
    }
    finally {
        brew link mono 2>&1 | Out-Null
    }
}

function jabbap {
    Set-Proxy
    jabba @args
    Remove-Proxy
}

if (Get-Command "dotnet-suggest" -ErrorAction SilentlyContinue) {
    $availableToComplete = (dotnet-suggest list) | Out-String
    $availableToCompleteArray = $availableToComplete.Split([Environment]::NewLine, [System.StringSplitOptions]::RemoveEmptyEntries)

    if ($availableToCompleteArray.Count -gt 0) {
        Register-ArgumentCompleter -Native -CommandName $availableToCompleteArray -ScriptBlock {
            param($wordToComplete, $commandAst, $cursorPosition)

            $fullpath = (Get-Command $commandAst.CommandElements[0]).Source
            $arguments = $commandAst.Extent.ToString().Replace('"', '\"')

            dotnet-suggest get -e $fullpath --position $cursorPosition -- "$arguments" | ForEach-Object {
                [System.Management.Automation.CompletionResult]::new($_, $_, "ParameterValue", $_)
            }
        }
    }
}

$env:DOTNET_SUGGEST_SCRIPT_VERSION = "1.0.2"

if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}
