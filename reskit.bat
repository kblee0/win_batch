@echo off
setlocal enabledelayedexpansion

for %%i in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) DO IF "!HOME!" == "" IF EXIST %%i:\home SET HOME=%%i:\home

:check_admin
net session >nul 2>&1
if %errorlevel% neq 0 (
	if exist %HOME%\bin\gsudo.exe (
		%HOME%\bin\gsudo.exe %~df0 %*
	) else (
		Echo You must have administrator rights to continue ...
	)
	Exit /B
)

:main
cls

echo --------------------------------------------------------------------------
echo  0. Exit                          99. Reboot
echo.
echo  1. 키보드 속도 빠르게 설정        2. 한영전환 Shift-Space, 한글 동시지원
echo  3. 다운로드 Savezone 비활성화
echo.
echo * Windows 설정
echo  4. 위젯 비활성화 (11)             5. CoPilot 비활성화 (11)
echo  6. 백그라운드앱 중지              7. Explorer 기본설정
echo  8. Hostname/Workgroup 변경        9. 예약된 저장소 삭제
echo 10. Windows App 삭제              11. TEMP 변경
echo 12. Terminal 기본설정             13. 기본 임시디렉토리 오픈
echo 14. PC시간을 UTC 로설정
echo.
echo * 기타
echo 15. 드라이브백업                  16. 드라이브복원
echo 17. Win11 Setup check bypass      18. 인터넷 연결없이 설치
echo 19. 업데이트 백업파일 제거        20. Bluetooth Keys Regedit
echo 21. Hyper-V PowerShell 설치
echo.
echo * 인증
echo 22. Windows 10/11 Pro HWID인증    23. Office OHook 인증
echo.
echo --------------------------------------------------------------------------
echo.
set menunum=
set /p menunum="기능을 선택하세요: "

If 0%menunum% EQU 0 Exit /B

call :mainmenu_%menunum%
goto :main

:mainmenu_99
shutdown /r /t 0
goto :eof

:mainmenu_1
echo 키보드 속도 빠르게 설정
Reg.exe add "HKCU\Control Panel\Keyboard" /v "InitialKeyboardIndicators" /t REG_SZ /d "2" /f
Reg.exe add "HKCU\Control Panel\Keyboard" /v "KeyboardDelay" /t REG_SZ /d "0" /f
Reg.exe add "HKCU\Control Panel\Keyboard" /v "KeyboardSpeed" /t REG_SZ /d "31" /f

pause
goto :eof

:mainmenu_2
echo 한영전환 Shift-Space, 한글 동시지원
Reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\i8042prt\Parameters" /v "LayerDriver KOR" /t REG_SZ /d "kbd101c.dll" /f
Reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\i8042prt\Parameters" /v "OverrideKeyboardIdentifier" /t REG_SZ /d "PCAT_101CKEY" /f
Reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\i8042prt\Parameters" /v "OverrideKeyboardSubtype" /t REG_DWORD /d "5" /f
Reg.exe add "HKLM\SYSTEM\CurrentControlSet\Services\i8042prt\Parameters" /v "OverrideKeyboardType" /t REG_DWORD /d "8" /f
Reg.exe add "HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layout" /v "Scancode Map" /t REG_BINARY /d "000000000000000003000000720038E071001DE000000000" /f

pause
goto :eof

:mainmenu_3
echo 다운로드 Savezone 비활성화
:: 다운로드하는 파일의 보안 정보 저장
:: 0이면 저장, 1이면 저장 안 함.
Reg.exe add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v "SaveZoneInformation" /t REG_DWORD /d "1" /f
Reg.exe add "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\Attachments" /v "SaveZoneInformation" /t REG_DWORD /d "1" /f

pause
goto :eof

:mainmenu_4
echo 위젯 비활성화
Reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Dsh" /v "AllowNewsAndInterests" /t REG_DWORD /d "0" /f

pause
goto :eof

:mainmenu_5
echo CoPilot 비활성화
Reg.exe add "HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot" /v "TurnOffWindowsCopilot" /t REG_DWORD /d "1" /f

pause
goto :eof

:mainmenu_6
echo 백그라운드앱 중지
Reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" /v "LetAppsRuninBackgroud" /t REG_DWORD /d "2" /f

pause
goto :eof

:mainmenu_7
echo Explorer 기본설정
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "LaunchTo" /t REG_DWORD /d "1" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "NavPaneShowAllFolders" /t REG_DWORD /d "1" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "NavPaneExpandToCurrentFolder" /t REG_DWORD /d "1" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "HideFileExt" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "Hidden" /t REG_DWORD /d "1" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "Start_TrackDocs" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "EnableSnapBar" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "SnapAssist" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "Start_IrisRecommendations" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "Start_Layout" /t REG_DWORD /d "1" /f
Reg.exe add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "AutoCheckSelect" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Start" /v "ShowFrequentList" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Start" /v "ShowRecentList" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\TaskbarDeveloperSettings" /v "TaskbarEndTask" /t REG_DWORD /d "1" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowRecommendations" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowRecent" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowFrequent" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "ShowCloudFilesInQuickAccess" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "ShowTaskViewButton" /t REG_DWORD /d "0" /f
Reg.exe add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarMode" /t REG_DWORD /d "1" /f

:: OneDrive KFM
reg add "HKLM\SOFTWARE\Policies\Microsoft\OneDrive" /v KFMBlockOptIn /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\OneDrive" /v KFMBlockOptInWithWizard /t REG_DWORD /d 1 /f
reg add "HKLM\SOFTWARE\Policies\Microsoft\OneDrive" /v KFMBlockSilentOptIn /t REG_DWORD /d 1 /f

:: SubscribedContent-310093Enabled	Windows Welcome Experience (기본 환영화면)
:: SubscribedContent-338387Enabled	Microsoft Edge 추천 알림
:: SubscribedContent-338388Enabled	Microsoft 계정 연결 권장 알림
:: SubscribedContent-338389Enabled	OneDrive / Microsoft 365 추천 알림
:: SubscribedContent-353694Enabled	Windows 기능 및 업데이트 관련 알림
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-310093Enabled /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-338387Enabled /t REG_DWORD /d 0 /f
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" /v SubscribedContent-353694Enabled /t REG_DWORD /d 0 /f

