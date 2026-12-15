set "HOOK_PATH="
set "INSTALL_PATH="
for /f "skip=2 tokens=2*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Office\15.0\Common\InstallRoot" /v Path 2^>nul') do set "INSTALL_PATH=%%b"
IF EXIST "%INSTALL_PATH%\ospp.vbs" (
    SET "HOOK_PATH=%INSTALL_PATH%"
    SET "OSPP=%INSTALL_PATH%\ospp.vbs"
)

set "INSTALL_PATH="
for /f "skip=2 tokens=2*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Office\16.0\Common\InstallRoot" /v Path 2^>nul') do set "INSTALL_PATH=%%b"
IF EXIST "%INSTALL_PATH%\ospp.vbs" (
    SET "HOOK_PATH=%INSTALL_PATH%"
    SET "OSPP=%INSTALL_PATH%\ospp.vbs"
)

set "INSTALL_PATH="
for /f "skip=2 tokens=2*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Office\ClickToRun" /v InstallPath 2^>nul') do set "INSTALL_PATH=%%b"
IF EXIST "%INSTALL_PATH%\root\Office16\ospp.vbs" (
    SET "HOOK_PATH=%INSTALL_PATH%\root\vfs\System"
    SET "OSPP=%INSTALL_PATH%\root\Office16\ospp.vbs"
)

for /f "tokens=2 delims=," %%A in ('cscript //nologo "%OSPP%" /dstatus ^| findstr /b /c:"LICENSE NAME:"') do for /f "tokens=1 delims= " %%B in ("%%A") do set "TARGET_NAME=%%B"

set "Office16Standard2024VL_MAK_AE=GVG6N-6WCHH-K2MVP-RQ78V-3J7GJ"
set "Office16Standard2021R_Retail=HXNXB-J4JGM-TCF44-2X2CV-FJVVH"
set "Office16Standard2021VL_MAK_AE=2CJN4-C9XK2-HFPQ6-YH498-82TXH"
set "Office16StandardSPLA2021VL_MAK_AE=BQWDW-NJ9YF-P7Y79-H6DCT-MKQ9C"
set "Office16Standard2019R_Retail=NDGVM-MD27H-2XHVC-KDDX2-YKP74"
set "Office16Standard2019VL_MAK_AE=NT3V6-XMBK7-Q66MF-VMKR4-FC33M"
set "Office16StandardR_Retail=2FPWN-4H6CM-KD8QQ-8HCHC-P9XYW"
set "Office16StandardVL_MAK=WHGMQ-JNMGT-MDQVF-WDR69-KQBWC"
set "Office16O365ProPlusR_Subscription2=H8DN8-Y2YP3-CR9JT-DHDR9-C7GP3"
set "Office16ProPlus2024R_Retail=VWCNX-7FKBD-FHJYG-XBR4B-88KC6"
set "Office16ProPlus2024VL_MAK_AE=4YV2J-VNG7W-YGTP3-443TK-TF8CP"
set "Office16ProPlus2021R_Retail=8WXTP-MN628-KY44G-VJWCK-C7PCF"
set "Office16ProPlus2021VL_MAK_AE=RNHJY-DTFXW-HW9F8-4982D-MD2CW"
set "Office16ProPlusSPLA2021VL_MAK_AE=JRJNJ-33M7C-R73X3-P9XF7-R9F6M"
set "Office16ProPlus2019R_Retail=BN4XJ-R9DYY-96W48-YK8DM-MY7PY"
set "Office16ProPlus2019VL_MAK_AE=T8YBN-4YV3X-KK24Q-QXBD7-T3C63"
set "Office16ProPlusR_Retail=GM43N-F742Q-6JDDK-M622J-J8GDV"
set "Office16ProPlusVL_MAK=FNVK8-8DVCJ-F7X3J-KGVQB-RC2QY"
set "Office16O365AppsBasicR_Subscription=3HYJN-9KG99-F8VG9-V3DT8-JFMHV"
set "Office16O365BusinessR_SubTest=Y9NF9-M2QWD-FF6RJ-QJW36-RRF2T"
set "Office16O365HomePremR_SubTest1=3NMDC-G7C3W-68RGP-CB4MH-4CXCH"
set "Office16O365SmallBusPremR_Subscription2=2QCNB-RMDKJ-GC8PB-7QGQV-7QTQJ"

CALL set "PIDKEY=%%%TARGET_NAME%%%"
IF NOT DEFINED PIDKEY SET /P "PIDKEY=PIDKEY를 입력하세요: "

echo HOOK: [%HOOK_PATH%]
echo NAME: [%TARGET_NAME%]
echo PIDKEY: [%PIDKEY%]
