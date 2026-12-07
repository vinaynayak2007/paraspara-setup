; Paraspara Service (C# - 34 Tools & Cloud Printer) — Inno Setup 6 Script
#define MyAppName      "Paraspara Service"
#define MyAppVersion   "1.2.8.0"
#define MyAppPublisher "Paraspara Service"
#define MyAppExeName   "ParasparaService.exe"
#define MyAppURL       "https://parasparaservice.com"

#ifndef RootDir
  #define RootDir ".."
#endif
#ifndef OutDir
  #define OutDir RootDir + "\dist"
#endif
#ifndef SrcDir
  #define SrcDir RootDir + "\staging\service"
#endif

[Setup]
AppId={{D4E91A63-8C27-4B15-9F04-3A7E2D5C8B19}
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
VersionInfoDescription=Paraspara Service (34 Tools & Cloud Printer) Installer
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppVersion}
DefaultDirName={autopf}\ParasparaService
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
LicenseFile={#RootDir}\LICENSE.txt
OutputDir={#OutDir}
OutputBaseFilename=ParasparaService-Setup
SetupIconFile={#RootDir}\assets\parasparatools.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName} (34 Tools & Cloud Printer)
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
ChangesAssociations=no
CloseApplications=yes
CloseApplicationsFilter=ParasparaService.exe,ParasparaTools.exe,ParasParaService.exe,print_engine.exe,realesrgan-ncnn-vulkan.exe
RestartApplications=no
RestartIfNeededByRun=no
DisableWelcomePage=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Shortcuts:"
Name: "autostart"; Description: "Start &Paraspara Service minimized to system tray when Windows starts (Cloud Printer)"; GroupDescription: "Startup:"; Flags: unchecked

[InstallDelete]
; Clean up old renamed executables if upgrading on the same folder
Type: files; Name: "{app}\ParasparaTools.exe"
Type: files; Name: "{app}\ParasparaTools.exe.config"
Type: files; Name: "{app}\analyze_cli.exe"
Type: files; Name: "{userstartup}\ParasParaService.cmd"

[Files]
Source: "{#SrcDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#RootDir}\LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RootDir}\PRIVACY_POLICY.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ParasparaService"; ValueData: """{app}\{#MyAppExeName}"" --background"; Tasks: autostart; Flags: uninsdeletevalue

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent runasoriginaluser

[UninstallDelete]
Type: files; Name: "{app}\startup_error.log"
Type: filesandordirs; Name: "{app}\logs"

[Code]
function IsDotNet472Installed(): Boolean;
var
  Release: Cardinal;
begin
  Result := False;
  if RegQueryDWordValue(HKLM, 'SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full', 'Release', Release) then
    Result := (Release >= 461808);
end;

function InitializeSetup(): Boolean;
begin
  Result := True;
  if not IsDotNet472Installed() then
  begin
    if SuppressibleMsgBox(
      'Paraspara Service requires Microsoft .NET Framework 4.7.2 or newer (pre-installed on Windows 10 1803+ and Windows 11).' + #13#10 + #13#10 +
      'Download free from: https://dotnet.microsoft.com/download/dotnet-framework/net472' + #13#10 + #13#10 +
      'Continue installation anyway?',
      mbConfirmation, MB_YESNO, IDYES) = IDNO then
      Result := False;
  end;
end;
