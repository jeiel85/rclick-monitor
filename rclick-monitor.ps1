# 우클릭 멈춤 감시: 우클릭이 기준 초 넘게 눌려 있으면 토스트 알림 + 기록
# 실행: powershell.exe -NoProfile -ExecutionPolicy Bypass -File rclick-monitor.ps1 [-Threshold 3] [-Log 경로]
# Windows PowerShell 5.1 전용(토스트 WinRT 사용). 이 파일은 UTF-8 BOM 으로 저장해야 한글이 깨지지 않는다.
param(
    [string]$Log,
    [double]$Threshold = 3
)

if (-not $Log) {
    $dir = if ($PSScriptRoot) { $PSScriptRoot } else { Join-Path $env:LOCALAPPDATA 'rclick-monitor' }
    $Log = Join-Path $dir '우클릭_감시기록.txt'
}
New-Item -ItemType Directory -Force -Path (Split-Path $Log) | Out-Null

# 한 번에 하나만 실행
$mutex = New-Object System.Threading.Mutex($false, 'Local\rclick-monitor')
if (-not $mutex.WaitOne(0)) { exit 0 }

Add-Type -Namespace RC -Name K -MemberDefinition '[DllImport("user32.dll")] public static extern short GetAsyncKeyState(int v);'
[void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
[void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
$appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'

# $sticky: '확인'을 누를 때까지 화면에 남는 리마인더 알림
function Show-Toast($title, $body, [switch]$sticky) {
    $scenario = if ($sticky) { " scenario='reminder'" } else { '' }
    $actions = if ($sticky) { "<actions><action content='확인' arguments='dismiss' activationType='system'/></actions>" } else { '' }
    $x = New-Object Windows.Data.Xml.Dom.XmlDocument
    $x.LoadXml("<toast$scenario><visual><binding template='ToastGeneric'><text>$title</text><text>$body</text></binding></visual>$actions</toast>")
    [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show([Windows.UI.Notifications.ToastNotification]::new($x))
}
function Write-Log($m) {
    Add-Content -Path $Log -Value ("{0:yyyy-MM-dd HH:mm:ss.fff}  {1}" -f (Get-Date), $m) -Encoding UTF8
}

Write-Log "감시 시작 (기준 $Threshold 초)"
Show-Toast '우클릭 감시 시작' "우클릭이 $Threshold 초 넘게 눌려 있으면 알려 드립니다." -sticky

$down = $false; $start = $null; $alerted = $false
while ($true) {
    $p = ([RC.K]::GetAsyncKeyState(2) -band 0x8000) -ne 0
    if ($p -and -not $down) {
        $down = $true; $start = Get-Date; $alerted = $false
    }
    elseif ($p -and $down -and -not $alerted -and ((Get-Date) - $start).TotalSeconds -ge $Threshold) {
        $alerted = $true
        Write-Log ("멈춤 의심: {0:HH:mm:ss} 부터 우클릭이 {1} 초 넘게 눌려 있음" -f $start, $Threshold)
        Show-Toast '우클릭 멈춤 의심' ("{0:HH:mm:ss} 부터 {1} 초 넘게 눌려 있습니다." -f $start, $Threshold) -sticky
    }
    elseif (-not $p -and $down) {
        $d = ((Get-Date) - $start).TotalSeconds
        $mark = if ($alerted) { '  <- 멈춤 의심' } else { '' }
        Write-Log ("우클릭 {0:N2} 초 눌림{1}" -f $d, $mark)
        $down = $false
    }
    Start-Sleep -Milliseconds 50
}
