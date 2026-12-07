; Paraspara Security (C++ - Antivirus & Software Cleaner) — Inno Setup 6 Script
#define MyAppName      "Paraspara Security"
#define MyAppVersion   "1.0.30.0"
#define MyAppPublisher "Paraspara Service"
#define MyAppExeName   "ParasparaSecurity.exe"
#define MyAppURL       "https://parasparaservice.com"

#ifndef RootDir
  #define RootDir ".."
#endif
#ifndef OutDir
  #define OutDir RootDir + "\dist"
#endif
#ifndef SrcDir
  #define SrcDir RootDir + "\staging\security"
#endif

[Setup]
; Separate AppId & separate folder so it runs side-by-side with Paraspara Service (C# Tools) on the same PC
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
VersionInfoDescription=Paraspara Security (Antivirus & Software Cleaner) Installer
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppVersion}
DefaultDirName={autopf}\ParasparaSecurity
UsePreviousAppDir=no
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
LicenseFile={#RootDir}\LICENSE.txt
OutputDir={#OutDir}
OutputBaseFilename=ParasparaSecurity-Setup
SetupIconFile={#RootDir}\assets\parasparaservice.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName} (Antivirus & Software Cleaner)
WizardImageFile={#RootDir}\assets\wizard.bmp
WizardSmallImageFile={#RootDir}\assets\wizard-small.bmp
Compression=zip/9
SolidCompression=no
WizardStyle=modern
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
ChangesAssociations=no
CloseApplications=yes
CloseApplicationsFilter=ParasparaSecurity.exe,ParasParaService.exe,analyze_cli.exe
RestartApplications=no
RestartIfNeededByRun=no
DisableWelcomePage=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Shortcuts:"
Name: "autostart"; Description: "Start &Paraspara Security minimized to system tray when Windows starts"; GroupDescription: "Startup:"

[InstallDelete]
; Clean up legacy files from older antivirus builds
Type: files; Name: "{app}\ParasParaService.exe"
Type: files; Name: "{app}\print_engine.exe"
Type: files; Name: "{app}\assets\icons\printer.png"
Type: files; Name: "{app}\assets\icons\cleaner.png"
Type: files; Name: "{app}\assets\icons\browser.png"
Type: files; Name: "{app}\assets\icons\tools.png"
Type: files; Name: "{userstartup}\Paraspara Service.lnk"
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

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ParasparaSecurity"; ValueData: """{app}\{#MyAppExeName}"" --background"; Tasks: autostart; Flags: uninsdeletevalue

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent runasoriginaluser

[UninstallDelete]
Type: filesandordirs; Name: "{app}\vault"
Type: filesandordirs; Name: "{app}\logs"
