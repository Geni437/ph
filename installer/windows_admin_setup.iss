; Inno Setup script for the Awaken Admin Windows desktop app.
; Packages the already-built `flutter build windows` output
; (build\windows\x64\runner\Release\*) into a double-click Setup.exe —
; no certificate trust prompt, installs per-user so no admin rights are
; needed on the admin's machine.
;
; Build it after `flutter build windows -t lib/main_admin.dart
; --dart-define-from-file=env/<env>.json --dart-define-from-file=env/admin.json`
; (admin.json holds the media server upload token -- admin builds only):
;   ISCC.exe installer\windows_admin_setup.iss

#define MyAppName "Awaken Admin"
#define MyAppPublisher "Awaken City Church"
#define MyAppVersion "1.0.0"
#define MyAppExeName "kingdom_platform.exe"
#define MyBuildDir "..\build\windows\x64\runner\Release"

[Setup]
AppId={{0B4679C1-D9AA-4E29-8F1B-568D60AA353B}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\{#MyAppName}
DefaultGroupName={#MyAppName}
PrivilegesRequired=lowest
DisableProgramGroupPage=yes
OutputDir=..\build\windows\installer
OutputBaseFilename=AwakenAdminSetup
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/ultra
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"

[Files]
Source: "{#MyBuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent
