$DIR = Get-Item $PSCommandPath | Select-Object -ExpandProperty Target | Split-Path -Parent
if (! $DIR) { $DIR = $PSScriptRoot }

Import-Module (Join-Path $DIR "modules\util.psm1") -Scope Local -Force

$global:verbose = $false
$script:no_error = $true

function Show-Usage {
    Write-Bold "Usage:"
    Write-Line "  setup.ps1 [options]"
    Write-Line
    Write-Bold "Options:"
    Write-Line "  -h, --help       Display help"
    Write-Line "  -v, --verbose    Show detailed information"
}

function Invoke-ArgParser {
    if (-not $args -or -not $args.Split) { return }

    foreach ($arg in $args.Split(" ")) {
        switch -Regex ($arg) {
            "^((-?h)|(-?-help))$"     { Show-Usage; exit 0 }
            "^((-?v)|(-?-verbose))$"  { $global:verbose = $true }
            default { Write-ErrorMsg "Error: Invalid option '$arg'"; Show-Usage; exit 1 }
        }
    }
}

function Test-Dependencies {
    $dependencies = @(
        "git"
    )

    foreach ($dependency in $dependencies) {
        if (! (Test-HasCommand $dependency)) {
            Write-ErrorMsg "Error: $dependency not found."
            $script:no_error = $false
        }
    }

    if (! $script:no_error) {
        Write-WarnMsg "Please install the required commands first."
        exit 1
    }
}

function Invoke-DownloadFromUrl {
    param(
        [string]$url,
        [string]$output = ""
    )

    if (! $output) {
        $output = (Split-Path $url -Leaf)
    }

    New-DirIfMissing (Split-Path $output)
    Backup-ExistingItem $output

    $web_client = New-Object System.Net.WebClient
    try {
        $web_client.DownloadFile($url, $output)
    } catch {
        Write-ErrorMsg $_.Exception.Message
        Write-ErrorMsg "Error: Failed to download $url."
        return $false
    }
    return $true
}

function Write-InstallingMsg {
    param(
        [string]$package
    )
    Write-Line "Installing $package..."
}

function Write-InstalledMsg {
    param(
        [string]$package
    )
    Write-Info "$package is already installed."
}

function Test-DirNotInstalled {
    param(
        [string]$dir,
        [string]$package
    )
    if (Test-HasDir $dir) {
        Write-InstalledMsg $package
        return $false
    } else {
        Write-InstallingMsg $package
        return $true
    }
}

function Test-FileNotInstalled {
    param(
        [string]$file,
        [string]$package
    )
    if (Test-HasFile -file $file) {
        Write-InstalledMsg $package
        return $false
    } else {
        Write-InstallingMsg $package
        return $true
    }
}

function Write-InstallStatus {
    param(
        [bool]$status,
        [string]$content,
        [string[]]$prefix = @("Successfully installed", "Failed to install"),
        [string[]]$message = @("Success", "Failure")
    )
    if ($status) {
        if ($content) {
            Write-Success "$($prefix[0]) $content."
        } else {
            Write-Success "$($message[0])."
        }
    } else {
        if ($content) {
            Write-ErrorMsg "Error: $($prefix[1]) $content."
        } else {
            Write-ErrorMsg "Error: $($message[1])."
        }
        $script:no_error = $false
    }
}

function Install-VimPlug {
    $vim_plug = "$HOME\AppData\Local\nvim-data\site\autoload\plug.vim"
    if (Test-FileNotInstalled -file $vim_plug -package "Vim-Plug") {
        $result = Invoke-DownloadFromUrl `
            -url "https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim" `
            -output $vim_plug
        Write-InstallStatus -status $result -content "Vim-Plug"
    }

    $plugins = "$HOME\AppData\Local\nvim-data\plugged"
    if (Test-DirNotInstalled -dir $plugins -package "Neovim plugins") {
        $temp_file = [System.IO.Path]::GetTempFileName()
        $inside_block = $false
        Get-Content -Path (Join-Path -Path $PSScriptRoot -ChildPath ".vimrc") | Where-Object {
            if ($_ -match 'call plug#begin') { $inside_block = $true }
            if ($_ -match 'call plug#end') { $inside_block = $false; $true }
            $inside_block
        } | Set-Content -Path $temp_file

        $no_error = $true
        try {
            nvim -es -u NONE -i NONE -c "source $temp_file" -c "PlugInstall" -c "qa"
            $no_error = $?
        } catch {
            Write-Error $_.Exception.Message
            $no_error = $false
        } finally {
            Remove-Item -Path $temp_file
        }
        Write-InstallStatus -status $no_error -content "Neovim plugins"
    }
}

function Install-VscLazyNvim {
    $lazy_nvim = "$HOME\AppData\Local\vscnvim-data\lazy\lazy.nvim"
    $lazy_repo = "https://github.com/folke/lazy.nvim.git"
    if (Test-DirNotInstalled -dir $lazy_nvim -package "VSCode Neovim Lazy.nvim") {
        git clone --filter=blob:none --branch=stable $lazy_repo $lazy_nvim
        Write-InstallStatus -status $? -content "VSCode Neovim Lazy.nvim"
    }
}

