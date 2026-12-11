@echo off
setlocal

set "NSIS=%ProgramFiles(x86)%\NSIS\makensis.exe"
if not exist "%NSIS%" (
  echo Error: NSIS not found at "%NSIS%"
  exit /b 1
)

set "HERE=%~dp0"
set "REPO=%HERE%..\.."
set "CODEC_H=%REPO%\src\CANsub\c_client\c_functions\cansub_codec.h"
set "DLL_DIR=%REPO%\src\CANsub\c_client\c_functions\wizard"
set "CERT=%REPO%\src\CANsub\common\cansub_root_cert.crt"

if not exist "%CODEC_H%" (
  echo Error: Header not found at "%CODEC_H%"
  exit /b 1
)

for /f "usebackq delims=" %%V in (`powershell -NoProfile -Command "$t=Get-Content -Raw '%CODEC_H%'; if($t -notmatch '#define\s+CSB_VERSION\s+0x([0-9A-Fa-f]+)'){exit 1}; $n=[Convert]::ToInt32($Matches[1],16); '{0}.{1}.{2}' -f (($n -shr 16) -band 255), (($n -shr 8) -band 255), ($n -band 255)"`) do set "PRODUCT_VERSION=%%V"
if not defined PRODUCT_VERSION (
  echo Error: Could not read CSB_VERSION from "%CODEC_H%"
  exit /b 1
)

if defined DLL_SOURCE (
  set "DLL=%DLL_SOURCE%"
) else (
  set "DLL=%DLL_DIR%\libcansub_codec.dll"
)
if not exist "%DLL%" (
  echo Error: DLL not found at "%DLL%"
  echo Build it with: make wizard   in src\CANsub\c_client\c_functions
  exit /b 1
)
if not exist "%CERT%" (
  echo Error: Certificate not found at "%CERT%"
  exit /b 1
)

if not exist "%HERE%resource" mkdir "%HERE%resource"
copy /Y "%DLL%" "%HERE%resource\libcansub_codec-%PRODUCT_VERSION%.dll" >nul
copy /Y "%CERT%" "%HERE%resource\" >nul

pushd "%HERE%"
"%NSIS%" /DPRODUCT_VERSION=%PRODUCT_VERSION% "lv-cansub.nsi"
if errorlevel 1 (
  popd
  exit /b 1
)

echo Successfully created lv-cansub-%PRODUCT_VERSION%.exe
popd
endlocal
