param(
    [string]$CommandName = '',
    [switch]$Install,
    [switch]$ValidateOnly,
    [string]$DefaultsPath = ''
)

function Remove-YamlComment {
    param([string]$Line)

    $quote = [char]0
    for ($i = 0; $i -lt $Line.Length; $i++) {
        $character = $Line[$i]
        if ($quote -eq '"') {
            if ($character -eq '\') {
                $i++
                continue
            }
            if ($character -eq '"') { $quote = [char]0 }
            continue
        }
        if ($quote -eq "'") {
            if ($character -eq "'" -and $i + 1 -lt $Line.Length -and $Line[$i + 1] -eq "'") {
                $i++
                continue
            }
            if ($character -eq "'") { $quote = [char]0 }
            continue
        }
        if ($character -eq '"') { $quote = '"' ; continue }
        if ($character -eq "'") { $quote = "'" ; continue }
        if ($character -eq '#') { return $Line.Substring(0, $i).TrimEnd() }
    }

    return $Line.TrimEnd()
}

function ConvertFrom-FlatYamlScalar {
    param(
        [string]$Value,
        [string]$Path,
        [int]$LineNumber
    )

    $scalar = $Value.Trim()
    if ($scalar.Length -ge 2 -and $scalar[0] -eq '"' -and $scalar[$scalar.Length - 1] -eq '"') {
        try {
            return ConvertFrom-Json -InputObject $scalar -ErrorAction Stop
        } catch {
            throw "Invalid quoted YAML value in '$Path' at line $LineNumber."
        }
    }
    if ($scalar.Length -ge 2 -and $scalar[0] -eq "'" -and $scalar[$scalar.Length - 1] -eq "'") {
        return $scalar.Substring(1, $scalar.Length - 2).Replace("''", "'")
    }

    return $scalar
}

function ConvertTo-CommandName {
    param([string]$Name)

    $command = [IO.Path]::GetFileName($Name.Trim())
    if ($command.EndsWith('.exe', [StringComparison]::OrdinalIgnoreCase)) {
        $command = $command.Substring(0, $command.Length - 4)
    }
    return $command
}

