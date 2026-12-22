@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

:: Main
:main
set "COMMAND=%~1"
set "PID=%~2"
call :initOfficeProdList

:: Activate Command
if /i "%COMMAND%"=="activate" goto :DoActivate

:: Check product id
call :getOfficeProd "%PID%"
set "PIDX=%errorlevel%"
if %PIDX% equ 0 goto :Usage

:: Check SETUP_EXE
call :CheckSetup
if %errorlevel% neq 0 goto :Usage

set "XML_FILE=%~dp0config.xml"

:: Run Command
if /i "%COMMAND%"=="download" call :DoDownload %PIDX% "%XML_FILE%" & exit /b !errorlevel!
if /i "%COMMAND%"=="install"  call :DoInstall  %PIDX% "%XML_FILE%" & exit /b !errorlevel!

goto :Usage
exit /b 1

::--------------------------------------------------------------------------
:Usage
echo.
echo Usage:
echo     officedt.bat activate
echo     officedt.bat ^<download^|install^> ^<product id^>
echo.
echo command:
echo     activate  Microsoft Activation Scripts (MAS) 실행
echo     download  오프라인 설치 파일 다운로드
echo     install   오프라인/온라인 설치
echo.
echo product id:
for /L %%i in (1,1,%OPROD_CNT%) do (
    set "PRTPID=!OPROD[%%i].PID!                         "
	echo     !PRTPID:~,25! !OPROD[%%i].NAME!
)
echo.
exit /b 1


:DoActivate
powershell -NoProfile -Command "irm https://get.activated.win | iex"
exit /b 0

:DoDownload
set "i=%~1"
set "XML=%~2"

if "%DEBUG%" == "1" echo i = %i% & echo XML = %XML%

echo [INFO] 다운로드용 XML 생성 중: %XML%
call :GenXmlOffice "%XML%" "!OPROD[%i%].PID!" "!OPROD[%i%].CHANNEL!" "!OPROD[%i%].SUITE!" "" "" "" False

if "%DEBUG%" == "1"  type "%XML%"

echo [INFO] "!OPROD[%i%].NAME!" 다운로드를 시작합니다...

"%SETUP_EXE%" /download "%XML%"
set "RC=%ERRORLEVEL%"
echo [INFO] 설치 종료 코드: %RC%
exit /b %RC%

::--------------------------------------------------------------------------
:DoInstall
set "i=%~1"
set "XML=%~2"

if "%DEBUG%" == "1" echo i = %i% & echo XML = %XML%

set "VER="
set "SRC="
set "ALLOWCDNFALLBACK=True"

if exist "%~dp0Office\Data" (
    for /f "delims=" %%d in ('dir /b /ad /on "%~dp0Office\Data\16.0.*" 2^>nul') do (
        set "VER=%%d"
		set "SRC=%~dp0"
		set "SRC=!SRC:~0,-1!"
		set "ALLOWCDNFALLBACK=False"
    )
)

set "PIDKEY=!OPROD[%i%].KEY!"
echo.
choice /c YN /n /m "기본 PIDKEY(%PIDKEY%)를 설치 시 적용하겠습니까? [Y/N]: "

if errorlevel 2 (
    set "PIDKEY="
    set /p "PIDKEY=새 PIDKEY 입력 (Enter=미설정): "
)

echo [INFO] 설치용 XML 생성 중: %XML%
call :GenXmlOffice "%XML%" "!OPROD[%i%].PID!" "!OPROD[%i%].CHANNEL!" "!OPROD[%i%].SUITE!" "%PIDKEY%" "%SRC%" "%VER%" %ALLOWCDNFALLBACK%

if "%DEBUG%" == "1"  type "%XML%"

echo [INFO] "!OPROD[%i%].NAME!" 설치를 시작합니다...

echo "%SETUP_EXE%" /configure "%XML%"
set "RC=%ERRORLEVEL%"
echo [INFO] 설치 종료 코드: %RC%
exit /b %RC%

::--------------------------------------------------------------------------
:CheckSetup
set "SETUP_EXE=%~dp0setup.exe"

if not exist "%SETUP_EXE%" (
    echo Downloading Office Deployment Tool...
	rem --location 디렉토리끝의 "\" 제거
    for %%I in ("%~dp0.") do winget install --id Microsoft.OfficeDeploymentTool --silent --accept-package-agreements --accept-source-agreements --location "%%~fI"
)

if not exist "%SETUP_EXE%" (
	echo Failed to locate setup.exe
	exit /b 1
)

exit /b 0

:GenXmlOffice
set "OUT_XML=%~1"
set "CFG_PROD=%~2"
set "CFG_PROD_CHANNEL=%~3"
set "CFG_IS_SUITE=%~4"
set "CFG_PIDKEY=%~5"
set "CFG_SRC=%~6"
set "CFG_VER=%~7"
set "CFG_FALLBACK=%~8"

set "PROD_ATTR=ID="!CFG_PROD!""
if not "!CFG_PIDKEY!"=="" set "PROD_ATTR=!PROD_ATTR! PIDKEY="!CFG_PIDKEY!""

set "SRC_ATTR="
set "VER_ATTR="
if not "!CFG_SRC!"=="" set "SRC_ATTR= SourcePath="!CFG_SRC!""
if not "!CFG_VER!"=="" set "VER_ATTR= Version="!CFG_VER!""

