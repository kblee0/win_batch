@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

cd /d "%~dp0"

set "MODE=%~1"
set "PROD=%~2"

set "OFFICE_SUITE_LIST=ProPlusRetail"
set "OFFICE_SUITE_LIST=%OFFICE_SUITE_LIST% ProPlus2019Volume ProPlus2019Retail"
set "OFFICE_SUITE_LIST=%OFFICE_SUITE_LIST% ProPlus2021Volume ProPlus2021Retail Standard201Volume"
set "OFFICE_SUITE_LIST=%OFFICE_SUITE_LIST% ProPlus2024Volume ProPlus2024Retail Standard2024Volume"
set "OFFICE_SUITE_LIST=%OFFICE_SUITE_LIST% O365AppsBasicRetail O365BusinessRetail O365ProPlusRetail O365SmallBusPremRetail"
set "OFFICE_ADDON_LIST=ProjectPro2024Volume"

if /i "%MODE%"=="activate" goto :DoActivate
if not defined PROD goto :Usage

set "CHANNEL="
for %%A in (%OFFICE_SUITE_LIST%) do if "%%A"=="%PROD%" set "OFFICE_SUITE=1" && set "CHANNEL=Current" && echo %PROD%| findstr /R /C:"[0-9][0-9][0-9][0-9]Volume$">nul && set "CHANNEL=PerpetualVL%PROD:~-10,4%"
for %%A in (%OFFICE_ADDON_LIST%) do if "%%A"=="%PROD%" set "OFFICE_SUITE=0" && set "CHANNEL=Current" && echo %PROD%| findstr /R /C:"[0-9][0-9][0-9][0-9]Volume$">nul && set "CHANNEL=PerpetualVL%PROD:~-10,4%"

if not defined CHANNEL goto :Usage

call :CheckSetup
if errorlevel 1 exit /b 1

set "XML_FILE=%~dp0config.xml"

if /i "%MODE%"=="download" goto :DoDownload
if /i "%MODE%"=="install"  goto :DoInstall

goto :Usage

:Usage
echo.
echo 사용법:
echo   officedt.bat activate            Microsoft Activation Scripts (MAS) 실행
echo   officedt.bat download ^<prodcut^>  오프라인 설치 파일 다운로드
echo   officedt.bat install ^<prodcut^>   오프라인/온라인 설치
echo.
echo   prodcut 목록:
for %%A in (%OFFICE_SUITE_LIST%) do echo      %%A
for %%A in (%OFFICE_ADDON_LIST%) do echo      %%A

exit /b 1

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

:DoActivate
powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://get.activated.win | iex"
exit /b 0

:DoDownload
echo [INFO] 다운로드용 XML 생성 중: %XML_FILE%

del "%XML_FILE%" >nul 2>&1
call :GenXmlOffice "%XML_FILE%" "%PROD%" "%CHANNEL%" "%OFFICE_SUITE%" "" "" "False"

echo [INFO] %PROD%,%CHANNEL% 다운로드를 시작합니다...
echo DDD "%SETUP_EXE%" /download "%XML_FILE%"
set "RC=%ERRORLEVEL%"
echo [INFO] 다운로드 종료 코드: %RC%
exit /b %RC%

:DoInstall
set "SRC_DIR=%~dp0"
if "%SRC_DIR:~-1%"=="\" set "SRC_DIR=%SRC_DIR:~0,-1%"

set "FOUND_VER="
if exist "%SRC_DIR%\Office\Data" (
    for /f "delims=" %%D in ('dir /b /ad /on "%SRC_DIR%\Office\Data\16.0.*" 2^>nul') do (
        set "FOUND_VER=%%D"
    )
)

if defined FOUND_VER (
    echo [INFO] 로컬 버전 폴더 감지: !FOUND_VER!
    echo [INFO] XML 생성 중 ^(오프라인 설치^): %XML_FILE%

    call :GenXmlOffice "%XML_FILE%" "%PROD%" "%CHANNEL%" "%OFFICE_SUITE%" "%SRC_DIR%" "!FOUND_VER!" "False"
) else (
    echo [INFO] 로컬 Office\Data 버전 폴더를 찾을 수 없습니다.
    echo [INFO] XML 생성 중 ^(온라인 다운로드 설치^): %XML_FILE%
    call :GenXmlOffice "%XML_FILE%" "%PROD%" "%CHANNEL%" "%OFFICE_SUITE%" "" "" "True"
)

echo [INFO] %PROD%,%CHANNEL% 설치를 시작합니다...
echo DDDD "%SETUP_EXE%" /configure "%XML_FILE%"
set "RC=%ERRORLEVEL%"
echo [INFO] 설치 종료 코드: %RC%
exit /b %RC%

rem ---------------------------------------------------------
rem 서브루틴: Office XML 생성
rem 인자: %1=XML경로, %2=SourcePath(선택), %3=Version(선택), %4=AllowCdnFallback
rem ---------------------------------------------------------
:GenXmlOffice
set "OUT_XML=%~1"
set "CFG_PROD=%~2"
set "CFG_CHANNEL=%~3"
set "CFG_IS_SUITE=%~4"
set "CFG_SRC=%~5"
set "CFG_VER=%~6"
set "CFG_FALLBACK=%~7"

set "ADD_ATTR=OfficeClientEdition="64" Channel="!CFG_CHANNEL!""
if not "%CFG_SRC%"=="" set "ADD_ATTR=!ADD_ATTR! SourcePath="!CFG_SRC!""
if not "%CFG_VER%"=="" set "ADD_ATTR=!ADD_ATTR! Version="!CFG_VER!""
set "ADD_ATTR=!ADD_ATTR! AllowCdnFallback="!CFG_FALLBACK!""

(
echo ^<Configuration^>
echo   ^<Add !ADD_ATTR!^>
echo     ^<Product ID="!CFG_PROD!"^>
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
if "!OFFICE_SUITE!"=="1" (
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
