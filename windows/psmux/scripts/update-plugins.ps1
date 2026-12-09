function Update-PsmuxPlugins {
    $ErrorActionPreference = 'Stop'
    $configRoot = Split-Path -Parent $PSScriptRoot
    $pluginsHome = Join-Path $configRoot 'plugins'
    $temporaryRepo = Join-Path $env:TEMP "psmux-plugins-$([guid]::NewGuid().ToString('N'))"

    try {
        git clone https://github.com/psmux/psmux-plugins.git $temporaryRepo
        if ($LASTEXITCODE -ne 0) {
            throw 'Cloning the PPM repository failed.'
        }

        if (-not (Test-Path -LiteralPath $pluginsHome -PathType Container)) {
            New-Item -ItemType Directory -Path $pluginsHome -Force | Out-Null
        }
        Copy-Item -LiteralPath (Join-Path $temporaryRepo 'ppm') `
            -Destination $pluginsHome -Recurse -Force -ErrorAction Stop
    } finally {
        if (Test-Path -LiteralPath $temporaryRepo -PathType Container) {
            Remove-Item -LiteralPath $temporaryRepo -Recurse -Force
        }
    }

    & (Join-Path $pluginsHome 'ppm\scripts\update_plugins.ps1')
    if (-not $?) {
        throw 'PPM plugin update failed.'
    }

    & (Join-Path $PSScriptRoot 'window-icon.ps1') -Install
}

Update-PsmuxPlugins
