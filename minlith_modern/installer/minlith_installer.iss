; ============================================================
;  MINLITH Modern — установщик Windows (Inno Setup 6)
;  Сборка: build_installer.bat  (версия передаётся /DAPP_VERSION)
;  Вход: свежий onedir из ..\..\minlith_exe\MINLITH\ (build_exe.bat)
;  Выход: ..\..\minlith_exe\MINLITH-Setup-<версия>.exe
; ============================================================

#ifndef APP_VERSION
#define APP_VERSION "0.0.0"
#endif

#define MyAppName "MINLITH Modern"
#define MyAppExeName "MINLITH.exe"

[Setup]
; Двойная "{{" — экранирование литеральной "{" в AppId (не константа!)
AppId={{E7039BB3-84BC-40F9-9E2B-1DCCD165C457}
AppName={#MyAppName}
AppVersion={#APP_VERSION}
AppPublisher=MINLITH
; Установка «как у обычных приложений»: Program Files (админ) или
; %LocalAppData%\Programs (без админa) — выбор в диалоге/ключом /ALLUSERS.
PrivilegesRequiredOverridesAllowed=dialog commandline
DefaultDirName={autopf}\MINLITH
DefaultGroupName={#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}
SetupIconFile=..\assets\minlith.ico
LicenseFile=..\..\LICENSE
OutputDir=..\..\minlith_exe
OutputBaseFilename=MINLITH-Setup-{#APP_VERSION}
Compression=lzma2/max
LZMAUseSeparateProcess=yes
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; \
    GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\..\minlith_exe\MINLITH\*"; DestDir: "{app}"; \
    Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; \
    WorkingDir: "{app}"
Name: "{group}\Удалить {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; \
    WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: \
    "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; \
    Flags: nowait postinstall skipifsilent

[UninstallDelete]
; playwright-браузеры/кэши, если приложение создавало их внутри папки установки
Type: filesandordirs; Name: "{app}\_internal"
