@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

cd /d "%~dp0"

set "MODE=%~1"
set "PROD=%~2"
set "PROD_NAME="

if /i "%MODE%"=="activate" goto DoActivate

if /i "%PROD%"=="2024pro"   set "PROD_NAME=Office 2024 ProPlus Volume"
if /i "%PROD%"=="2024std"   set "PROD_NAME=Office 2024 Standard Volume"
if /i "%PROD%"=="365"       set "PROD_NAME=Office 365 Business Retail"
if /i "%PROD%"=="project"   set "PROD_NAME=Office 2024 Project Pro Volume"

if not defined PROD_NAME goto :Usage

call :CheckSetup
set "XML_FILE=%~dp0config.xml"

if /i "%MODE%"=="download" goto :DoDownload
if /i "%MODE%"=="install"  goto :DoInstall

goto :Usage

:Usage
echo 사용법:
echo   officedt.bat ^<download^|install^|activate^> ^[2024pro^|2024std^|365^|project^]
echo.
echo        download  오프라인 설치 파일 다운로드
echo        install   오프라인/온라인 설치
echo        activate  Microsoft Activation Scripts (MAS) 실행
echo        2024pro   Office ProPlus2024Volume
echo        2024std   Office Standard2024Volume
echo        365       Office O365BusinessRetail
echo        project   Office ProjectPro2024Volume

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
if /i "%PROD%"=="2024pro" call :GenXmlProPlus2024Volume "%XML_FILE%" "" "" "False"
if /i "%PROD%"=="2024std" call :GenXmlStandard2024Volume "%XML_FILE%" "" "" "False"
if /i "%PROD%"=="365"     call :GenXmlO365BusinessRetail "%XML_FILE%" "" "" "False"
if /i "%PROD%"=="project" call :GenXmlProjectPro2024Volume "%XML_FILE%" "" "" "False"

echo [INFO] %PROD_NAME% 다운로드를 시작합니다...
"%SETUP_EXE%" /download "%XML_FILE%"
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

    if /i "%PROD%"=="2024pro" call :GenXmlProPlus2024Volume "%XML_FILE%" "%SRC_DIR%" "!FOUND_VER!" "False"
    if /i "%PROD%"=="2024std" call :GenXmlStandard2024Volume "%XML_FILE%" "%SRC_DIR%" "!FOUND_VER!" "False"
    if /i "%PROD%"=="365"     call :GenXmlO365BusinessRetail "%XML_FILE%" "%SRC_DIR%" "!FOUND_VER!" "False"
    if /i "%PROD%"=="project" call :GenXmlProjectPro2024Volume "%XML_FILE%" "%SRC_DIR%" "!FOUND_VER!" "False"
) else (
    echo [INFO] 로컬 Office\Data 버전 폴더를 찾을 수 없습니다.
    echo [INFO] XML 생성 중 ^(온라인 다운로드 설치^): %XML_FILE%
    if /i "%PROD%"=="2024pro" call :GenXmlProPlus2024Volume "%XML_FILE%" "" "" "True"
    if /i "%PROD%"=="2024std" call :GenXmlStandard2024Volume "%XML_FILE%" "" "" "True"
    if /i "%PROD%"=="365"     call :GenXmlO365BusinessRetail "%XML_FILE%" "" "" "True"
    if /i "%PROD%"=="project" call :GenXmlProjectPro2024Volume "%XML_FILE%" "" "" "True"
)

echo [INFO] %PROD_NAME% 설치를 시작합니다...
"%SETUP_EXE%" /configure "%XML_FILE%"
set "RC=%ERRORLEVEL%"
echo [INFO] 설치 종료 코드: %RC%
exit /b %RC%

rem ---------------------------------------------------------
rem 서브루틴: ProPlus2024Volume XML 생성
rem 인자: %1=XML경로, %2=SourcePath(선택), %3=Version(선택), %4=AllowCdnFallback
rem ---------------------------------------------------------
:GenXmlProPlus2024Volume
set "OUT_XML=%~1"
set "CFG_SRC=%~2"
set "CFG_VER=%~3"
set "CFG_FALLBACK=%~4"

set "ADD_ATTR=OfficeClientEdition="64" Channel="PerpetualVL2024""
if not "%CFG_SRC%"=="" set "ADD_ATTR=!ADD_ATTR! SourcePath="!CFG_SRC!""
if not "%CFG_VER%"=="" set "ADD_ATTR=!ADD_ATTR! Version="!CFG_VER!""
set "ADD_ATTR=!ADD_ATTR! AllowCdnFallback="!CFG_FALLBACK!""

(
echo ^<Configuration^>
echo   ^<Add !ADD_ATTR!^>
echo     ^<Product ID="ProPlus2024Volume"^>
echo       ^<Language ID="ko-kr" /^>
echo       ^<ExcludeApp ID="Access" /^>
echo       ^<ExcludeApp ID="Lync" /^>
echo       ^<ExcludeApp ID="OneDrive" /^>
echo     ^</Product^>
echo   ^</Add^>
echo   ^<AppSettings^>
echo     ^<User Key="software\microsoft\office\16.0\word\options" Name="developertools" Value="1" App="word16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="font" Value="본문 글꼴, 9" App="excel16" Id="L_NameSize" ParentID="L_Font" Type="REG_SZ" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="developertools" Value="1" App="excel16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="autohyperlink" Value="0" App="excel16" Id="L_Internetandnetworkpathsashyperlinks" ParentID="L_Internetandnetworkpathsashyperlinks" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\powerpoint\options" Name="developertools" Value="1" App="ppt16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo   ^</AppSettings^>
echo ^</Configuration^>
) > "%OUT_XML%"
exit /b 0

