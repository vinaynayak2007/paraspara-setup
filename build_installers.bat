@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Paraspara Service - Official Inno Setup 6 Builder
cd /d "%~dp0"

set "SKIP_SUMATRA=0"
set "BUILD_SUITE=0"
set "BUILD_NOLOADER=1"

:parse_args
if "%~1"=="" goto :args_done
if /I "%~1"=="--no-sumatra" set "SKIP_SUMATRA=1"
if /I "%~1"=="--with-suite" set "BUILD_SUITE=1"
if /I "%~1"=="--no-split"   set "BUILD_NOLOADER=0"
shift
goto :parse_args
:args_done

echo.
echo ============================================================================
echo   Paraspara Service - Official Windows Installer Builder (Inno Setup 6)
echo ============================================================================
echo   Expects in this folder (or in .\staging\):
echo     1. ParasParaService_Portable.zip   (C++ Antivirus v1.0.29.0)
echo     2. PS_Tools_Release.zip            (C# 34 Tools + Cloud Printer v1.2.7.0)
echo.
echo   Optional flags:  --no-sumatra   --with-suite   --no-split
echo ============================================================================
echo.

rem ── Locate Inno Setup 6 ISCC.exe ────────────────────────────────────────────
set "ISCC="
if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if exist "%ProgramFiles%\Inno Setup 6\ISCC.exe"      set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"
if exist "%LocalAppData%\Programs\Inno Setup 6\ISCC.exe" set "ISCC=%LocalAppData%\Programs\Inno Setup 6\ISCC.exe"
if not defined ISCC (
  where iscc >nul 2>&1
  if not errorlevel 1 for /f "delims=" %%i in ('where iscc') do set "ISCC=%%i"
)
if not defined ISCC (
  echo [ERROR] Inno Setup 6 ^(ISCC.exe^) was not found.
  echo         Install free from: https://jrsoftware.org/isdl.php
  echo         Or use the included GitHub Actions workflow ^(.github\workflows\build-installers.yml^)
  echo         which compiles on GitHub's free Windows runner with nothing to install.
  goto :fail
)
echo [OK] Compiler: "%ISCC%"

rem ── Locate input portable ZIPs ──────────────────────────────────────────────
set "SVC_ZIP="
if exist "ParasParaService_Portable.zip" set "SVC_ZIP=%cd%\ParasParaService_Portable.zip"
if not defined SVC_ZIP if exist "staging\ParasParaService_Portable.zip" set "SVC_ZIP=%cd%\staging\ParasParaService_Portable.zip"

set "TLS_ZIP="
if exist "PS_Tools_Release.zip" set "TLS_ZIP=%cd%\PS_Tools_Release.zip"
if not defined TLS_ZIP if exist "staging\PS_Tools_Release.zip" set "TLS_ZIP=%cd%\staging\PS_Tools_Release.zip"

if not defined SVC_ZIP if not defined TLS_ZIP (
  echo [ERROR] Neither ParasParaService_Portable.zip nor PS_Tools_Release.zip found.
  echo         Copy both ZIP files into "%cd%" and run build_installers.bat again.
  goto :fail
)

if exist "dist" rmdir /s /q "dist"
mkdir "dist"
if not exist "staging" mkdir "staging"

rem ── Stage C++ ParasParaService ──────────────────────────────────────────────
set "HAVE_SVC=0"
if defined SVC_ZIP (
  echo.
  echo [1/4] Extracting ParasParaService_Portable.zip ...
  if exist "staging\service" rmdir /s /q "staging\service"
  mkdir "staging\service"
  powershell -NoProfile -Command "Expand-Archive -LiteralPath $env:SVC_ZIP -DestinationPath 'staging\service' -Force"
  if errorlevel 1 goto :fail
  if not exist "staging\service\ParasParaService.exe" (
    echo [ERROR] ParasParaService.exe missing inside "%SVC_ZIP%"
    goto :fail
  )
  set "HAVE_SVC=1"
  echo [OK] Staged C++ ParasParaService v1.0.29.0
)

rem ── Stage C# ParasparaTools + optional official SumatraPDF 3.6.1 ───────────
set "HAVE_TLS=0"
if defined TLS_ZIP (
  echo.
  echo [2/4] Extracting PS_Tools_Release.zip ...
  if exist "staging\tools" rmdir /s /q "staging\tools"
  mkdir "staging\tools"
  powershell -NoProfile -Command "Expand-Archive -LiteralPath $env:TLS_ZIP -DestinationPath 'staging\tools' -Force"
  if errorlevel 1 goto :fail
  if not exist "staging\tools\ParasparaTools.exe" (
    echo [ERROR] ParasparaTools.exe missing inside "%TLS_ZIP%"
    goto :fail
  )

  if "!SKIP_SUMATRA!"=="0" (
    if not exist "staging\tools\print_engine.exe" (
      echo       Fetching official SumatraPDF 3.6.1 64-bit ^(print_engine.exe^) ...
      powershell -NoProfile -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $url='https://www.sumatrapdfreader.org/dl/rel/3.6.1/SumatraPDF-3.6.1-64.zip'; $zip='staging\SumatraPDF-3.6.1-64.zip'; $expZip='98B33A518D42986856D225064B0CD2D3643ECF78CBF84AB873D26CC51877A544'; $expExe='719F689B34F47BE8CA105CE8484948474DAFDE0E106BAB599E4A89326070C3D0'; if (-not (Test-Path $zip)) { Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing }; $hZip=(Get-FileHash -Algorithm SHA256 -LiteralPath $zip).Hash; if ($hZip -ne $expZip) { Remove-Item $zip -Force; throw ('SumatraPDF ZIP SHA-256 mismatch: ' + $hZip) }; $tmp='staging\sumatra_tmp'; if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }; Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force; $exe=Join-Path $tmp 'SumatraPDF-3.6.1-64.exe'; $hExe=(Get-FileHash -Algorithm SHA256 -LiteralPath $exe).Hash; if ($hExe -ne $expExe) { throw ('SumatraPDF EXE SHA-256 mismatch: ' + $hExe) }; Copy-Item -LiteralPath $exe -Destination 'staging\tools\print_engine.exe' -Force; Remove-Item $tmp -Recurse -Force; Write-Host '[OK] Verified SumatraPDF 3.6.1 -> staging\tools\print_engine.exe'"
      if errorlevel 1 (
        echo [WARN] Could not download SumatraPDF 3.6.1. Re-run with --no-sumatra to skip,
        echo        or place verified print_engine.exe manually inside staging\tools\.
        goto :fail
      )
    ) else (
      echo [OK] Using existing staging\tools\print_engine.exe
    )
  ) else (
    echo [INFO] Skipping SumatraPDF ^(--no-sumatra^)
  )

  set "HAVE_TLS=1"
  echo [OK] Staged C# ParasparaTools v1.2.7.0
)

