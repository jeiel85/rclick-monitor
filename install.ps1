# 우클릭 감시 원클릭 실행
#   irm https://raw.githubusercontent.com/jeiel85/rclick-monitor/main/install.ps1 | iex
# 감시 스크립트를 %LOCALAPPDATA%\rclick-monitor 에 받아 창 없이 백그라운드로 실행한다.
$ErrorActionPreference = 'Stop'
$base   = 'https://raw.githubusercontent.com/jeiel85/rclick-monitor/main'
$dir    = Join-Path $env:LOCALAPPDATA 'rclick-monitor'
$script = Join-Path $dir 'rclick-monitor.ps1'

New-Item -ItemType Directory -Force -Path $dir | Out-Null

# 이미 돌고 있으면 끄고 새 버전으로 다시 켠다
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -like '*rclick-monitor.ps1*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force }

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Invoke-WebRequest -UseBasicParsing -Uri "$base/rclick-monitor.ps1" -OutFile $script

Start-Process -WindowStyle Hidden -FilePath "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" `
    -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden', '-File', "`"$script`""

Write-Host ''
Write-Host '[rclick-monitor] 우클릭 감시를 시작했습니다.' -ForegroundColor Green
Write-Host "  기록 파일 : $dir\우클릭_감시기록.txt"
Write-Host '  끄기      : irm https://raw.githubusercontent.com/jeiel85/rclick-monitor/main/stop.ps1 | iex'
Write-Host ''