rem ---------------------------------------------------------
rem 서브루틴: Standard2024Volume XML 생성
rem 인자: %1=XML경로, %2=SourcePath(선택), %3=Version(선택), %4=AllowCdnFallback
rem ---------------------------------------------------------
:GenXmlStandard2024Volume
set "OUT_XML=%~1"
set "CFG_SRC=%~2"
set "CFG_VER=%~3"
set "CFG_FALLBACK=%~4"

set "ADD_ATTR=OfficeClientEdition="64" Channel="PerpetualVL2024""
if not "%CFG_SRC%"=="" set "ADD_ATTR=!ADD_ATTR! SourcePath="!CFG_SRC!""
if not "%CFG_VER%"=="" set "ADD_ATTR=!ADD_ATTR! Version="!CFG_VER!""
set "ADD_ATTR=!ADD_ATTR! AllowCdnFallback="!CFG_FALLBACK!""

(
echo ^<Configuration^>
echo   ^<Add !ADD_ATTR!^>
echo     ^<Product ID="Standard2024Volume" ^>
echo       ^<Language ID="ko-kr" /^>
echo       ^<ExcludeApp ID="OneDrive" /^>
echo     ^</Product^>
echo   ^</Add^>
echo   ^<AppSettings^>
echo     ^<User Key="software\microsoft\office\16.0\word\options" Name="developertools" Value="1" App="word16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="font" Value="본문 글꼴, 9" App="excel16" Id="L_NameSize" ParentID="L_Font" Type="REG_SZ" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="developertools" Value="1" App="excel16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="autohyperlink" Value="0" App="excel16" Id="L_Internetandnetworkpathsashyperlinks" ParentID="L_Internetandnetworkpathsashyperlinks" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\powerpoint\options" Name="developertools" Value="1" App="ppt16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo   ^</AppSettings^>
echo ^</Configuration^>
) > "%OUT_XML%"
exit /b 0

rem ---------------------------------------------------------
rem 서브루틴: O365BusinessRetail XML 생성
rem 인자: %1=XML경로, %2=SourcePath(선택), %3=Version(선택), %4=AllowCdnFallback
rem ---------------------------------------------------------
:GenXmlO365BusinessRetail
set "OUT_XML=%~1"
set "CFG_SRC=%~2"
set "CFG_VER=%~3"
set "CFG_FALLBACK=%~4"

set "ADD_ATTR=OfficeClientEdition="64" Channel="Current""
if not "%CFG_SRC%"=="" set "ADD_ATTR=!ADD_ATTR! SourcePath="!CFG_SRC!""
if not "%CFG_VER%"=="" set "ADD_ATTR=!ADD_ATTR! Version="!CFG_VER!""
set "ADD_ATTR=!ADD_ATTR! AllowCdnFallback="!CFG_FALLBACK!""

(
echo ^<Configuration^>
echo   ^<Add !ADD_ATTR!^>
echo     ^<Product ID="O365BusinessRetail"^>
echo       ^<Language ID="ko-kr" /^>
echo       ^<ExcludeApp ID="Access" /^>
echo       ^<ExcludeApp ID="Groove" /^>
echo       ^<ExcludeApp ID="Lync" /^>
echo       ^<ExcludeApp ID="OneDrive" /^>
echo       ^<ExcludeApp ID="OutlookForWindows" /^>
echo       ^<ExcludeApp ID="Publisher" /^>
echo       ^<ExcludeApp ID="Teams" /^>
echo     ^</Product^>
echo   ^</Add^>
echo   ^<AppSettings^>
echo     ^<User Key="software\microsoft\office\16.0\word\options" Name="developertools" Value="1" App="word16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="font" Value="본문 글꼴, 9" App="excel16" Id="L_NameSize" ParentID="L_Font" Type="REG_SZ" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="developertools" Value="1" App="excel16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\excel\options" Name="autohyperlink" Value="0" App="excel16" Id="L_Internetandnetworkpathsashyperlinks" ParentID="L_Internetandnetworkpathsashyperlinks" Type="REG_DWORD" /^>
echo     ^<User Key="software\microsoft\office\16.0\powerpoint\options" Name="developertools" Value="1" App="ppt16" Id="L_DisplayDeveloperTab" ParentID="L_DisplayDeveloperTab" Type="REG_DWORD" /^>
echo   ^</AppSettings^>
echo ^</Configuration^>
) > "%OUT_XML%"
exit /b 0

rem ---------------------------------------------------------
rem 서브루틴: ProjectPro2024Volume XML 생성
rem 인자: %1=XML경로, %2=SourcePath(선택), %3=Version(선택), %4=AllowCdnFallback
rem ---------------------------------------------------------
:GenXmlProjectPro2024Volume
set "OUT_XML=%~1"
set "CFG_SRC=%~2"
set "CFG_VER=%~3"
set "CFG_FALLBACK=%~4"

set "ADD_ATTR=OfficeClientEdition="64" Channel="PerpetualVL2024""
if not "%CFG_SRC%"=="" set "ADD_ATTR=!ADD_ATTR! SourcePath="!CFG_SRC!""
if not "%CFG_VER%"=="" set "ADD_ATTR=!ADD_ATTR! Version="!CFG_VER!""
set "ADD_ATTR=!ADD_ATTR! AllowCdnFallback="!CFG_FALLBACK!""

(
echo ^<Configuration^>
echo   ^<Add !ADD_ATTR!^>
echo     ^<Product ID="ProjectPro2024Volume"^>
echo       ^<Language ID="ko-kr" /^>
echo     ^</Product^>
echo   ^</Add^>
echo ^</Configuration^>
) > "%OUT_XML%"
exit /b 0
