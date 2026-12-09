function Install-PsmuxPlugins {
    $ErrorActionPreference = 'Stop'
    $configRoot = Split-Path -Parent $PSScriptRoot

    & (Join-Path $PSScriptRoot 'download-defaults.ps1')
    if (-not $?) {
        throw 'Downloading the Nerd Font window-name defaults failed.'
    }

    & (Join-Path $configRoot 'plugins\ppm\scripts\install_plugins.ps1')
    if (-not $?) {
        throw 'PPM plugin installation failed.'
    }

    & (Join-Path $PSScriptRoot 'window-icon.ps1') -Install
}

Install-PsmuxPlugins