function Install-VifmCustom {
    if (! (Test-HasCommand vifm)) {
        Write-WarnMsg "Warning: Vifm is not installed, skip installing Vifm custom."
        $script:no_error = $false
        return
    }

    $vifm_config_home = "$HOME\AppData\Roaming\Vifm"
    if (! (Test-HasDir $vifm_config_home)) {
        Write-Info "Generating original vifm configuration..."
        vifm +q
    }

    # vifm colors
    if (Test-FileNotInstalled -file "$vifm_config_home\colors\solarized-dark.vifm" -package "Vifm colorschemes") {
        Backup-ExistingItem "$vifm_config_home\colors"
        git clone https://github.com/vifm/vifm-colors "$vifm_config_home\colors"
        Write-InstallStatus -status $? -content "Vifm colorschemes"
    }
    # vifm-favicons
    if (Test-FileNotInstalled -file "$vifm_config_home\plugged\favicons.vifm" -package "Vifm devicons") {
        $result = Invoke-DownloadFromUrl `
            -url "https://raw.githubusercontent.com/cirala/vifm_devicons/master/favicons.vifm" `
            -output "$vifm_config_home\plugged\favicons.vifm"
        Write-InstallStatus -status $result -content "Vifm devicons"
    }
}

function Install-YaziPackage {
    if (! (Test-HasCommand yazi)) {
        Write-WarnMsg "Warning: Yazi is not installed, skip installing Yazi package."
        $script:no_error = $false
        return
    }

    if (! (Test-HasCommand ya)) {
        Write-WarnMsg "Warning: Yazi package manager 'ya' command not found, skip installing Yazi package."
        $script:no_error = $false
        return
    }

    $yazi_config_home = "$HOME\AppData\Roaming\yazi\config"

    # yazi theme
    if (Test-FileNotInstalled -file "$yazi_config_home\flavors\catppuccin-mocha.yazi\flavor.toml" -package "Yazi theme") {
        ya pkg add yazi-rs/flavors:catppuccin-mocha
        Write-InstallStatus -status $? -content "Yazi flavor catppuccin-mocha"
    }

    # yazi plugins
    if (Test-FileNotInstalled -file "$yazi_config_home\plugins\smart-enter.yazi\main.lua" -package "Yazi plugin smart-enter") {
        ya pkg add yazi-rs/plugins:smart-enter
        Write-InstallStatus -status $? -content "Yazi plugin smart-enter"
    }
    if (Test-FileNotInstalled -file "$yazi_config_home\plugins\git.yazi\main.lua" -package "Yazi plugin git") {
        ya pkg add yazi-rs/plugins:git
        Write-InstallStatus -status $? -content "Yazi plugin git"
    }
    if (Test-FileNotInstalled -file "$yazi_config_home\plugins\toggle-pane.yazi\main.lua" -package "Yazi plugin toggle-pane") {
        ya pkg add yazi-rs/plugins:toggle-pane
        Write-InstallStatus -status $? -content "Yazi plugin toggle-pane"
    }
    if (Test-FileNotInstalled -file "$yazi_config_home\plugins\mediainfo.yazi\main.lua" -package "Yazi plugin mediainfo") {
        ya pkg add boydaihungst/mediainfo
        Write-InstallStatus -status $? -content "Yazi plugin mediainfo"
    }
    if (Test-FileNotInstalled -file "$yazi_config_home\plugins\lazygit.yazi\main.lua" -package "Yazi plugin lazygit") {
        ya pkg add Lil-Dank/lazygit
        Write-InstallStatus -status $? -content "Yazi plugin lazygit"
    }
    if (Test-FileNotInstalled -file "$yazi_config_home\plugins\bookmarks.yazi\main.lua" -package "Yazi plugin bookmarks") {
        ya pkg add qw457812/bookmarks
        Write-InstallStatus -status $? -content "Yazi plugin bookmarks"
    }
}

