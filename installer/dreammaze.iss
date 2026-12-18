; Instalador do DreamMaze (Inno Setup 6)
; Compilar: ISCC.exe installer\dreammaze.iss
; Gera build\installer\DreamMaze_Setup.exe (payload = build\DreamMaze.exe)

#define MyAppName "DreamMaze"
#define MyAppVersion "1.5"
#define MyAppExeName "DreamMaze.exe"

[Setup]
AppId={{6C0B1E7A-2D1F-4B3F-9E55-DA3A5E3B2F10}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher=DreamMaze
AppPublisherURL=https://github.com/suikkj/DreamMazeCarlito
AppSupportURL=https://github.com/suikkj/DreamMazeCarlito
AppUpdatesURL=https://github.com/suikkj/DreamMazeCarlito
VersionInfoVersion=1.5.0.0
VersionInfoCompany=DreamMaze
VersionInfoDescription=Instalador do DreamMaze (jogo found-footage, Godot 4.7)
VersionInfoProductName=DreamMaze
VersionInfoProductVersion=1.5.0.0
VersionInfoCopyright=© 2026 DreamMaze
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=..\build\installer
OutputBaseFilename=DreamMaze_Setup
SetupIconFile=..\assets\icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableWelcomePage=no
; Atualização: mesmo AppId + UsePreviousAppDir instala por cima (mesma pasta),
; sem tocar no save do jogador (%APPDATA%\Godot\app_userdata\DreamMaze).
UsePreviousAppDir=yes
DisableDirPage=auto
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Tasks]
Name: "desktopicon"; Description: "Criar atalho na Área de Trabalho"; GroupDescription: "Atalhos:"

[Files]
Source: "..\build\DreamMaze.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Desinstalar {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "Executar {#MyAppName}"; Flags: nowait postinstall skipifsilent