:: zip/cap folder disable
:: Reg.exe delete "HKCR\CABFolder\CLSID" /f
:: Reg.exe delete "HKCR\CompressedFolder\CLSID" /f
:: Reg.exe delete "HKCR\SystemFileAssociations\.cab\CLSID" /f
:: Reg.exe delete "HKCR\SystemFileAssociations\.zip\CLSID" /f
:: for %%i in (.7z .bz2 .gz .rar .tar .tbz2 .tgz .txz .tzst .xz .zst) do Reg.exe delete "HKCR\SystemFileAssociations\%%i\CLSID" /f

:: zip/cap folder enable
:: Reg.exe add "HKCR\CABFolder\CLSID" /ve /t REG_SZ /d "{0CD7A5C0-9F37-11CE-AE65-08002B2E1262}" /f
:: Reg.exe add "HKCR\CompressedFolder\CLSID" /ve /t REG_SZ /d "{E88DCCE0-B7B3-11d1-A9F0-00AA0060FA31}" /f
:: Reg.exe add "HKCR\SystemFileAssociations\.cab\CLSID" /ve /t REG_SZ /d "{0CD7A5C0-9F37-11CE-AE65-08002B2E1262}" /f
:: Reg.exe add "HKCR\SystemFileAssociations\.zip\CLSID" /ve /t REG_SZ /d "{E88DCCE0-B7B3-11d1-A9F0-00AA0060FA31}" /f
:: for %%i in (.7z .bz2 .gz .rar .tar .tbz2 .tgz .txz .tzst .xz .zst) do echo Reg.exe add "HKCR\SystemFileAssociations\%%i\CLSID" /ve /t REG_SZ /d "{0C1FD748-B888-443D-9EC3-AD7E22D48808}" /f

taskkill /F /IM explorer.exe
explorer.exe

pause
goto :eof

:mainmenu_8
set /p hostname="HOSTNAME: "
set /p workgroup="WORKGROUP: "

powershell -c "Add-Computer -WorkGroupName %workgroup%"
powershell -c "Rename-Computer -NewName %hostname%"

pause
goto :eof

:mainmenu_9
DISM.exe /Online /Set-ReservedStorageState /State:Disabled

pause
goto :eof

:mainmenu_10

SET APPS=^
'Clipchamp.Clipchamp', ^
'Microsoft.549981C3F5F10', ^
'Microsoft.BingNews', ^
'Microsoft.BingWeather', ^
'Microsoft.GamingApp', ^
'Microsoft.GetHelp', ^
'Microsoft.Getstarted', ^
'Microsoft.MicrosoftOfficeHub', ^
'Microsoft.MicrosoftSolitaireCollection', ^
'Microsoft.MicrosoftStickyNotes', ^
'Microsoft.People', ^
'Microsoft.PowerAutomateDesktop', ^
'Microsoft.Todos', ^
'Microsoft.Windows.Photos', ^
'Microsoft.WindowsAlarms', ^
'Microsoft.WindowsCamera', ^
'Microsoft.WindowsFeedbackHub', ^
'Microsoft.WindowsMaps', ^
'Microsoft.WindowsSoundRecorder', ^
'Microsoft.Xbox.TCUI', ^
'Microsoft.YourPhone', ^
'Microsoft.ZuneMusic', ^
'Microsoft.ZuneVideo', ^
'MicrosoftCorporationII.QuickAssist', ^
'microsoft.windowscommunicationsapps', ^
'Microsoft.OutlookForWindows', ^
'MicrosoftCorporationII.MicrosoftFamily', ^
'MSTeams', ^
'Microsoft.Copilot', ^
'Microsoft.BingNews', ^
'Microsoft.BingSearch', ^
'Microsoft.BingWeather', ^
'Microsoft.Office.OneNote', ^
'Microsoft.SkypeApp', ^
'Microsoft.ZuneMusic', ^
'Microsoft.ZuneVideo', ^
'Microsoft.Microsoft3DViewer', ^
'Microsoft.MicrosoftOfficeHub', ^
'Microsoft.MicrosoftSolitaireCollection', ^
'Microsoft.MixedReality.Portal', ^
'Microsoft.BingWeather', ^
'Microsoft.WindowsMaps', ^
'7EE7776C.LinkedInforWindows'

powershell -Command "Get-AppxPackage -AllUsers | Where-Object { $_.Name -in @( %APPS% ) } | Remove-AppxPackage"


:: Microsoft.WindowsMaps
:: sc delete MapsBroker
:: sc delete lfsvc
:: schtasks /Change /TN "\Microsoft\Windows\Maps\MapsUpdateTask" /disable
:: schtasks /Change /TN "\Microsoft\Windows\Maps\MapsToastTask" /disable
:: Remove Package
:: Get-AppxPackage -allusers *Microsoft.Office.Sway* | Remove-AppxPackage
:: Get-AppxPackage -allusers *Microsoft.Office.Desktop* | Remove-AppxPackage
:: Get-AppxPackage -allusers MicrosoftTeams | Remove-AppxPackage
:: Get-AppxPackage -allusers *3dbuilder* | Remove-AppxPackage
:: Get-AppxPackage -AllUsers *onenote* | Remove-AppxPackage
:: Get-AppxPackage -AllUsers Disney.37853FC22B2CE  | Remove-AppxPackage
:: Get-AppxPackage -AllUsers *SkypeApp* | Remove-AppxPackage
:: Get-AppxPackage -AllUsers *SpotifyAB.SpotifyMusic* | Remove-AppxPackage
:: Get-AppxPackage -AllUsers *xbox* | Remove-AppxPackage
:: sc delete XblAuthManager
:: sc delete XblGameSave
:: sc delete XboxNetApiSvc
:: sc delete XboxGipSvc
:: reg delete "HKLM\SYSTEM\CurrentControlSet\Services\xbgm" /f
:: schtasks /Change /TN "Microsoft\XblGameSave\XblGameSaveTask" /disable
:: schtasks /Change /TN "Microsoft\XblGameSave\XblGameSaveTaskLogon" /disable
:: reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR" /v AllowGameDVR /t REG_DWORD /d 0 /f
pause
goto :eof

