# rclick-monitor — 우클릭 멈춤 감시

노트북에서 **마우스 우클릭이 저절로 눌린 채 멈추는** 증상이 있을 때, 그 순간을 잡아내 알려 주는 Windows용 작은 감시 도구입니다.
원인이 무선 마우스인지 터치패드인지 가리는 데 씁니다.

**랜딩 페이지:** https://jeiel85.github.io/rclick-monitor/

## 원클릭 실행

PowerShell 에 한 줄 붙여 넣기:

```powershell
irm https://raw.githubusercontent.com/jeiel85/rclick-monitor/main/install.ps1 | iex
```

또는 [`rclick-monitor.cmd`](https://github.com/jeiel85/rclick-monitor/raw/main/rclick-monitor.cmd) 를 받아 더블클릭합니다.

끄기:

```powershell
irm https://raw.githubusercontent.com/jeiel85/rclick-monitor/main/stop.ps1 | iex
```

## 하는 일

- 0.05초마다 우클릭 상태를 확인하고, 누를 때마다 시각·누른 시간을 기록합니다.
- 3초 넘게 눌려 있으면 `<- 멈춤 의심` 으로 표시하고, '확인'을 누를 때까지 남는 알림을 띄웁니다.
- 기록 파일: `%LOCALAPPDATA%\rclick-monitor\우클릭_감시기록.txt`
- 창 없이 백그라운드에서 돌고, 한 번에 하나만 실행됩니다. 재부팅하면 꺼집니다.

## 원인 가리는 법

1. 무선 마우스 수신기(동글)를 뽑고 감시를 켭니다.
2. 평소처럼 하루 정도 씁니다.
   - **알림이 뜨면** → 터치패드 쪽(드라이버, 클릭 패드 걸림, 배터리 부풂 등)
   - **안 뜨면** → 무선 마우스 쪽(우클릭 스위치 마모, 배터리 부족)

> 배터리가 부풀어 터치패드를 밀어 올리는 경우도 있습니다. 터치패드가 들떠 보이면 바로 AS 를 받으세요.

## 직접 실행 (옵션)

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\rclick-monitor.ps1 -Threshold 5 -Log D:\log.txt
```

- `-Threshold` : 멈춤으로 볼 초 (기본 3)
- `-Log` : 기록 파일 경로 (기본: 스크립트 옆, `irm | iex` 로 받은 경우 `%LOCALAPPDATA%\rclick-monitor`)

## 한계

- 어느 장치(마우스/터치패드)에서 온 입력인지는 구분하지 못합니다. 장치를 하나씩 빼고 돌려서 가립니다.
- Windows 10/11 + Windows PowerShell 5.1 이 필요합니다(기본 설치돼 있음).
- 방해 금지 모드에서는 알림이 화면에 안 뜨고 알림 센터(Win+N)에만 쌓입니다. 기록은 그대로 남습니다.

## 라이선스

MIT
