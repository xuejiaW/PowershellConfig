[CmdletBinding()]
param(
    [string]$Destination = (Join-Path $PSScriptRoot ".." "Modules"),
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$moduleVersions = @(
    @{ Name = "ColoredText"; RequiredVersion = "1.0.6" }
    @{ Name = "Environment"; RequiredVersion = "1.1.0" }
    @{ Name = "PSAdbHelper"; RequiredVersion = "0.0.2" }
    @{ Name = "PSGitAlias"; RequiredVersion = "0.0.3" }
    @{ Name = "PSReadLine"; RequiredVersion = "2.4.2" }
    @{ Name = "Posh-SSH"; RequiredVersion = "3.2.4" }
    @{ Name = "PowerShellForGitHub"; RequiredVersion = "0.17.0" }
    @{ Name = "Tree"; RequiredVersion = "1.0.1" }
    @{ Name = "posh-git"; RequiredVersion = "1.1.0" }
)

$destinationPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
New-Item -ItemType Directory -Path $destinationPath -Force | Out-Null

if (-not (Get-Command Save-Module -ErrorAction SilentlyContinue)) {
    throw "Save-Module was not found. Install or import PowerShellGet first."
}

if (-not (Get-PackageProvider -Name NuGet -ListAvailable -ErrorAction SilentlyContinue)) {
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Scope CurrentUser -Force | Out-Null
}

if (-not (Get-PSRepository -Name PSGallery -ErrorAction SilentlyContinue)) {
    Register-PSRepository -Default
}

foreach ($module in $moduleVersions) {
    $modulePath = Join-Path $destinationPath $module.Name
    $versionPath = Join-Path $modulePath $module.RequiredVersion

    if ((Test-Path -LiteralPath $versionPath) -and -not $Force) {
        Write-Host "Skipping $($module.Name) $($module.RequiredVersion)"
        continue
    }

    Write-Host "Saving $($module.Name) $($module.RequiredVersion)"

    $saveParams = @{
        Name            = $module.Name
        RequiredVersion = $module.RequiredVersion
        Path            = $destinationPath
        Repository      = "PSGallery"
        ErrorAction     = "Stop"
    }

    if ($Force) {
        $saveParams.Force = $true
    }

    Save-Module @saveParams
}

Write-Warning "Microsoft.PowerToys.Configure is not restored by this script. It is provided by PowerToys."
