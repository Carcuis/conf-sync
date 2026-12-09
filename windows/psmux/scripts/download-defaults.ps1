function Update-WindowIconDefaults {
    $ErrorActionPreference = 'Stop'
    $configRoot = Split-Path -Parent $PSScriptRoot
    $defaultsPath = Join-Path $configRoot 'window_icon_defaults.yml'
    $temporaryPath = Join-Path $configRoot ("window_icon_defaults.yml.$([guid]::NewGuid().ToString('N')).tmp")
    $defaultsUrl = 'https://raw.githubusercontent.com/joshmedeski/tmux-nerd-font-window-name/main/bin/defaults.yml'

    try {
        Invoke-WebRequest -Uri $defaultsUrl -OutFile $temporaryPath -ErrorAction Stop
        $yaml = Get-Content -LiteralPath $temporaryPath -Raw -Encoding utf8
        if ($yaml -notmatch '(?m)^config:\s*$' -or $yaml -notmatch '(?m)^icons:\s*$') {
            throw 'Downloaded window_icon_defaults.yml does not have the expected config/icons sections.'
        }

        & (Join-Path $PSScriptRoot 'window-icon.ps1') -DefaultsPath $temporaryPath -ValidateOnly
        if (-not $?) {
            throw 'Downloaded window_icon_defaults.yml did not pass YAML validation.'
        }

        Move-Item -LiteralPath $temporaryPath -Destination $defaultsPath -Force
        Write-Output "Downloaded window_icon_defaults.yml to $defaultsPath"
    } finally {
        if (Test-Path -LiteralPath $temporaryPath) {
            Remove-Item -LiteralPath $temporaryPath -Force
        }
    }
}

Update-WindowIconDefaults