:mainmenu_11
set /p tmpdir="디렉토리: "
IF NOT EXIST "%tmpdir%" mkdir "%tmpdir%"
Reg.exe DELETE HKCU\Environment /v TEMP /f
Reg.exe DELETE HKCU\Environment /v TMP /f
setx TEMP "%tmpdir%" /m
setx TMP "%tmpdir%" /m

pause
goto :eof

:mainmenu_12
:: IF EXIST C:\home\proj\win_batch\autorun.cmd Reg.exe add "HKCU\SOFTWARE\Microsoft\Command Processor" /v "AutoRun" /t REG_SZ /d "C:\home\proj\win_batch\autorun.cmd" /f
SET JQ=%HOME%\bin\jq.exe
SET JSON=%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json

IF NOT EXIST %JQ% goto :eof
IF NOT EXIST %JSON% goto :eof

(
echo .copyOnSelect = true ^|
echo .defaultProfile = (.profiles.list[] ^| select(.name == "\uba85\ub839 \ud504\ub86c\ud504\ud2b8" or .name == "Command Prompt"^) ^| .guid ^) ^|
echo .profiles.defaults = {"font": {"face": "Monoplex KR"}} ^|
echo .profiles.list ^|= map(if .guid == "{0caa0dad-35be-5f56-a8ff-afceeeaa6101}" then
::echo     .commandline = "%%SystemRoot%%\\System32\\cmd.exe /k C:\\home\\autorun.cmd" ^| .startingDirectory = "C:\\home"
echo     .startingDirectory = "C:\\home"
echo  else . end^) ^|
echo .profiles.list = (
echo    [.profiles.list[] ^| select(.name == "\uba85\ub839 \ud504\ub86c\ud504\ud2b8" or .name == "Command Prompt"^)] +
echo    [.profiles.list[] ^| select(.name ^^!= "\uba85\ub839 \ud504\ub86c\ud504\ud2b8" and .name ^^!= "Command Prompt"^)]
echo ^)
) > %TEMP%\temp.jq

%JQ% -f %TEMP%\temp.jq %JSON% > %TEMP%\temp.json
copy %TEMP%\temp.json %JSON%

del %TEMP%\temp.jq
del %TEMP%\temp.json

Reg.exe add "HKCU\Console\%%%%Startup" /v "DelegationConsole" /t REG_SZ /d "{2EACA947-7F5F-4CFA-BA87-8F7FBEEFBE69}" /f
Reg.exe add "HKCU\Console\%%%%Startup" /v "DelegationTerminal" /t REG_SZ /d "{E12CFF52-A866-4C77-9A90-F570A7AA2C6B}" /f

pause
goto :eof

:mainmenu_13
start %SystemRoot%\TEMP
start %USERPROFILE%\AppData\Local\Temp

pause
goto :eof

:mainmenu_14
echo PC시간을 UTC 로설정
Reg.exe add "HKEY_LOCAL_MACHINE\System\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d "1" /f

pause
goto :eof

:mainmenu_15
set /p DRVDIR="디렉토리: "
IF NOT EXIST "%DRVDIR%" mkdir "%DRVDIR%"
Dism.exe /Online /Export-Driver "/Destination:%DRVDIR%"

pause
goto :eof

:mainmenu_16
set /p DRVDIR="디렉토리: "
pnputil.exe /add-driver "%DRVDIR%\*.inf" /subdirs /install
start devmgmt.msc

pause
goto :eof

:mainmenu_17
Reg.exe add "HKLM\SYSTEM\Setup\LabConfig" /v "BypassTPMCheck" /t REG_DWORD /d "1" /f
Reg.exe add "HKLM\SYSTEM\Setup\LabConfig" /v "BypassSecureBootCheck" /t REG_DWORD /d "1" /f
Reg.exe add "HKLM\SYSTEM\Setup\LabConfig" /v "BypassRAMCheck" /t REG_DWORD /d "1" /f
Reg.exe add "HKLM\SYSTEM\Setup\LabConfig" /v "BypassStorageCheck" /t REG_DWORD /d "1" /f
Reg.exe add "HKLM\SYSTEM\Setup\LabConfig" /v "BypassCPUCheck" /t REG_DWORD /d "1" /f

pause
goto :eof

:mainmenu_18
Reg.exe add HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\OOBE /v BypassNRO /t REG_DWORD /d 1 /f

pause
goto :eof

:mainmenu_19
dism /online /Cleanup-Image /StartComponentCleanup /ResetBase

pause
goto :eof

:mainmenu_20

%HOME%\bin\gsudo.exe --ti %HOME%\local\bin\regjump.exe HKLM\SYSTEM\CurrentControlSet\Services\BTHPORT\Parameters\Keys

goto :eof

:mainmenu_21

powershell -Command "Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-Management-PowerShell -All"
:: DISM /Online /Add-Capability /CapabilityName:WMIC~~~~

goto :eof


