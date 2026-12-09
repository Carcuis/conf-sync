function ConvertTo-StatusSegment {
    param(
        [string]$Icon,
        [string]$Accent,
        [string]$Value,
        [string]$Background = '#3c3f41'
    )

    return "#[fg=$Accent]#[bg=$Accent,fg=#11111b]$Icon `#[bg=$Background,fg=#bbbbbb] $Value"
}

function Format-Rate {
    param([double]$Bytes)

    if ($Bytes -ge 1MB) { return ('{0}M' -f [math]::Floor($Bytes / 1MB)) }
    if ($Bytes -ge 1KB) { return ('{0}K' -f [math]::Floor($Bytes / 1KB)) }
    return ('{0}B' -f [math]::Floor($Bytes))
}

function Get-StatusMetrics {
    [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
    $segments = [Collections.Generic.List[string]]::new()

    # Raw processor totals accumulate idle time in 100 ns units.
    $cpuClass = 'Win32_PerfRawData_PerfOS_Processor'
    $first = Get-CimInstance $cpuClass -Filter "Name='_Total'" -ErrorAction SilentlyContinue
    $sampleTimer = [Diagnostics.Stopwatch]::StartNew()
    $interfaces = @(Get-CimInstance Win32_PerfFormattedData_Tcpip_NetworkInterface -ErrorAction SilentlyContinue)
    if ($interfaces.Count) {
        $rx = ($interfaces | Measure-Object BytesReceivedPersec -Sum).Sum
        $tx = ($interfaces | Measure-Object BytesSentPersec -Sum).Sum
        $segments.Add((ConvertTo-StatusSegment '󰒍' '#5f8c8a' "$(Format-Rate $rx) $(Format-Rate $tx)"))
    }

    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    $usage = $null
    if ($first) {
        $remaining = 1000 - $sampleTimer.ElapsedMilliseconds
        if ($remaining -gt 0) { Start-Sleep -Milliseconds $remaining }
        $last = Get-CimInstance $cpuClass -Filter "Name='_Total'" -ErrorAction SilentlyContinue
        if ($last -and $last.Timestamp_Sys100NS -gt $first.Timestamp_Sys100NS) {
            $elapsed = [decimal]$last.Timestamp_Sys100NS - $first.Timestamp_Sys100NS
            $idle = [decimal]$last.PercentProcessorTime - $first.PercentProcessorTime
            if ($idle -ge 0) { $usage = [math]::Clamp([double](100 * (1 - $idle / $elapsed)), 0.0, 100.0) }
        }
    }

    $cpuText = if ($null -ne $usage) { '{0:F1}%' -f $usage } else { '—' }
    $ramText = if ($os.TotalVisibleMemorySize) {
        '{0:F1}%' -f (100 * (1 - $os.FreePhysicalMemory / $os.TotalVisibleMemorySize))
    } else { '—' }
    $cpuBackground = if ($usage -ge 80) { '#3a2323' } else { '#3c3f41' }
    $segments.Add((ConvertTo-StatusSegment '' '#5896a6' "$cpuText $ramText" $cpuBackground))

    $smi = Get-Command nvidia-smi.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($smi) {
        $samples = & $smi.Source '--query-gpu=utilization.gpu,memory.used,memory.total' '--format=csv,noheader,nounits' 2>$null
        foreach ($sample in $samples) {
            if ($sample -match '^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*$' -and [double]$Matches[3] -gt 0) {
                $memory = 100 * [double]$Matches[2] / [double]$Matches[3]
                $value = '{0:F1}% {1:F1}%' -f [double]$Matches[1], $memory
                $segments.Add((ConvertTo-StatusSegment '' '#6a8759' $value))
            }
        }
    }

    [Console]::WriteLine($segments -join ' ')
}

Get-StatusMetrics
