; Paraspara Suite (2-in-1) — Installs BOTH Paraspara Service (C# Tools + Cloud Printer)
; AND Paraspara Security (C++ Antivirus & Software Cleaner) side-by-side on 1 PC.
#define MyAppName      "Paraspara Complete Suite"
#define MyAppVersion   "1.2.8.0"
#define MyAppPublisher "Paraspara Service"
#define MyAppURL       "https://parasparaservice.com"

#ifndef RootDir
  #define RootDir ".."
#endif
#ifndef OutDir
  #define OutDir RootDir + "\dist"
#endif
#ifndef ServiceSrcDir
  #define ServiceSrcDir RootDir + "\staging\service"
#endif
#ifndef SecuritySrcDir
  #define SecuritySrcDir RootDir + "\staging\security"
#endif

[Setup]
AppId={{9F3B7C21-4E82-4A90-B6D1-5C8F2E1A7D43}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName=Paraspara Service 1.2.8 + Paraspara Security 1.0.30
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
AppCopyright=Copyright (C) 2026 Paraspara Service. All rights reserved.
VersionInfoVersion={#MyAppVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription=Paraspara Service (Tools) + Paraspara Security (Antivirus) Combined Installer
DefaultDirName={autopf}\ParasparaSuite
DisableDirPage=yes
DefaultGroupName=Paraspara
DisableProgramGroupPage=yes
LicenseFile={#RootDir}\LICENSE.txt
OutputDir={#OutDir}
OutputBaseFilename=ParasparaSuite-Setup
SetupIconFile={#RootDir}\assets\parasparatools.ico
UninstallDisplayName=Paraspara Complete Suite (Service + Security)
WizardImageFile={#RootDir}\assets\wizard.bmp
WizardSmallImageFile={#RootDir}\assets\wizard-small.bmp
Compression=lzma2/normal
SolidCompression=no
WizardStyle=modern
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
CloseApplications=yes
CloseApplicationsFilter=ParasparaService.exe,ParasparaSecurity.exe,ParasparaTools.exe,ParasParaService.exe,analyze_cli.exe,print_engine.exe
RestartApplications=no
RestartIfNeededByRun=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Components]
Name: "service";  Description: "Paraspara Service v1.2.8 (34 Tools & Cloud Printer - C#)"; Types: full compact custom
Name: "security"; Description: "Paraspara Security v1.0.30 (Antivirus & Software Cleaner - C++)"; Types: full custom

[Tasks]
Name: "desktopicon"; Description: "Create &desktop shortcuts for installed apps"; GroupDescription: "Shortcuts:"
Name: "autostart_security"; Description: "Start Paraspara Security minimized to tray on Windows startup"; GroupDescription: "Startup:"; Components: security
Name: "autostart_service"; Description: "Start Paraspara Service minimized to tray on Windows startup (Cloud Printer)"; GroupDescription: "Startup:"; Components: service; Flags: unchecked

[InstallDelete]
Type: files; Name: "{autopf}\ParasparaService\ParasparaTools.exe"
Type: files; Name: "{autopf}\ParasparaService\ParasparaTools.exe.config"
Type: files; Name: "{autopf}\ParasparaService\analyze_cli.exe"
Type: files; Name: "{autopf}\ParasparaSecurity\ParasParaService.exe"
Type: files; Name: "{userstartup}\ParasParaService.cmd"
Type: files; Name: "{userstartup}\Paraspara Service.lnk"
Type: files; Name: "{commonappdata}\ParasParaService\trial.dat"
Type: files; Name: "{localappdata}\ParasParaService\trial.dat"

[Files]
; C# Paraspara Service -> C:\Program Files\ParasparaService
Source: "{#ServiceSrcDir}\*"; DestDir: "{autopf}\ParasparaService"; Flags: ignoreversion recursesubdirs createallsubdirs; Components: service
Source: "{#RootDir}\LICENSE.txt"; DestDir: "{autopf}\ParasparaService"; Flags: ignoreversion; Components: service
; C++ Paraspara Security -> C:\Program Files\ParasparaSecurity
Source: "{#SecuritySrcDir}\ParasparaSecurity.exe"; DestDir: "{autopf}\ParasparaSecurity"; Flags: ignoreversion; Components: security
Source: "{#SecuritySrcDir}\analyze_cli.exe"; DestDir: "{autopf}\ParasparaSecurity"; Flags: ignoreversion skipifsourcedoesntexist; Components: security
Source: "{#SecuritySrcDir}\assets\*"; DestDir: "{autopf}\ParasparaSecurity\assets"; Flags: ignoreversion recursesubdirs createallsubdirs; Components: security
Source: "{#SecuritySrcDir}\README.txt"; DestDir: "{autopf}\ParasparaSecurity"; Flags: ignoreversion skipifsourcedoesntexist; Components: security
Source: "{#RootDir}\LICENSE.txt"; DestDir: "{autopf}\ParasparaSecurity"; Flags: ignoreversion; Components: security

[Icons]
Name: "{autoprograms}\Paraspara Service";  Filename: "{autopf}\ParasparaService\ParasparaService.exe";   IconFilename: "{autopf}\ParasparaService\ParasparaService.exe";   Components: service
Name: "{autodesktop}\Paraspara Service";   Filename: "{autopf}\ParasparaService\ParasparaService.exe";   Tasks: desktopicon; Components: service
Name: "{autoprograms}\Paraspara Security"; Filename: "{autopf}\ParasparaSecurity\ParasparaSecurity.exe"; IconFilename: "{autopf}\ParasparaSecurity\ParasparaSecurity.exe"; Components: security
Name: "{autodesktop}\Paraspara Security";  Filename: "{autopf}\ParasparaSecurity\ParasparaSecurity.exe"; Tasks: desktopicon; Components: security

[Registry]
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ParasparaService";  ValueData: """{autopf}\ParasparaService\ParasparaService.exe"" --background";   Tasks: autostart_service;  Components: service;  Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ParasparaSecurity"; ValueData: """{autopf}\ParasparaSecurity\ParasparaSecurity.exe"" --background"; Tasks: autostart_security; Components: security; Flags: uninsdeletevalue

[Run]
Filename: "{autopf}\ParasparaService\ParasparaService.exe";   Description: "Launch Paraspara Service (Tools & Cloud Printer)"; Flags: nowait postinstall skipifsilent runasoriginaluser; Components: service
Filename: "{autopf}\ParasparaSecurity\ParasparaSecurity.exe"; Description: "Launch Paraspara Security (Antivirus)";            Flags: nowait postinstall skipifsilent runasoriginaluser; Components: security
