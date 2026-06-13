function Set-Proxy {
    $proxy = if ($env:POWERSHELL_PROFILE_PROXY) { $env:POWERSHELL_PROFILE_PROXY } else { "http://127.0.0.1:7890" }

    $env:ALL_PROXY = $proxy
    $env:HTTP_PROXY = $proxy
    $env:HTTPS_PROXY = $proxy

    git config --global https.proxy $proxy
    git config --global http.proxy $proxy
}

function Set-Proxy-AI {
    $proxy = if ($env:POWERSHELL_PROFILE_AI_PROXY) { $env:POWERSHELL_PROFILE_AI_PROXY } else { "http://127.0.0.1:7895" }

    $env:ALL_PROXY = $proxy
    $env:HTTP_PROXY = $proxy
    $env:HTTPS_PROXY = $proxy
}

function Remove-Proxy {
    Remove-Item Env:ALL_PROXY -ErrorAction SilentlyContinue
    Remove-Item Env:HTTPS_PROXY -ErrorAction SilentlyContinue
    Remove-Item Env:HTTP_PROXY -ErrorAction SilentlyContinue

    git config --global --unset http.proxy
    git config --global --unset https.proxy
}

foreach ($alias in @(
        @{ Name = "sp"; Value = "Set-Proxy" }
        @{ Name = "spa"; Value = "Set-Proxy-AI" }
        @{ Name = "rp"; Value = "Remove-Proxy" }
    )) {
    if (Get-Alias -Name $alias.Name -ErrorAction SilentlyContinue) {
        Set-Item -LiteralPath "Alias:$($alias.Name)" -Value $alias.Value -Force
    }
    else {
        New-Alias -Name $alias.Name -Value $alias.Value -Force
    }
}
