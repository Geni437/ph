; Inno Setup script for the Awaken Admin Windows desktop app: one Setup.exe
; with everything the church PC needs, so nothing else has to be installed.
;
;   {app}\kingdom_platform.exe ...  the admin app (flutter build windows)
;   {app}\kingdom_mixer.exe         the Studio's mixer engine (cargo build --release)
;   {app}\gstreamer\                the GStreamer runtime the engine runs on
;
; The admin app finds the engine and {app}\gstreamer next to itself
; (lib/features/live_production/data/mixer_engine_launcher.dart). It installs
; per user, so no admin rights or certificate prompt are needed.
;
; Build, from the repo root:
;   flutter build windows --release -t lib/main_admin.dart \
;     --dart-define-from-file=env/dev.json --dart-define-from-file=env/admin.json
;   (in mixer\) cargo build --release            -- see mixer\README.md
;   ISCC.exe /DMyAppVersion=<x.y.z.build> installer\windows_admin_setup.iss
; (admin.json holds the media server upload token: admin builds only.)
; GStreamer is copied from this PC's per-user install; development files
; (static libraries, headers, build metadata) are left out.

#define MyAppName "Awaken Admin"
#define MyAppPublisher "Awaken City Church"
#ifndef MyAppVersion
  #define MyAppVersion "1.0.0"
#endif
#define MyAppExeName "kingdom_platform.exe"
#define MyBuildDir "..\build\windows\x64\runner\Release"
#define MyMixerExe "..\mixer\target\release\kingdom_mixer.exe"
#ifndef MyGstDir
  #define MyGstDir GetEnv("LOCALAPPDATA") + "\Programs\gstreamer\1.0\msvc_x86_64"
#endif
#define GstDevFiles "*.a,*.lib,*.def,*.pc,*.h,*.pdb,*.cmake,\include,\lib\pkgconfig,\lib\cmake,\lib\girepository-1.0,\lib\gst-validate-launcher,\lib\site-packages,\lib\frei0r-1,\lib\gstreamer-1.0\pkgconfig,\lib\gstreamer-1.0\include,\share\aclocal,\share\cmake,\share\gir-1.0,\share\gobject-introspection-1.0,\share\vs"

#if !FileExists(MyMixerExe)
  #error kingdom_mixer.exe is missing: build the mixer first (mixer\README.md).
#endif
#if !FileExists(MyGstDir + "\bin\gstreamer-1.0-0.dll")
  #error GStreamer runtime not found: install GStreamer (MSVC x86_64) or pass /DMyGstDir=<its msvc_x86_64 folder>.
#endif

[Setup]
AppId={{0B4679C1-D9AA-4E29-8F1B-568D60AA353B}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
VersionInfoVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\{#MyAppName}
DefaultGroupName={#MyAppName}
PrivilegesRequired=lowest
DisableProgramGroupPage=yes
OutputDir=..\build\windows\installer
OutputBaseFilename=AwakenAdminSetup-{#MyAppVersion}
SetupIconFile=..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; The app (and the engine it starts) must be closed to replace their files.
CloseApplications=yes
CloseApplicationsFilter=*.exe,*.dll

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Additional shortcuts:"

[Files]
Source: "{#MyBuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#MyMixerExe}"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#MyGstDir}\*"; DestDir: "{app}\gstreamer"; Excludes: "{#GstDevFiles}"; Flags: ignoreversion recursesubdirs createallsubdirs

[InstallDelete]
; An older version's GStreamer may have files this one no longer ships.
Type: filesandordirs; Name: "{app}\gstreamer"

[UninstallDelete]
; The engine's GStreamer plugin cache (rebuilt on first start).
Type: filesandordirs; Name: "{localappdata}\{#MyAppName}"

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent
