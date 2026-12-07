; ============================================================================
; Paraspara Suite (Combined Optional Installer) — Inno Setup 6 Script
; Installs BOTH apps into separate subfolders so case-insensitive assets/
; and Assets/ directories never collide on Windows NTFS:
;   {app}\ParasparaTools\    (C# 34 Tools + Cloud Printer v1.2.7.0)
;   {app}\ParasParaService\  (C++ Antivirus & Software Manager v1.0.29.0)
; ============================================================================

#define MyAppName      "Paraspara Suite"
#define MyAppVersion   "1.0.29.0"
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

#ifndef ToolsSrcDir
  #define ToolsSrcDir RootDir + "\staging\tools"
#endif

#if !FileExists(ServiceSrcDir + "\ParasParaService.exe")
  #error ParasParaService.exe not found in ServiceSrcDir.
#endif
#if !FileExists(ToolsSrcDir + "\ParasparaTools.exe")
  #error ParasparaTools.exe not found in ToolsSrcDir.
#endif

[Setup]
AppId={{9F3B7C21-4E82-4A90-B6D1-5C8F2E1A7D43}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} (Tools 1.2.6 + Antivirus 1.0.28)
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
AppUpdatesURL={#MyAppURL}
AppCopyright=Copyright (C) 2026 Paraspara Service. All rights reserved.
VersionInfoVersion={#MyAppVersion}
VersionInfoTextVersion=Tools 1.2.7.0 / Antivirus 1.0.29.0
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription=Paraspara Service Complete Desktop Suite Installer
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppVersion}
DefaultDirName={autopf}\Paraspara
DefaultGroupName=Paraspara Service
DisableProgramGroupPage=yes
LicenseFile={#RootDir}\LICENSE.txt
OutputDir={#OutDir}
OutputBaseFilename=ParasparaSuite-Setup
SetupIconFile={#RootDir}\assets\parasparaservice.ico
UninstallDisplayIcon={app}\ParasParaService\ParasParaService.exe
UninstallDisplayName=Paraspara Suite (Tools + Antivirus)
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
CloseApplicationsFilter=ParasParaService.exe,analyze_cli.exe,ParasparaTools.exe,print_engine.exe,realesrgan-ncnn-vulkan.exe
RestartApplications=no
RestartIfNeededByRun=no
DisableWelcomePage=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Types]
Name: "full"; Description: "Full installation (Both Tools + Antivirus)"
Name: "tools"; Description: "Paraspara Tools only (34 Utilities + Cloud Printer)"
Name: "antivirus"; Description: "Paraspara Service only (Antivirus & Software Manager)"
Name: "custom"; Description: "Custom installation"; Flags: iscustom

[Components]
Name: "tools"; Description: "Paraspara Tools v1.2.7.0 (34 Utilities + Cloud Printer)"; Types: full tools custom
Name: "antivirus"; Description: "Paraspara Service v1.0.29.0 (Antivirus & Software Manager)"; Types: full antivirus custom

[Tasks]
Name: "desktopicon"; Description: "Create &desktop shortcuts"; GroupDescription: "Shortcuts:"
Name: "autostart_av"; Description: "Start Antivirus minimized in tray on Windows startup"; GroupDescription: "Startup:"; Components: antivirus
Name: "autostart_tools"; Description: "Start Paraspara Tools minimized to tray on Windows startup (Cloud Printer)"; GroupDescription: "Startup:"; Components: tools; Flags: unchecked

[InstallDelete]
Type: files; Name: "{userstartup}\ParasParaService.cmd"
Type: files; Name: "{commonappdata}\ParasParaService\trial.dat"
Type: files; Name: "{localappdata}\ParasParaService\trial.dat"
Type: files; Name: "{userstartup}\Paraspara Service.lnk"

[Files]
Source: "{#ToolsSrcDir}\*"; DestDir: "{app}\ParasparaTools"; Components: tools; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#ServiceSrcDir}\ParasParaService.exe"; DestDir: "{app}\ParasParaService"; Components: antivirus; Flags: ignoreversion
Source: "{#ServiceSrcDir}\analyze_cli.exe"; DestDir: "{app}\ParasParaService"; Components: antivirus; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#ServiceSrcDir}\assets\*"; DestDir: "{app}\ParasParaService\assets"; Components: antivirus; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#ServiceSrcDir}\README.txt"; DestDir: "{app}\ParasParaService"; Components: antivirus; Flags: ignoreversion skipifsourcedoesntexist
Source: "{#RootDir}\LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RootDir}\PRIVACY_POLICY.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Dirs]
Name: "{app}\ParasParaService\vault"; Components: antivirus; Flags: uninsalwaysuninstall

[Icons]
Name: "{autoprograms}\Paraspara Service\Paraspara Tools"; Filename: "{app}\ParasparaTools\ParasparaTools.exe"; IconFilename: "{app}\ParasparaTools\ParasparaTools.exe"; Components: tools
Name: "{autoprograms}\Paraspara Service\Paraspara Service (Antivirus)"; Filename: "{app}\ParasParaService\ParasParaService.exe"; IconFilename: "{app}\ParasParaService\ParasParaService.exe"; Components: antivirus
Name: "{autodesktop}\Paraspara Tools"; Filename: "{app}\ParasparaTools\ParasparaTools.exe"; Tasks: desktopicon; Components: tools
Name: "{autodesktop}\Paraspara Service"; Filename: "{app}\ParasParaService\ParasParaService.exe"; Tasks: desktopicon; Components: antivirus

[Registry]
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ParasParaService"; ValueData: """{app}\ParasParaService\ParasParaService.exe"" --background"; Tasks: autostart_av; Components: antivirus; Flags: uninsdeletevalue
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ParasparaTools"; ValueData: """{app}\ParasparaTools\ParasparaTools.exe"" --background"; Tasks: autostart_tools; Components: tools; Flags: uninsdeletevalue

[Run]
Filename: "{app}\ParasparaTools\ParasparaTools.exe"; Description: "Launch Paraspara Tools"; Components: tools; Flags: nowait postinstall skipifsilent runasoriginaluser
Filename: "{app}\ParasParaService\ParasParaService.exe"; Description: "Launch Paraspara Service (Antivirus)"; Components: antivirus; Flags: nowait postinstall skipifsilent runasoriginaluser unchecked

[UninstallDelete]
Type: filesandordirs; Name: "{app}\ParasParaService\vault"
Type: filesandordirs; Name: "{app}\ParasParaService\logs"
Type: files; Name: "{app}\ParasparaTools\startup_error.log"
Type: filesandordirs; Name: "{app}\ParasparaTools\logs"

[Code]
function IsDotNet472Installed(): Boolean;
var
  Release: Cardinal;
begin
  Result := False;
  if RegQueryDWordValue(HKLM, 'SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full', 'Release', Release) then
    Result := (Release >= 461808);
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if (CurPageID = wpSelectComponents) and WizardIsComponentSelected('tools') and (not IsDotNet472Installed()) then
  begin
    if SuppressibleMsgBox(
      'Paraspara Tools requires Microsoft .NET Framework 4.7.2 or newer (pre-installed on Windows 10 1803+ and Windows 11).' + #13#10 + #13#10 +
      'Download free from: https://dotnet.microsoft.com/download/dotnet-framework/net472' + #13#10 + #13#10 +
      'Continue anyway?',
      mbConfirmation, MB_YESNO, IDYES) = IDNO then
    begin
      Result := False;
    end;
  end;
end;
