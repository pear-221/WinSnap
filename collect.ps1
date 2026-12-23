param([string]$OutDir = ".\report")
$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$os = Get-CimInstance Win32_OperatingSystem | Select-Object Caption, Version, OSArchitecture
$cpu = Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores, NumberOfLogicalProcessors
$procTop = Get-Process | Sort-Object WorkingSet64 -Descending |
    Select-Object -First 10 ProcessName, Id, @{n='MemMB';e={[math]::Round($_.WorkingSet64/1MB,1)}}
$disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" |
    Select-Object DeviceID, @{n='FreeGB';e={[math]::Round($_.FreeSpace/1GB,1)}}, @{n='SizeGB';e={[math]::Round($_.Size/1GB,1)}}
$runNames = try {
    $rk = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -ErrorAction Stop
    (($rk.PSObject.Properties | Where-Object { $_.Name -notlike 'PS*' } | ForEach-Object { $_.Name + '=' + $_.Value }) -join '; ')
} catch { '(none)' }

$result = [pscustomobject]@{
    Time           = Get-Date
    OS             = $os.Caption
    Version        = $os.Version
    Arch           = $os.OSArchitecture
    CPU            = $cpu.Name
    LogicalCPUs    = $cpu.NumberOfLogicalProcessors
    ProcessCount   = (Get-Process).Count
    ServiceRunning = (Get-Service | Where-Object Status -eq Running).Count
    RunKeys        = $runNames
    disks          = ($disks | ConvertTo-Json -Compress)
}
$result | Export-Csv "$OutDir\sysinfo.csv" -NoTypeInformation -Encoding UTF8
$html = $result | ConvertTo-Html -Title "System Inspection Report" | Out-String
$html = $html -replace '<head>', '<head><meta charset="utf-8">'
$html += "<h2>Top 10 Processes</h2>" + ($procTop | ConvertTo-Html -Fragment | Out-String)
$html += "<h2>Logical Disks</h2>" + ($disks | ConvertTo-Html -Fragment | Out-String)
$html | Out-File "$OutDir\report.html" -Encoding UTF8
Write-Host "Report generated: $OutDir\report.html"
