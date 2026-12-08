# 우클릭 감시 끄기
#   irm https://raw.githubusercontent.com/jeiel85/rclick-monitor/main/stop.ps1 | iex
$procs = Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -like '*rclick-monitor.ps1*' }
$procs | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }

$dir = Join-Path $env:LOCALAPPDATA 'rclick-monitor'
Write-Host ''
if ($procs) { Write-Host '[rclick-monitor] 우클릭 감시를 껐습니다.' -ForegroundColor Yellow }
else        { Write-Host '[rclick-monitor] 실행 중인 감시가 없습니다.' }
Write-Host "  기록 파일은 남아 있습니다: $dir"
Write-Host '  완전히 지우려면 위 폴더를 삭제하세요.'
Write-Host ''
