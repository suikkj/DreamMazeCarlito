; Instalador do DreamMaze (Inno Setup 6)
; Compilar: ISCC.exe installer\dreammaze.iss
; Gera build\installer\DreamMaze_Setup.exe (payload = build\DreamMaze.exe)

#define MyAppName "DreamMaze"
#define MyAppVersion "4.1.0"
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
VersionInfoVersion=4.0.2.0
VersionInfoCompany=DreamMaze
VersionInfoDescription=Instalador do DreamMaze (jogo found-footage, Godot 4.7)
VersionInfoProductName=DreamMaze
VersionInfoProductVersion=4.0.2.0
VersionInfoCopyright=© 2026 DreamMaze
DefaultDirName={userpf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
OutputDir=..\build\installer
OutputBaseFilename=DreamMaze_Setup
SetupIconFile=..\assets\icon.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableWelcomePage=no
; Instalação POR USUÁRIO (sem administrador/UAC): os arquivos vão para
; %LOCALAPPDATA%\Programs\DreamMaze. Assim não existe o diálogo "Editor
; desconhecido" do UAC — o único arquivo que o amigo precisa é este instalador.
; O certificado público do publicador vai embutido e é registrado no perfil do
; usuário durante a instalação (Root + TrustedPublisher), então o jogo fica com
; "Editor verificado: DreamMaze".
; Upgrades: mesmo AppId; pasta padrão fixa (não reaproveita instalação antiga
; de administrador em Program Files). Save do jogador não é tocado
; (%APPDATA%\Godot\app_userdata\DreamMaze).
UsePreviousAppDir=no
DisableDirPage=auto
CloseApplications=yes
RestartApplications=no

[Languages]
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Tasks]
Name: "desktopicon"; Description: "Criar atalho na Área de Trabalho"; GroupDescription: "Atalhos:"

[Files]
Source: "..\build\DreamMaze.exe"; DestDir: "{app}"; Flags: ignoreversion
; Certificado público (só a parte pública) para o instalador confiar no
; publicador nesta conta de usuário — sai da máquina no fim (deleteafterinstall).
Source: "DreamMaze-CodeSign.cer"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Desinstalar {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
; Confia no certificado do publicador no perfil do usuário (silencioso, sem admin).
Filename: "certutil.exe"; Parameters: "-user -addstore -f Root ""{tmp}\DreamMaze-CodeSign.cer"""; Flags: runhidden; StatusMsg: "Registrando o certificado do publicador (raiz)..."
Filename: "certutil.exe"; Parameters: "-user -addstore -f TrustedPublisher ""{tmp}\DreamMaze-CodeSign.cer"""; Flags: runhidden; StatusMsg: "Registrando o certificado do publicador..."
Filename: "{app}\{#MyAppExeName}"; Description: "Executar {#MyAppName}"; Flags: nowait postinstall skipifsilent