(
echo ^<Configuration^>
echo   ^<Add OfficeClientEdition="64" Channel="!CFG_PROD_CHANNEL!"!SRC_ATTR!!VER_ATTR! AllowCdnFallback="!CFG_FALLBACK!"^>
echo     ^<Product !PROD_ATTR!^>
echo       ^<Language ID="ko-kr" /^>
if "!CFG_IS_SUITE!"=="1" (
    echo       ^<ExcludeApp ID="Access" /^>
    echo       ^<ExcludeApp ID="Groove" /^>
    echo       ^<ExcludeApp ID="Lync" /^>
    echo       ^<ExcludeApp ID="OneDrive" /^>
    echo       ^<ExcludeApp ID="OutlookForWindows" /^>
    echo       ^<ExcludeApp ID="Publisher" /^>
    echo       ^<ExcludeApp ID="Teams" /^>
)
echo     ^</Product^>
echo   ^</Add^>
if "!CFG_IS_SUITE!"=="1" (
echo   ^<AppSettings^>
echo     ^<User Key="software\microsoft\office\16.0\word\options" Name="developertools" Value="1" App="word16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="font" Value="본문 글꼴, 9" App="excel16" Id="L_NameSize" ParentID="L_Font" Type="REG_SZ" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="developertools" Value="1" App="excel16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="autohyperlink" Value="0" App="excel16" Id="L_Internetandnetworkpathsashyperlinks" ParentID="L_Internetandnetworkpathsashyperlinks" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\powerpoint\options" Name="developertools" Value="1" App="ppt16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo   ^</AppSettings^>
)
echo ^</Configuration^>
) > "%OUT_XML%"
exit /b 0

:initOfficeProdList
set OPROD_CNT=0
::                      PID                    KEY                       SUITE CHANNEL         NAME
::                      ---------------------- ----------------------------- - --------------- ---------------------------------------------
call :addOfficeProdList ProPlusRetail          N3QMM-GKDT3-JQGX6-7X3MQ-4GBG3 1 Current         "Office Professional Plus 2016"
call :addOfficeProdList ProPlus2019Volume      T8YBN-4YV3X-KK24Q-QXBD7-T3C63 1 PerpetualVL2019 "Office Professional Plus 2019 - Volume"
call :addOfficeProdList ProPlus2019Retail      BN4XJ-R9DYY-96W48-YK8DM-MY7PY 1 Current         "Office Professional Plus 2019"
call :addOfficeProdList ProPlus2021Volume      RNHJY-DTFXW-HW9F8-4982D-MD2CW 1 PerpetualVL2021 "Office LTSC Professional Plus 2021 - Volume"
call :addOfficeProdList ProPlus2021Retail      8WXTP-MN628-KY44G-VJWCK-C7PCF 1 Current         "Office LTSC Professional Plus 2021"
call :addOfficeProdList Standard2021Volume     2CJN4-C9XK2-HFPQ6-YH498-82TXH 1 PerpetualVL2021 "Office LTSC Standard 2021 - Volume"
call :addOfficeProdList ProPlus2024Volume      4YV2J-VNG7W-YGTP3-443TK-TF8CP 1 PerpetualVL2024 "Office LTSC Professional Plus 2024 - Volume"
call :addOfficeProdList ProPlus2024Retail      VWCNX-7FKBD-FHJYG-XBR4B-88KC6 1 Current         "Office LTSC Professional Plus 2024"
call :addOfficeProdList Standard2024Volume     GVG6N-6WCHH-K2MVP-RQ78V-3J7GJ 1 PerpetualVL2024 "Office LTSC Standard 2024 - Volume"
call :addOfficeProdList O365AppsBasicRetail    3HYJN-9KG99-F8VG9-V3DT8-JFMHV 1 Current         "Microsoft 365 Apps Basic"
call :addOfficeProdList O365BusinessRetail     Y9NF9-M2QWD-FF6RJ-QJW36-RRF2T 1 Current         "Microsoft 365 Apps for business"
call :addOfficeProdList O365ProPlusRetail      H8DN8-Y2YP3-CR9JT-DHDR9-C7GP3 1 Current         "Microsoft 365 Apps for enterprise"
call :addOfficeProdList O365SmallBusPremRetail 2QCNB-RMDKJ-GC8PB-7QGQV-7QTQJ 1 Current         "Microsoft 365 Small Business Premium"
call :addOfficeProdList ProjectPro2024Volume   WNFMR-HK4R7-7FJVM-VQ3JC-76HF6 0 PerpetualVL2024 "Project Professional 2024 - Volume"
exit /b %OPROD_CNT%

:getOfficeProd
set "ARG_PID=%~1"
for /L %%i in (1,1,%OPROD_CNT%) do if "!OPROD[%%i].PID!"=="%ARG_PID%" exit /b %%i
exit /b 0

:addOfficeProdlist
set "ARG_PID=%~1"
set "ARG_KEY=%~2"
set "ARG_SUITE=%~3"
set "ARG_CHANNEL=%~4"
set "ARG_NAME=%~5"

set /A OPROD_CNT=%OPROD_CNT%+1
set "OPROD[%OPROD_CNT%].PID=%ARG_PID%"
set "OPROD[%OPROD_CNT%].NAME=%ARG_NAME%"
set "OPROD[%OPROD_CNT%].KEY=%ARG_KEY%"
set "OPROD[%OPROD_CNT%].SUITE=%ARG_SUITE%"
set "OPROD[%OPROD_CNT%].CHANNEL=%ARG_CHANNEL%"

goto :eof