rem ── Compile Inno Setup 6 Installers ─────────────────────────────────────────
echo.
echo [3/4] Compiling Inno Setup 6 installers ...

if "!HAVE_SVC!"=="1" (
  echo   -^> ParasParaService-Setup.exe ^(single-file^)
  "%ISCC%" /Q /DRootDir="%cd%" /DSrcDir="%cd%\staging\service" /DOutDir="%cd%\dist" "installers\ParasParaService.iss"
  if errorlevel 1 goto :fail
  powershell -NoProfile -Command "Compress-Archive -LiteralPath 'dist\ParasParaService-Setup.exe' -DestinationPath 'dist\ParasParaService-Setup-CLEAN.zip' -CompressionLevel Optimal -Force"
  if errorlevel 1 goto :fail

  if "!BUILD_NOLOADER!"=="1" (
    echo   -^> ParasParaService-Setup-NoLoader.zip ^(UseSetupLdr=no split^)
    mkdir "dist\noloader-service\ParasParaService-v1.0.29"
    "%ISCC%" /Q /DRootDir="%cd%" /DSrcDir="%cd%\staging\service" /DOutDir="%cd%\dist\noloader-service\ParasParaService-v1.0.29" "installers\ParasParaService-CLEAN.iss"
    if errorlevel 1 goto :fail
    powershell -NoProfile -Command "Compress-Archive -Path 'dist\noloader-service\ParasParaService-v1.0.29' -DestinationPath 'dist\ParasParaService-Setup-NoLoader.zip' -CompressionLevel Optimal -Force"
    if errorlevel 1 goto :fail
    rmdir /s /q "dist\noloader-service"
  )
)