function Install-PsmuxPlugins {
    if (! (Test-HasCommand psmux)) {
        Write-WarnMsg "Warning: Psmux is not installed, skip installing Psmux plugins."
        $script:no_error = $false
        return
    }

    $psmux_source = Join-Path $DIR "windows\psmux"
    $psmux_config_home = Join-Path $HOME ".config\psmux"
    $psmux_scripts_home = Join-Path $psmux_config_home "scripts"

    if (Test-DirNotInstalled -dir $psmux_config_home -package "Psmux configuration") {
        try {
            New-DirIfMissing $psmux_config_home
            New-DirIfMissing $psmux_scripts_home
            Copy-Item -LiteralPath (Join-Path $psmux_source "psmux.conf") `
                -Destination (Join-Path $psmux_config_home "psmux.conf") -Force -ErrorAction Stop
            Copy-Item -LiteralPath (Join-Path $psmux_source "window_icon_overrides.yml") `
                -Destination (Join-Path $psmux_config_home "window_icon_overrides.yml") -Force -ErrorAction Stop
            Copy-Item -Path (Join-Path $psmux_source "scripts\*") `
                -Destination $psmux_scripts_home -Recurse -Force -ErrorAction Stop
            Write-InstallStatus -status $true -content "Psmux configuration"
        } catch {
            Write-ErrorMsg "Error: Failed to copy Psmux configuration: $($_.Exception.Message)"
            Write-InstallStatus -status $false -content "Psmux configuration"
            return
        }
    }

    $ppm_home = Join-Path $psmux_config_home "plugins\ppm"
    $ppm_install_script = Join-Path $ppm_home "scripts\install_plugins.ps1"
    if (Test-FileNotInstalled -file $ppm_install_script -package "Psmux Plugin Manager (PPM)") {
        $temporary_repo = Join-Path $env:TEMP "psmux-plugins-$([guid]::NewGuid().ToString('N'))"
        try {
            git clone https://github.com/psmux/psmux-plugins.git $temporary_repo
            if (-not $?) {
                Write-InstallStatus -status $false -content "Psmux Plugin Manager (PPM)"
                return
            }

            New-DirIfMissing (Split-Path $ppm_home -Parent)
            Copy-Item -LiteralPath (Join-Path $temporary_repo "ppm") `
                -Destination (Split-Path $ppm_home -Parent) -Recurse -Force -ErrorAction Stop
            Write-InstallStatus -status $true -content "Psmux Plugin Manager (PPM)"
        } catch {
            Write-ErrorMsg "Error: Failed to install PPM: $($_.Exception.Message)"
            Write-InstallStatus -status $false -content "Psmux Plugin Manager (PPM)"
            return
        } finally {
            if (Test-HasDir $temporary_repo) {
                Remove-Item -LiteralPath $temporary_repo -Recurse -Force
            }
        }

        $install_script = Join-Path $psmux_config_home "scripts\install-plugins.ps1"
        if (! (Test-HasFile -file $install_script)) {
            Write-InstallStatus -status $false -content "Psmux plugins"
            return
        }

        try {
            & $install_script
            Write-InstallStatus -status $true -content "Psmux plugins"
        } catch {
            Write-ErrorMsg "Error: Failed to install Psmux plugins: $($_.Exception.Message)"
            Write-InstallStatus -status $false -content "Psmux plugins"
        }
    }
}

function New-Symlink {
    param(
        [string]$src,
        [string]$dest
    )

    if (Test-HasFile -file $dest) {
        if ((Get-Item $dest).LinkType -eq "SymbolicLink" -and (Get-Item $dest).Target -eq $src) {
            Write-Info "$dest is already linked."
            return
        } else {
            Write-WarnMsg "Warning: $dest exists, but not linked to $src."
            $script:no_error = $false
            return
        }
    } else {
        New-DirIfMissing (Split-Path $dest)
        New-Item -ItemType SymbolicLink -Path $dest -Value $src | Out-Null
        Write-InstallStatus -status $? -content "$dest to $src" -prefix @("Linked", "Failed to link")
    }
}

function Install-LinkFiles {
    $vimrc = "$HOME\_vimrc"
    if (! (Test-HasFile -file $vimrc)) {
        Write-Info "$vimrc not found."
        Copy-Item "$DIR\.vimrc" $vimrc
        Write-InstallStatus -status $? -content "$DIR\.vimrc to $vimrc" -prefix @("Copied", "Failed to copy")
    }

    $links = @{
        "$vimrc" = "$HOME\AppData\Local\nvim\init.vim"
        "$DIR\check_consistency.ps1" = "$HOME\.local\bin\conf_sync_check_consistency.ps1"
        "$DIR\setup.ps1" = "$HOME\.local\bin\conf_sync_setup.ps1"
    }

    foreach ($link in $links.GetEnumerator()) {
        New-Symlink -src $link.Key -dest $link.Value
    }
}

function Register-Paths {
    $paths = @(
        "$HOME\.local\bin"
    )

    $old_path = [System.Environment]::GetEnvironmentVariable("PATH").Replace("/", "\")
    $old_user_path = [System.Environment]::GetEnvironmentVariable("PATH", "User")
    foreach ($path in $paths) {
        if (! (($old_path.Split(";") | Where-Object { $_ -notmatch "^#" }).Contains($path))) {
            Write-Info "Adding $path to PATH."
            $env:PATH = $path + ";" + $env:PATH
            [System.Environment]::SetEnvironmentVariable("PATH", $path + ";" + $old_user_path, "User")
            Write-InstallStatus -status $? -content "$path" -prefix @("Added PATH", "Failed to add PATH")
        }
    }
}

function Install-All {
    Install-VimPlug
    Install-VscLazyNvim
    Install-VifmCustom
    Install-YaziPackage
    Install-PsmuxPlugins
    Install-LinkFiles
    Register-Paths

    if ($script:no_error) {
        Write-Success "All dependencies have been installed."
    }
}

function Start-MainProcess {
    Test-SystemCompatibility
    Invoke-ArgParser $args
    Test-Dependencies
    Install-All
    Remove-ScriptVariables
}

Start-MainProcess $args