function Read-WindowIconYaml {
    param([Parameter(Mandatory)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw "Window icon YAML file not found: $Path"
    }

    $data = [ordered]@{
        config        = [ordered]@{}
        icons         = [ordered]@{}
        'icons-regex' = [ordered]@{}
    }
    $section = $null
    $lineNumber = 0

    foreach ($rawLine in Get-Content -LiteralPath $Path -Encoding utf8) {
        $lineNumber++
        $line = Remove-YamlComment $rawLine
        if ([string]::IsNullOrWhiteSpace($line)) { continue }

        if ($line -match '^([A-Za-z][A-Za-z0-9_-]*):\s*$') {
            $section = $Matches[1].ToLowerInvariant()
            if (-not $data.Contains($section)) {
                throw "Unsupported YAML section '$section' in '$Path' at line $lineNumber."
            }
            continue
        }

        if (-not $section) {
            throw "Expected a YAML section in '$Path' at line $lineNumber."
        }
        if ($line -notmatch '^\s{2}(.+?):\s*(.*?)\s*$') {
            throw "Expected a two-space YAML mapping in '$Path' at line $lineNumber."
        }

        $keyText = $Matches[1].Trim()
        $valueText = $Matches[2]
        $key = ConvertFrom-FlatYamlScalar $keyText $Path $lineNumber
        $value = ConvertFrom-FlatYamlScalar $valueText $Path $lineNumber
        if ($section -eq 'icons') {
            $key = ConvertTo-CommandName $key
            if (-not $key) {
                throw "Empty command name in '$Path' at line $lineNumber."
            }
        }
        $data[$section][$key] = $value
    }

    return [pscustomobject]$data
}

function ConvertTo-FormatLiteral {
    param([string]$Value)

    if ($Value -match '[,{}]') {
        throw 'YAML icon values cannot contain commas or braces.'
    }
    return $Value.Replace('#', '##')
}

function Get-WindowIconConfiguration {
    param(
        [string]$ConfigRoot,
        [string]$DefaultsPath
    )

    $customPath = Join-Path $ConfigRoot 'window_icon_overrides.yml'
    $defaults = Read-WindowIconYaml $DefaultsPath
    $custom = if (Test-Path -LiteralPath $customPath -PathType Leaf) {
        Read-WindowIconYaml $customPath
    } else {
        $null
    }

    $icons = [ordered]@{}
    foreach ($entry in $defaults.icons.GetEnumerator()) {
        $icons[$entry.Key] = $entry.Value
    }

    $iconRegex = [ordered]@{}
    foreach ($entry in $defaults.'icons-regex'.GetEnumerator()) {
        $iconRegex[$entry.Key] = $entry.Value
    }

    if ($custom) {
        foreach ($entry in $custom.icons.GetEnumerator()) {
            $icons[$entry.Key] = $entry.Value
        }
        foreach ($entry in $custom.'icons-regex'.GetEnumerator()) {
            $iconRegex[$entry.Key] = $entry.Value
        }
    }

    $fallbackIcon = $defaults.config['fallback-icon']
    if ($custom -and $custom.config.Contains('fallback-icon')) {
        $fallbackIcon = $custom.config['fallback-icon']
    }
    if ($fallbackIcon -eq 'null') { $fallbackIcon = '' }
    if ($null -eq $fallbackIcon) {
        throw 'config.fallback-icon is required in window_icon_defaults.yml.'
    }

    return [pscustomobject]@{
        Icons       = $icons
        IconRegex   = $iconRegex
        FallbackIcon = $fallbackIcon
    }
}

function Get-WindowIconForCommand {
    param(
        [string]$CommandName,
        [pscustomobject]$Configuration
    )

    $command = ConvertTo-CommandName $CommandName
    foreach ($rule in $Configuration.IconRegex.GetEnumerator()) {
        if ($command -match $rule.Key) {
            return $rule.Value
        }
    }

    if ($Configuration.Icons.Contains($command)) {
        return $Configuration.Icons[$command]
    }
    return $Configuration.FallbackIcon
}

function ConvertTo-WindowIconFormat {
    param([pscustomobject]$Configuration)

    $regexExpression = ''
    $regexRules = @($Configuration.IconRegex.GetEnumerator())
    for ($i = $regexRules.Count - 1; $i -ge 0; $i--) {
        $pattern = $regexRules[$i].Key
        if ($pattern -match '[,{}#]') {
            throw "Regex pattern '$pattern' contains a format delimiter and cannot be used."
        }
        try {
            [void][regex]::new($pattern, [Text.RegularExpressions.RegexOptions]::IgnoreCase)
        } catch {
            throw "Invalid icons-regex pattern '$pattern'."
        }
        $icon = ConvertTo-FormatLiteral $regexRules[$i].Value
        $regexExpression = '#{?#{m/ri:' + $pattern + ',#{pane_current_command}},' + $icon + ',' + $regexExpression + '}'
    }

    $exactConditions = [Collections.Generic.List[string]]::new()
    foreach ($entry in $Configuration.Icons.GetEnumerator()) {
        $name = ConvertTo-CommandName $entry.Key
        if ($name -match '[,{}#]') {
            throw "Command name '$name' contains a format delimiter and cannot be used."
        }
        $pattern = '^' + [regex]::Escape($name) + '(\.exe)?$'
        $icon = ConvertTo-FormatLiteral $entry.Value
        $exactConditions.Add('#{?#{m/ri:' + $pattern + ',#{pane_current_command}},' + $icon + ',}')
    }

    $exactChain = [string]::Join('', $exactConditions)
    $fallback = ConvertTo-FormatLiteral $Configuration.FallbackIcon
    $exactWithFallback = if ($exactChain) {
        $exactChain + '#{?' + $exactChain + ',,' + $fallback + '}'
    } else {
        $fallback
    }

    if ($regexExpression) {
        return $regexExpression + '#{?' + $regexExpression + ',,' + $exactWithFallback + '}'
    }
    return $exactWithFallback
}

function Set-PsmuxWindowIcon {
    param([string]$Format)

    $psmuxArgs = @()
    if ($env:PSMUX_SOCKET_NAME) {
        $psmuxArgs += @('-L', $env:PSMUX_SOCKET_NAME)
    }
    $psmuxArgs += @('set-option', '-g', '@window-icon', $Format)
    & psmux @psmuxArgs
    if ($LASTEXITCODE -ne 0) {
        throw "psmux set-option failed with exit code $LASTEXITCODE"
    }
}

function Invoke-WindowIcon {
    param(
        [string]$CommandName,
        [switch]$Install,
        [switch]$ValidateOnly,
        [string]$DefaultsPath
    )

    [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
    $configRoot = Split-Path -Parent $PSScriptRoot
    $resolvedDefaultsPath = if ($DefaultsPath) {
        $DefaultsPath
    } else {
        Join-Path $configRoot 'window_icon_defaults.yml'
    }

    $configuration = Get-WindowIconConfiguration -ConfigRoot $configRoot -DefaultsPath $resolvedDefaultsPath
    if ($CommandName) {
        [Console]::WriteLine((Get-WindowIconForCommand -CommandName $CommandName -Configuration $configuration))
        return
    }

    $format = ConvertTo-WindowIconFormat $configuration
    if ($ValidateOnly) {
        [Console]::WriteLine('YAML configuration is valid.')
        return
    }

    if ($Install) {
        Set-PsmuxWindowIcon $format
        return
    }

    [Console]::WriteLine($format)
}

Invoke-WindowIcon `
    -CommandName $CommandName `
    -Install:$Install `
    -ValidateOnly:$ValidateOnly `
    -DefaultsPath $DefaultsPath