:mainmenu_22
powershell -Command ^
"^
[System.IO.File]::WriteAllBytes('C:\ProgramData\Microsoft\Windows\ClipSVC\GenuineTicket\Pro.xml', ^
[Convert]::FromBase64String('^
PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz48Z2VudWluZUF1dGhvcml6YXRpb24geG1sbnM9Imh0dHA6Ly93d3cubWljcm9zb2Z0LmNvbS9EUk0v^
U0wvR2VudWluZUF1dGhvcml6YXRpb24vMS4wIj48dmVyc2lvbj4xLjA8L3ZlcnNpb24+PGdlbnVpbmVQcm9wZXJ0aWVzIG9yaWdpbj0ic3BwY2xpZW50Ij48cHJvcGVy^
dGllcz5PQTN4T3JpZ2luYWxQcm9kdWN0SWQ9O09BM3hPcmlnaW5hbFByb2R1Y3RLZXk9O1Nlc3Npb25JZD1Ud0JUQUUwQVlRQnFBRzhBY2dCV0FHVUFjZ0J6QUdrQWJ3^
QnVBRDBBTlFBN0FFOEFVd0JOQUdrQWJnQnZBSElBVmdCbEFISUFjd0JwQUc4QWJnQTlBREVBT3dCUEFGTUFVQUJzQUdFQWRBQm1BRzhBY2dCdEFFa0FaQUE5QURJQU93^
QlFBRkFBUFFBd0FEc0FVQUJtQUc0QVBRQk5BR2tBWXdCeUFHOEFjd0J2QUdZQWRBQXVBRmNBYVFCdUFHUUFid0IzQUhNQUxnQTBBRGdBTGdCWUFERUFPUUF0QURrQU9B^
QTRBRFFBTVFCZkFEZ0Fkd0JsQUdzQWVRQmlBRE1BWkFBNEFHSUFZZ0IzQUdVQU93QlFBRXNBWlFCNUFFa0FTUUJFQUQwQU1nQXlBREVBTXdBd0FEWUFOQUExQURJQU13^
QTBBREFBTVFBeEFEVUFOZ0EzQURjQU9RQTJBRE1BT1FBMkFEUUFNZ0EyQURFQU1nQTFBRGtBTWdBMUFEQUFOQUF4QURFQU5RQTRBRGtBTkFBNUFETUFOUUExQURBQU1B^
QXpBRGtBTVFBNUFEa0FPUUEwQURBQU5BQXpBREVBTlFBNEFEWUFPQUE0QURZQU93QUFBQT09O1RpbWVTdGFtcENsaWVudD0yMDIyLTEwLTExVDEyOjAwOjAwWjwvcHJv^
cGVydGllcz48c2lnbmF0dXJlcz48c2lnbmF0dXJlIG5hbWU9ImNsaWVudExvY2tib3hLZXkiIG1ldGhvZD0icnNhLXNoYTI1NiI+emRMS2tiVzNpWmR1UnBSZGNPOG1C^
VEh2Y285YWkwNTFVenlCQllCWWN0bTlSaWFDS2IyS3IvdlIrT3NpZkVDQSt1QTMzWW5MbEJneWVhbHJweUNncWFINVIrUlZvUFZSL1VySmIwVFZ2WWR4aWxHRUlaaEgx^
YUU2T2pQblZpRVhnMzhSb0FBWlVPVnFxdkNIZzlLcW9TTzBrUEdiWVZlaUxzUzVNd29iQVo0PTwvc2lnbmF0dXJlPjwvc2lnbmF0dXJlcz48L2dlbnVpbmVQcm9wZXJ0^
aWVzPjwvZ2VudWluZUF1dGhvcml6YXRpb24+'))"

cscript "%SystemRoot%\System32\slmgr.vbs" /ipk "VK7JG-NPHTM-C97JM-9MPGT-3V66T"
cscript "%SystemRoot%\System32\slmgr.vbs" /dlv

pause
goto :eof

:mainmenu_23
set "Office16O365ProPlusR=H8DN8-Y2YP3-CR9JT-DHDR9-C7GP3"
set "Office16O365BusinessR=Y9NF9-M2QWD-FF6RJ-QJW36-RRF2T"
set "Office16O365SmallBusPremR=2QCNB-RMDKJ-GC8PB-7QGQV-7QTQJ"
set "Office16O365HomePremR=3NMDC-G7C3W-68RGP-CB4MH-4CXCH"
set "Office16O365AppsBasicR=3HYJN-9KG99-F8VG9-V3DT8-JFMHV"

set "Office24ProPlus2024R=VWCNX-7FKBD-FHJYG-XBR4B-88KC6"
set "Office24ProPlus2024VL=4YV2J-VNG7W-YGTP3-443TK-TF8CP"
set "Office24Standard2024VL=GVG6N-6WCHH-K2MVP-RQ78V-3J7GJ"

set "Office16ProPlus2021R=8WXTP-MN628-KY44G-VJWCK-C7PCF"
set "Office16ProPlus2021VL=RNHJY-DTFXW-HW9F8-4982D-MD2CW"
set "Office16Standard2021R=HXNXB-J4JGM-TCF44-2X2CV-FJVVH"
set "Office16Standard2021VL=2CJN4-C9XK2-HFPQ6-YH498-82TXH"

set "Office16ProPlus2019R=BN4XJ-R9DYY-96W48-YK8DM-MY7PY"
set "Office16ProPlus2019VL=T8YBN-4YV3X-KK24Q-QXBD7-T3C63"
set "Office16Standard2019R=NDGVM-MD27H-2XHVC-KDDX2-YKP74"
set "Office16Standard2019VL=NT3V6-XMBK7-Q66MF-VMKR4-FC33M"

set "Office16ProPlusR=GM43N-F742Q-6JDDK-M622J-J8GDV"
set "Office16ProPlusVL=FNVK8-8DVCJ-F7X3J-KGVQB-RC2QY"
set "Office16StandardR=2FPWN-4H6CM-KD8QQ-8HCHC-P9XYW"
set "Office16StandardVL=WHGMQ-JNMGT-MDQVF-WDR69-KQBWC"

echo Office Product를 확인하고 있습니다.
set "o16c2r="
set "HOOK_PATH="
set "INSTALL_PATH="
for /f "skip=2 tokens=2*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Office\15.0\Common\InstallRoot" /v Path 2^>nul') do set "INSTALL_PATH=%%b"
IF EXIST "%INSTALL_PATH%\*Picker.dll" (
    SET "HOOK_PATH=%INSTALL_PATH%"
    SET "OSPP=%INSTALL_PATH%\ospp.vbs"
)

set "INSTALL_PATH="
for /f "skip=2 tokens=2*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Office\16.0\Common\InstallRoot" /v Path 2^>nul') do set "INSTALL_PATH=%%b"
IF EXIST "%INSTALL_PATH%\*Picker.dll" (
    SET "HOOK_PATH=%INSTALL_PATH%"
    SET "OSPP=%INSTALL_PATH%\ospp.vbs"
)

set "INSTALL_PATH="
for /f "skip=2 tokens=2*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Office\ClickToRun" /v InstallPath 2^>nul') do set "INSTALL_PATH=%%b"
IF EXIST "%INSTALL_PATH%\root\Licenses16\ProPlus*.xrm-ms" (
    SET "HOOK_PATH=%INSTALL_PATH%\root\vfs\System"
    IF EXIST "%INSTALL_PATH%\root\Office16\ospp.vbs" SET "OSPP=%INSTALL_PATH%\root\Office16\ospp.vbs"
    IF EXIST "%INSTALL_PATH%\Office16\ospp.vbs" SET "OSPP=%INSTALL_PATH%\Office16\ospp.vbs"
    SET "o16c2r=1"
)

IF NOT DEFINED OSPP (
    echo "설치된 Office가 없습니다."
    pause
    goto :eof
)

for /f "tokens=5 delims=_ " %%A IN ('cscript //nologo "%OSPP%" /dstatus ^| findstr /r /c:"^LICENSE NAME:.*Standard"') do set "OFCLIC_NAME=%%A"
for /f "tokens=5 delims=_ " %%A IN ('cscript //nologo "%OSPP%" /dstatus ^| findstr /r /c:"^LICENSE NAME:.*ProPlus"') do set "OFCLIC_NAME=%%A"
for /f "tokens=5 delims=_ " %%A IN ('cscript //nologo "%OSPP%" /dstatus ^| findstr /r /c:"^LICENSE NAME:.*O365"') do set "OFCLIC_NAME=%%A"
CALL set "PIDKEY=%%%OFCLIC_NAME%%%"

IF NOT DEFINED PIDKEY (
    echo %OFCLIC_NAME% 에 대한 Product Key를 찾을 수 없습니다.
    SET /P "PIDKEY=Product Key를 입력하세요: "
)

echo.
echo Product Name: [%OFCLIC_NAME%]
echo Office Hook : [%HOOK_PATH%]
echo Product Key : [%PIDKEY%]
echo.

if exist "%HOOK_PATH%\sppcs.dll" del "%HOOK_PATH%\sppcs.dll"
if exist "%HOOK_PATH%\sppc.dll" del "%HOOK_PATH%\sppc.dll"

mklink "%HOOK_PATH%\sppcs.dll" "%windir%\System32\sppc.dll"
powershell -Command ^
"^
$p=[Environment]::ExpandEnvironmentVariables('%HOOK_PATH%\sppc.dll'); ^
[System.IO.File]::WriteAllBytes($p, [Convert]::FromBase64String('^
TVqQAAMAAAAEAAAA//8AALgAAAAAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgAAAAA4fug4AtAnNIbgBTM0hVGhpcyBwcm9ncmFtIGNhbm5v^
dCBiZSBydW4gaW4gRE9TIG1vZGUuDQ0KJAAAAAAAAABQRQAAZIYHAG9C8GUAAAAAAAAAAPAALiILAgIqAAIAAAAeAAAAAAAA+RAAAAAQAAAAAJIxAgAAAAAQAAAAAgAA^
BAAAAAAAAAAGAAAAAAAAAACQAAAABAAAbpoAAAIAYAEAACAAAAAAAAAQAAAAAAAAAAAQAAAAAAAAEAAAAAAAAAAAAAAQAAAAAFAAAI0QAAAAcAAAUAEAAACAAAB4AwAA^
ADAAACQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAiHAAADgAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAudGV4dAAAAFABAAAAEAAAAAIAAAAEAAAAAAAAAAAAAAAAAAAgAABgLnJkYXRhAAAgAAAAACAAAAACAAAABgAAAAAAAAAAAAAAAAAAQAAAQC5wZGF0YQAA^
JAAAAAAwAAAAAgAAAAgAAAAAAAAAAAAAAAAAAEAAAEAueGRhdGEAACAAAAAAQAAAAAIAAAAKAAAAAAAAAAAAAAAAAABAAABALmVkYXRhAACNEAAAAFAAAAASAAAADAAA^
AAAAAAAAAAAAAAAAQAAAQC5pZGF0YQAAUAEAAABwAAAAAgAAAB4AAAAAAAAAAAAAAAAAAEAAAMAucnNyYwAAAHgDAAAAgAAAAAQAAAAgAAAAAAAAAAAAAAAAAABAAABA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFNIg+xAMcBFMcBFMclIiUQkOEiNRCQ4SIlEJChIjUQk^
NEiJRCQgRIlEJDRMjQXODwAA6OkAAABIi0wkOEiLHV1gAACFwHUlRItEJDRIjRW3DwAA/xVXYAAASItMJDhIhcB0Cf/TuAEAAADrBP/TMcBIg8RAW8NBVUFUVVdWU0iD^
7Dgx/0yLrCSQAAAATIukJJgAAABMiWwkIEiJzUyJZCQo6IIAAACJxoXAdT5BO30AczhIa98oSYsUJEgB2oN6EAB0IkiJ6eg1////hcB1FkkDHCQxwEjHQxABAAAASIlD^
GEiJQyBI/8frwonwSIPEOFteX11BXEFdw7gBAAAAw5D/JZpfAACQkA8fhAAAAAAA/yWaXwAAkJAPH4QAAAAAAP8lal8AAJCQ/yVaXwAAkJD//////////wAAAAAAAAAA^
//////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
TgBhAG0AZQAAAEcAcgBhAGMAZQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAdhAAAABAAAB2EAAA+RAAAAhAAAD5EAAA/xAAABxAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEFAgAFcgEwAQwHAAxiCDAHYAZwBVAEwALQAAABAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAG9C8GUAAAAAxlIAAAEAAABDAAAAQwAAAChQAAA0UQAAQFIAAM9SAADvUgAABVMAAClTAABdUwAAoVMAAOlTAAAXVAAANVQAAGdUAACdVAAA41QAAC1VAABhVQAA^
n1UAANNVAAANVgAAO1YAAHFWAACvVgAAz1YAAPtWAAB2EAAAUVcAAG9XAACfVwAA01cAABFYAABNWAAAb1gAAKVYAADNWAAABVkAAEFZAABtWQAAp1kAALtZAAD7WQAA^
OVoAAE9aAAB1WgAAnVoAANNaAAAHWwAAPVsAAGlbAAClWwAA41sAAA1cAAA5XAAAiVwAANFcAAARXQAAWV0AAKNdAADxXQAAG14AAEdeAACHXgAAu14AAOdeAAArXwAA^
W18AALVfAADrXwAAJ2AAAF1gAADiUgAA/VIAABpTAABGUwAAglMAAMhTAAADVAAAKVQAAFFUAACFVAAAw1QAAAtVAABKVQAAg1UAALxVAADzVQAAJ1YAAFlWAACTVgAA^
wlYAAOhWAAAZVwAAMVcAAGNXAACKVwAAvFcAAPVXAAAyWAAAYVgAAI1YAAC8WAAA7FgAACZZAABaWQAAjVkAALRZAADeWQAAHVoAAEdaAABlWgAAjFoAALtaAADwWgAA^
JVsAAFZbAACKWwAAx1sAAPtbAAAmXAAAZFwAALBcAAD0XAAAOF0AAIFdAADNXQAACV4AADReAABqXgAApF4AANReAAAMXwAARl8AAItfAADTXwAADGAAAEVgAAB4YAAA^
AAABAAIAAwAEAAUABgAHAAgACQAKAAsADAANAA4ADwAQABEAEgATABQAFQAWABcAGAAZABoAGwAcAB0AHgAfACAAIQAiACMAJAAlACYAJwAoACkAKgArACwALQAuAC8A^
MAAxADIAMwA0ADUANgA3ADgAOQA6ADsAPAA9AD4APwBAAEEAQgBzcHBjLmRsbABTUFBDUy5TTENhbGxTZXJ2ZXIAU0xDYWxsU2VydmVyAFNQUENTLlNMQ2xvc2UAU0xD^
bG9zZQBTUFBDUy5TTENvbnN1bWVSaWdodABTTENvbnN1bWVSaWdodABTUFBDUy5TTERlcG9zaXRNaWdyYXRpb25CbG9iAFNMRGVwb3NpdE1pZ3JhdGlvbkJsb2IAU1BQ^
Q1MuU0xEZXBvc2l0T2ZmbGluZUNvbmZpcm1hdGlvbklkAFNMRGVwb3NpdE9mZmxpbmVDb25maXJtYXRpb25JZABTUFBDUy5TTERlcG9zaXRPZmZsaW5lQ29uZmlybWF0^
aW9uSWRFeABTTERlcG9zaXRPZmZsaW5lQ29uZmlybWF0aW9uSWRFeABTUFBDUy5TTERlcG9zaXRTdG9yZVRva2VuAFNMRGVwb3NpdFN0b3JlVG9rZW4AU1BQQ1MuU0xG^
aXJlRXZlbnQAU0xGaXJlRXZlbnQAU1BQQ1MuU0xHYXRoZXJNaWdyYXRpb25CbG9iAFNMR2F0aGVyTWlncmF0aW9uQmxvYgBTUFBDUy5TTEdhdGhlck1pZ3JhdGlvbkJs^
b2JFeABTTEdhdGhlck1pZ3JhdGlvbkJsb2JFeABTUFBDUy5TTEdlbmVyYXRlT2ZmbGluZUluc3RhbGxhdGlvbklkAFNMR2VuZXJhdGVPZmZsaW5lSW5zdGFsbGF0aW9u^
SWQAU1BQQ1MuU0xHZW5lcmF0ZU9mZmxpbmVJbnN0YWxsYXRpb25JZEV4AFNMR2VuZXJhdGVPZmZsaW5lSW5zdGFsbGF0aW9uSWRFeABTUFBDUy5TTEdldEFjdGl2ZUxp^
Y2Vuc2VJbmZvAFNMR2V0QWN0aXZlTGljZW5zZUluZm8AU1BQQ1MuU0xHZXRBcHBsaWNhdGlvbkluZm9ybWF0aW9uAFNMR2V0QXBwbGljYXRpb25JbmZvcm1hdGlvbgBT^
UFBDUy5TTEdldEFwcGxpY2F0aW9uUG9saWN5AFNMR2V0QXBwbGljYXRpb25Qb2xpY3kAU1BQQ1MuU0xHZXRBdXRoZW50aWNhdGlvblJlc3VsdABTTEdldEF1dGhlbnRp^
Y2F0aW9uUmVzdWx0AFNQUENTLlNMR2V0RW5jcnlwdGVkUElERXgAU0xHZXRFbmNyeXB0ZWRQSURFeABTUFBDUy5TTEdldEdlbnVpbmVJbmZvcm1hdGlvbgBTTEdldEdl^
bnVpbmVJbmZvcm1hdGlvbgBTUFBDUy5TTEdldEluc3RhbGxlZFByb2R1Y3RLZXlJZHMAU0xHZXRJbnN0YWxsZWRQcm9kdWN0S2V5SWRzAFNQUENTLlNMR2V0TGljZW5z^
ZQBTTEdldExpY2Vuc2UAU1BQQ1MuU0xHZXRMaWNlbnNlRmlsZUlkAFNMR2V0TGljZW5zZUZpbGVJZABTUFBDUy5TTEdldExpY2Vuc2VJbmZvcm1hdGlvbgBTTEdldExp^
Y2Vuc2VJbmZvcm1hdGlvbgBTTEdldExpY2Vuc2luZ1N0YXR1c0luZm9ybWF0aW9uAFNQUENTLlNMR2V0UEtleUlkAFNMR2V0UEtleUlkAFNQUENTLlNMR2V0UEtleUlu^
Zm9ybWF0aW9uAFNMR2V0UEtleUluZm9ybWF0aW9uAFNQUENTLlNMR2V0UG9saWN5SW5mb3JtYXRpb24AU0xHZXRQb2xpY3lJbmZvcm1hdGlvbgBTUFBDUy5TTEdldFBv^
bGljeUluZm9ybWF0aW9uRFdPUkQAU0xHZXRQb2xpY3lJbmZvcm1hdGlvbkRXT1JEAFNQUENTLlNMR2V0UHJvZHVjdFNrdUluZm9ybWF0aW9uAFNMR2V0UHJvZHVjdFNr^
dUluZm9ybWF0aW9uAFNQUENTLlNMR2V0U0xJRExpc3QAU0xHZXRTTElETGlzdABTUFBDUy5TTEdldFNlcnZpY2VJbmZvcm1hdGlvbgBTTEdldFNlcnZpY2VJbmZvcm1h^
dGlvbgBTUFBDUy5TTEluc3RhbGxMaWNlbnNlAFNMSW5zdGFsbExpY2Vuc2UAU1BQQ1MuU0xJbnN0YWxsUHJvb2ZPZlB1cmNoYXNlAFNMSW5zdGFsbFByb29mT2ZQdXJj^
aGFzZQBTUFBDUy5TTEluc3RhbGxQcm9vZk9mUHVyY2hhc2VFeABTTEluc3RhbGxQcm9vZk9mUHVyY2hhc2VFeABTUFBDUy5TTElzR2VudWluZUxvY2FsRXgAU0xJc0dl^
bnVpbmVMb2NhbEV4AFNQUENTLlNMTG9hZEFwcGxpY2F0aW9uUG9saWNpZXMAU0xMb2FkQXBwbGljYXRpb25Qb2xpY2llcwBTUFBDUy5TTE9wZW4AU0xPcGVuAFNQUENT^
LlNMUGVyc2lzdEFwcGxpY2F0aW9uUG9saWNpZXMAU0xQZXJzaXN0QXBwbGljYXRpb25Qb2xpY2llcwBTUFBDUy5TTFBlcnNpc3RSVFNQYXlsb2FkT3ZlcnJpZGUAU0xQ^
ZXJzaXN0UlRTUGF5bG9hZE92ZXJyaWRlAFNQUENTLlNMUmVBcm0AU0xSZUFybQBTUFBDUy5TTFJlZ2lzdGVyRXZlbnQAU0xSZWdpc3RlckV2ZW50AFNQUENTLlNMUmVn^
aXN0ZXJQbHVnaW4AU0xSZWdpc3RlclBsdWdpbgBTUFBDUy5TTFNldEF1dGhlbnRpY2F0aW9uRGF0YQBTTFNldEF1dGhlbnRpY2F0aW9uRGF0YQBTUFBDUy5TTFNldEN1^
cnJlbnRQcm9kdWN0S2V5AFNMU2V0Q3VycmVudFByb2R1Y3RLZXkAU1BQQ1MuU0xTZXRHZW51aW5lSW5mb3JtYXRpb24AU0xTZXRHZW51aW5lSW5mb3JtYXRpb24AU1BQ^
Q1MuU0xVbmluc3RhbGxMaWNlbnNlAFNMVW5pbnN0YWxsTGljZW5zZQBTUFBDUy5TTFVuaW5zdGFsbFByb29mT2ZQdXJjaGFzZQBTTFVuaW5zdGFsbFByb29mT2ZQdXJj^
aGFzZQBTUFBDUy5TTFVubG9hZEFwcGxpY2F0aW9uUG9saWNpZXMAU0xVbmxvYWRBcHBsaWNhdGlvblBvbGljaWVzAFNQUENTLlNMVW5yZWdpc3RlckV2ZW50AFNMVW5y^
ZWdpc3RlckV2ZW50AFNQUENTLlNMVW5yZWdpc3RlclBsdWdpbgBTTFVucmVnaXN0ZXJQbHVnaW4AU1BQQ1MuU0xwQXV0aGVudGljYXRlR2VudWluZVRpY2tldFJlc3Bv^
bnNlAFNMcEF1dGhlbnRpY2F0ZUdlbnVpbmVUaWNrZXRSZXNwb25zZQBTUFBDUy5TTHBCZWdpbkdlbnVpbmVUaWNrZXRUcmFuc2FjdGlvbgBTTHBCZWdpbkdlbnVpbmVU^
aWNrZXRUcmFuc2FjdGlvbgBTUFBDUy5TTHBDbGVhckFjdGl2YXRpb25JblByb2dyZXNzAFNMcENsZWFyQWN0aXZhdGlvbkluUHJvZ3Jlc3MAU1BQQ1MuU0xwRGVwb3Np^
dERvd25sZXZlbEdlbnVpbmVUaWNrZXQAU0xwRGVwb3NpdERvd25sZXZlbEdlbnVpbmVUaWNrZXQAU1BQQ1MuU0xwRGVwb3NpdFRva2VuQWN0aXZhdGlvblJlc3BvbnNl^
AFNMcERlcG9zaXRUb2tlbkFjdGl2YXRpb25SZXNwb25zZQBTUFBDUy5TTHBHZW5lcmF0ZVRva2VuQWN0aXZhdGlvbkNoYWxsZW5nZQBTTHBHZW5lcmF0ZVRva2VuQWN0^
aXZhdGlvbkNoYWxsZW5nZQBTUFBDUy5TTHBHZXRHZW51aW5lQmxvYgBTTHBHZXRHZW51aW5lQmxvYgBTUFBDUy5TTHBHZXRHZW51aW5lTG9jYWwAU0xwR2V0R2VudWlu^
ZUxvY2FsAFNQUENTLlNMcEdldExpY2Vuc2VBY3F1aXNpdGlvbkluZm8AU0xwR2V0TGljZW5zZUFjcXVpc2l0aW9uSW5mbwBTUFBDUy5TTHBHZXRNU1BpZEluZm9ybWF0^
aW9uAFNMcEdldE1TUGlkSW5mb3JtYXRpb24AU1BQQ1MuU0xwR2V0TWFjaGluZVVHVUlEAFNMcEdldE1hY2hpbmVVR1VJRABTUFBDUy5TTHBHZXRUb2tlbkFjdGl2YXRp^
b25HcmFudEluZm8AU0xwR2V0VG9rZW5BY3RpdmF0aW9uR3JhbnRJbmZvAFNQUENTLlNMcElBQWN0aXZhdGVQcm9kdWN0AFNMcElBQWN0aXZhdGVQcm9kdWN0AFNQUENT^
LlNMcElzQ3VycmVudEluc3RhbGxlZFByb2R1Y3RLZXlEZWZhdWx0S2V5AFNMcElzQ3VycmVudEluc3RhbGxlZFByb2R1Y3RLZXlEZWZhdWx0S2V5AFNQUENTLlNMcFBy^
b2Nlc3NWTVBpcGVNZXNzYWdlAFNMcFByb2Nlc3NWTVBpcGVNZXNzYWdlAFNQUENTLlNMcFNldEFjdGl2YXRpb25JblByb2dyZXNzAFNMcFNldEFjdGl2YXRpb25JblBy^
b2dyZXNzAFNQUENTLlNMcFRyaWdnZXJTZXJ2aWNlV29ya2VyAFNMcFRyaWdnZXJTZXJ2aWNlV29ya2VyAFNQUENTLlNMcFZMQWN0aXZhdGVQcm9kdWN0AFNMcFZMQWN0^
aXZhdGVQcm9kdWN0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
UHAAAAAAAAAAAAAAIHEAAIhwAABocAAAAAAAAAAAAAAwcQAAoHAAAHhwAAAAAAAAAAAAAERxAACwcAAAAAAAAAAAAAAAAAAAAAAAAAAAAADAcAAAAAAAAOJwAAAAAAAA^
AAAAAAAAAAAAcQAAAAAAAAAAAAAAAAAADHEAAAAAAAAAAAAAAAAAAMBwAAAAAAAA4nAAAAAAAAAAAAAAAAAAAABxAAAAAAAAAAAAAAAAAAAMcQAAAAAAAAAAAAAAAAAA^
AgBTTEdldExpY2Vuc2luZ1N0YXR1c0luZm9ybWF0aW9uAAEAU0xHZXRQcm9kdWN0U2t1SW5mb3JtYXRpb24AAOgDTG9jYWxGcmVlAFEBU3RyU3RyTklXAABwAAAAcAAA^
c3BwY3MuZGxsAAAAFHAAAEtFUk5FTDMyLmRsbAAAAAAocAAAU0hMV0FQSS5kbGwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAEAAAABgAAIAAAAAAAAAAAAAAAAAAAAEAAQAAADAAAIAAAAAAAAAAAAAAAAAAAAEA^
CQQAAEgAAABYgAAAHAMAAAAAAAAAAAAAHAM0AAAAVgBTAF8AVgBFAFIAUwBJAE8ATgBfAEkATgBGAE8AAAAAAL0E7/4AAAEABQAAAAAAAAAFAAAAAAAAAAAAAAAAAAAA^
BAAEAAIAAAAAAAAAAAAAAAAAAAB8AgAAAQBTAHQAcgBpAG4AZwBGAGkAbABlAEkAbgBmAG8AAABYAgAAAQAwADQAMAA5ADAANABFADQAAAB6AC0AAQBDAG8AbQBwAGEA^
bgB5AE4AYQBtAGUAAAAAAEEAbgBvAG0AYQBsAG8AdQBzACAAUwBvAGYAdAB3AGEAcgBlACAARABlAHQAZQByAGkAbwByAGEAdABpAG8AbgAgAEMAbwByAHAAbwByAGEA^
dABpAG8AbgAAAAAAPgALAAEARgBpAGwAZQBEAGUAcwBjAHIAaQBwAHQAaQBvAG4AAAAAAG8AaABvAG8AawAgAFMAUABQAEMAAAAAADAACAABAEYAaQBsAGUAVgBlAHIA^
cwBpAG8AbgAAAAAAMAAuADUALgAwAC4AMAAAACoABQABAEkAbgB0AGUAcgBuAGEAbABOAGEAbQBlAAAAcwBwAHAAYwAAAAAAjAA0AAEATABlAGcAYQBsAEMAbwBwAHkA^
cgBpAGcAaAB0AAAAqQAgADIAMAAyADQAIABBAG4AbwBtAGEAbABvAHUAcwAgAFMAbwBmAHQAdwBhAHIAZQAgAEQAZQB0AGUAcgBpAG8AcgBhAHQAaQBvAG4AIABDAG8A^
cgBwAG8AcgBhAHQAaQBvAG4AAAA6AAkAAQBPAHIAaQBnAGkAbgBhAGwARgBpAGwAZQBuAGEAbQBlAAAAcwBwAHAAYwAuAGQAbABsAAAAAAAsAAYAAQBQAHIAbwBkAHUA^
YwB0AE4AYQBtAGUAAAAAAG8AaABvAG8AawAAADQACAABAFAAcgBvAGQAdQBjAHQAVgBlAHIAcwBpAG8AbgAAADAALgA1AC4AMAAuADAAAABEAAAAAQBWAGEAcgBGAGkA^
bABlAEkAbgBmAG8AAAAAACQABAAAAFQAcgBhAG4AcwBsAGEAdABpAG8AbgAAAAAACQTkBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA^
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA'))^
"

IF DEFINED o16c2r reg add HKCU\Software\Microsoft\Office\16.0\Common\Licensing\Resiliency /v "TimeOfLastHeartbeatFailure" /t REG_SZ /d "2040-01-01T00:00:00Z" /f

echo.
CHOICE /C yn /M "Product Key를 %PIDKEY% 로 변경하시겠습니까? "
if %errorlevel% equ 1 (
    echo.
    cscript "%OSPP%" /inpkey:%PIDKEY%
) else (
    echo.
    echo Product Key를 변경하려면 아래 명령을 관리자 권한으로 실행하세요.
    echo.
    echo cscript "%OSPP%" /inpkey:%PIDKEY%
    echo.
)
pause

goto :eof
