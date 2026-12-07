; ============================================================================
; Paraspara Service (C++ Antivirus & Software Manager) — Inno Setup 6 Script
; Split loader-free installer (UseSetupLdr=no): dist\noloader-service\ParasParaService-Setup.exe + .bin
;
; Compile from repo root via build_installers.bat, GitHub Actions, or:
;   ISCC.exe /DSrcDir="staging\service" /DOutDir="dist" installers\ParasParaService.iss
; ============================================================================

#define MyAppName      "Paraspara Service"
#define MyAppVersion   "1.0.29.0"
#define MyAppPublisher "Paraspara Service"
#define MyAppExeName   "ParasParaService.exe"
#define MyAppURL       "https://parasparaservice.com"

#ifndef RootDir
  #define RootDir ".."
#endif

#ifndef OutDir
  #define OutDir RootDir + "\dist\noloader-service"
#endif

#ifndef SrcDir
  #if FileExists(RootDir + "\staging\service\ParasParaService.exe")
    #define SrcDir RootDir + "\staging\service"
  #elif FileExists("dist\ParasParaService\ParasParaService.exe")
    #define SrcDir "dist\ParasParaService"
  #elif FileExists("build\Release\ParasParaService.exe")
    #define SrcDir "build\Release"
  #elif FileExists("build\ParasParaService.exe")
    #define SrcDir "build"
  #else
    #error ParasParaService.exe not found. Extract ParasParaService_Portable.zip into staging\service\ or pass /DSrcDir="..."
  #endif
#endif

[Setup]
; Keep exact AppId from earlier releases so v1.0.29.0 upgrades v1.0.18 cleanly
AppId={{B8F4D02C-5E3A-4F9B-8D22-7C9E3F1B6B28}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
AppCopyright=Copyright (C) 2026 Paraspara Service. All rights reserved.
VersionInfoVersion={#MyAppVersion}
VersionInfoTextVersion={#MyAppVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription=Paraspara Service Antivirus and Software Manager Installer
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppVersion}
DefaultDirName={autopf}\ParasParaService
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
LicenseFile={#RootDir}\LICENSE.txt
OutputDir={#OutDir}
OutputBaseFilename=ParasParaService-Setup
SetupIconFile={#RootDir}\assets\parasparaservice.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName} (Antivirus & Software Manager)
WizardImageFile={#RootDir}\assets\wizard.bmp
WizardSmallImageFile={#RootDir}\assets\wizard-small.bmp
UseSetupLdr=no
Compression=lzma2/normal
SolidCompression=no
WizardStyle=modern
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
ChangesAssociations=no
; Use Windows Restart Manager instead of hidden taskkill.exe
CloseApplications=yes
CloseApplicationsFilter=ParasParaService.exe,analyze_cli.exe
RestartApplications=no
RestartIfNeededByRun=no
DisableWelcomePage=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Shortcuts:"
Name: "autostart"; Description: "Start &Paraspara Service minimized to system tray when Windows starts"; GroupDescription: "Startup:"

[InstallDelete]
; Clean up obsolete files left behind by v1.0.18 and earlier on upgrade
Type: files; Name: "{app}\print_engine.exe"
Type: files; Name: "{app}\assets\icons\printer.png"
Type: files; Name: "{app}\assets\icons\cleaner.png"
Type: files; Name: "{app}\assets\icons\browser.png"
Type: files; Name: "{app}\assets\icons\tools.png"
; Remove duplicate Startup-folder shortcut added by v1.0.18 (replaced by single Registry Run key)
Type: files; Name: "{userstartup}\{#MyAppName}.lnk"
Type: files; Name: "{userstartup}\ParasParaService.cmd"
Type: files; Name: "{commonappdata}\ParasParaService\trial.dat"
Type: files; Name: "{localappdata}\ParasParaService\trial.dat"

[Files]
Source: "{#SrcDir}\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#SrcDir}\analyze_cli.exe"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#SrcDir}\assets\*"; DestDir: "{app}\assets"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#SrcDir}\README.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#RootDir}\LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RootDir}\PRIVACY_POLICY.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Dirs]
Name: "{app}\vault"; Flags: uninsalwaysuninstall

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
; HKA maps to HKLM for admin installs and HKCU for per-user installs (zero Inno 6 warnings)
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ParasParaService"; ValueData: """{app}\{#MyAppExeName}"" --background"; Tasks: autostart; Flags: uninsdeletevalue

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent runasoriginaluser

[UninstallDelete]
Type: filesandordirs; Name: "{app}\vault"
Type: filesandordirs; Name: "{app}\logs"