if "!HAVE_TLS!"=="1" (
  echo   -^> ParasparaTools-Setup.exe ^(single-file^)
  "%ISCC%" /Q /DRootDir="%cd%" /DSrcDir="%cd%\staging\tools" /DOutDir="%cd%\dist" "installers\ParasparaTools.iss"
  if errorlevel 1 goto :fail
  powershell -NoProfile -Command "Compress-Archive -LiteralPath 'dist\ParasparaTools-Setup.exe' -DestinationPath 'dist\ParasparaTools-Setup-CLEAN.zip' -CompressionLevel Optimal -Force"
  if errorlevel 1 goto :fail

  if "!BUILD_NOLOADER!"=="1" (
    echo   -^> ParasparaTools-Setup-NoLoader.zip ^(UseSetupLdr=no split^)
    mkdir "dist\noloader-tools\ParasparaTools-v1.2.7"
    "%ISCC%" /Q /DRootDir="%cd%" /DSrcDir="%cd%\staging\tools" /DOutDir="%cd%\dist\noloader-tools\ParasparaTools-v1.2.7" "installers\ParasparaTools-CLEAN.iss"
    if errorlevel 1 goto :fail
    powershell -NoProfile -Command "Compress-Archive -Path 'dist\noloader-tools\ParasparaTools-v1.2.7' -DestinationPath 'dist\ParasparaTools-Setup-NoLoader.zip' -CompressionLevel Optimal -Force"
    if errorlevel 1 goto :fail
    rmdir /s /q "dist\noloader-tools"
  )
)

if "!BUILD_SUITE!"=="1" if "!HAVE_SVC!"=="1" if "!HAVE_TLS!"=="1" (
  echo   -^> ParasparaSuite-Setup.exe ^(combined 2-in-1^)
  "%ISCC%" /Q /DRootDir="%cd%" /DServiceSrcDir="%cd%\staging\service" /DToolsSrcDir="%cd%\staging\tools" /DOutDir="%cd%\dist" "installers\ParasparaSuite.iss"
  if errorlevel 1 goto :fail
  powershell -NoProfile -Command "Compress-Archive -LiteralPath 'dist\ParasparaSuite-Setup.exe' -DestinationPath 'dist\ParasparaSuite-Setup-CLEAN.zip' -CompressionLevel Optimal -Force"
  if errorlevel 1 goto :fail
)

rem ── Generate SHA256SUMS.txt ─────────────────────────────────────────────────
echo.
echo [4/4] Generating dist\SHA256SUMS.txt ...
powershell -NoProfile -Command "$files = Get-ChildItem -Path 'dist' -File | Where-Object { $_.Name -ne 'SHA256SUMS.txt' } | Sort-Object Name; $lines = foreach ($f in $files) { $h = (Get-FileHash -Algorithm SHA256 -LiteralPath $f.FullName).Hash.ToLower(); '{0}  {1}' -f $h, $f.Name }; Set-Content -LiteralPath 'dist\SHA256SUMS.txt' -Value $lines -Encoding ascii; Write-Host ''; Write-Host 'Built release files in .\dist\:'; foreach ($f in $files) { $mb = [math]::Round($f.Length / 1MB, 2); Write-Host ('  {0,-42} {1,12:N0} B  ({2:N2} MB)' -f $f.Name, $f.Length, $mb) }"
if errorlevel 1 goto :fail

echo.
echo ============================================================================
echo   SUCCESS! Upload all files from .\dist\ to a new GitHub Release in:
echo   https://github.com/vinaynayak2007/paraspara-setup/releases/new
echo ============================================================================
echo.
pause
endlocal
exit /b 0

:fail
echo.
echo [FAILED] Installer build did not complete. Check the error above.
echo.
pause
endlocal
exit /b 1
