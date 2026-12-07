@echo off
setlocal
echo ============================================================
echo  Paraspara Installer Builder ^(Inno Setup 6^)
echo  - Paraspara Service  v1.2.8  ^(C# 34 Tools + Cloud Printer^)
echo  - Paraspara Security v1.0.30 ^(C++ Antivirus + Cleaner^)
echo  - Paraspara Suite    2-in-1  ^(Both on 1 PC^)
echo ============================================================
set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" (
  echo ERROR: Inno Setup 6 ^(ISCC.exe^) not found.
  echo Install free from https://jrsoftware.org/isdl.php
  pause
  exit /b 1
)
if not exist staging mkdir staging
if not exist dist mkdir dist
if exist ParasparaService_Portable.zip (
  powershell -NoProfile -Command "Expand-Archive -LiteralPath 'ParasparaService_Portable.zip' -DestinationPath 'staging\service' -Force"
)
if exist ParasparaSecurity_Portable.zip (
  powershell -NoProfile -Command "Expand-Archive -LiteralPath 'ParasparaSecurity_Portable.zip' -DestinationPath 'staging\security' -Force"
)
if exist staging\service\ParasparaService.exe (
  "%ISCC%" installers\ParasparaService.iss || exit /b 1
  powershell -NoProfile -Command "Compress-Archive -LiteralPath 'dist\ParasparaService-Setup.exe' -DestinationPath 'dist\ParasparaService-Setup-CLEAN.zip' -Force"
)
if exist staging\security\ParasparaSecurity.exe (
  "%ISCC%" installers\ParasparaSecurity.iss || exit /b 1
  powershell -NoProfile -Command "Compress-Archive -LiteralPath 'dist\ParasparaSecurity-Setup.exe' -DestinationPath 'dist\ParasparaSecurity-Setup-CLEAN.zip' -Force"
)
if exist staging\service\ParasparaService.exe if exist staging\security\ParasparaSecurity.exe (
  "%ISCC%" installers\ParasparaSuite.iss || exit /b 1
  powershell -NoProfile -Command "Compress-Archive -LiteralPath 'dist\ParasparaSuite-Setup.exe' -DestinationPath 'dist\ParasparaSuite-Setup-CLEAN.zip' -Force"
)
echo Done! Output files are in dist\
pause
