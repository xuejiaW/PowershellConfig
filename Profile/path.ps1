$pathSeparator = [IO.Path]::PathSeparator

if ($IsWindows) {
    $env:PSModulePath = "$HOME\Documents\PowerShell\Modules$pathSeparator$env:PSModulePath"
}
else {
    $env:PSModulePath = "$HOME/.config/powershell/Modules$pathSeparator$env:PSModulePath"

    $pathEntries = @(
        "$HOME/.local/bin"
        "$HOME/.cargo/bin"
        "/opt/homebrew/share/android-commandlinetools/emulator"
        "/opt/homebrew/bin"
        "/opt/homebrew/share/android-commandlinetools/build-tools/34.0.0"
        "$HOME/.dotnet/tools"
        "/usr/local/bin"
    )

    if ($env:JAVA_HOME) {
        $pathEntries = @((Join-Path $env:JAVA_HOME "bin")) + $pathEntries
    }

    $env:PATH = ($pathEntries + $env:PATH) -join $pathSeparator
}
