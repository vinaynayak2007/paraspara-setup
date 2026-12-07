; ============================================================================
; Paraspara Tools (C# 34 Tools + Cloud Printer) — Inno Setup 6 Script
; Split loader-free installer (UseSetupLdr=no): dist\noloader-tools\ParasparaTools-Setup.exe + .bin
;
; Optional: place official SumatraPDF 3.6.1 64-bit renamed as print_engine.exe
; inside staging\tools\ before compiling for direct silent PDF & duplex printing.
;
; Compile from repo root via build_installers.bat, GitHub Actions, or:
;   ISCC.exe /DSrcDir="staging\tools" /DOutDir="dist" installers\ParasparaTools.iss
; ============================================================================

#define MyAppName      "Paraspara Tools"
#define MyAppVersion   "1.2.7.0"
#define MyAppPublisher "Paraspara Service"
#define MyAppExeName   "ParasparaTools.exe"
#define MyAppURL       "https://parasparaservice.com"

#ifndef RootDir
  #define RootDir ".."
#endif

#ifndef OutDir
  #define OutDir RootDir + "\dist\noloader-tools"
#endif

#ifndef SrcDir
  #if FileExists(RootDir + "\staging\tools\ParasparaTools.exe")
    #define SrcDir RootDir + "\staging\tools"
  #elif FileExists("bin\Release\ParasparaTools.exe")
    #define SrcDir "bin\Release"
  #else
    #error ParasparaTools.exe not found. Extract PS_Tools_Release.zip into staging\tools\ or pass /DSrcDir="..."
  #endif
#endif

[Setup]
; Distinct AppId so Paraspara Tools installs cleanly alongside Paraspara Service (C++ Antivirus)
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
VersionInfoDescription=Paraspara Tools (34 Utilities and Cloud Printer) Installer
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppVersion}
DefaultDirName={autopf}\ParasparaTools
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
LicenseFile={#RootDir}\LICENSE.txt
OutputDir={#OutDir}
OutputBaseFilename=ParasparaTools-Setup
SetupIconFile={#RootDir}\assets\parasparatools.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName} (Tools & Cloud Printer)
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
CloseApplications=yes
CloseApplicationsFilter=ParasparaTools.exe,print_engine.exe,realesrgan-ncnn-vulkan.exe
RestartApplications=no
RestartIfNeededByRun=no
DisableWelcomePage=no

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Shortcuts:"
Name: "autostart"; Description: "Start &Paraspara Tools minimized to system tray when Windows starts (Cloud Printer kiosk)"; GroupDescription: "Startup:"; Flags: unchecked

[Files]
; Includes ParasparaTools.exe, .exe.config, 18 DLLs, Assets\, Lib\, README_RUN.txt, and print_engine.exe (if staged)
Source: "{#SrcDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#RootDir}\LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#RootDir}\PRIVACY_POLICY.txt"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Registry]
Root: HKA; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "ParasparaTools"; ValueData: """{app}\{#MyAppExeName}"" --background"; Tasks: autostart; Flags: uninsdeletevalue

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
      'Paraspara Tools requires Microsoft .NET Framework 4.7.2 or newer (pre-installed on Windows 10 1803+ and Windows 11).' + #13#10 + #13#10 +
      'Download free from:' + #13#10 +
      'https://dotnet.microsoft.com/download/dotnet-framework/net472' + #13#10 + #13#10 +
      'Continue installation anyway?',
      mbConfirmation, MB_YESNO, IDYES) = IDNO then
    begin
      Result := False;
    end;
  end;
end;
