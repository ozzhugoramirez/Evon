[Setup]
AppName=Evon Programming Language
AppVersion=0.6.0
AppPublisher=Hugo Sebastian Ramirez Villalba
DefaultDirName={userpf}\.evon
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\dist
OutputBaseFilename=evon-setup-0.6.0-windows-amd64
Compression=lzma2
SolidCompression=yes
ChangesEnvironment=yes

[Files]
Source: "..\dist\evon-0.6.0-windows-amd64\bin\evon.exe"; DestDir: "{app}\bin"; Flags: ignoreversion
Source: "..\dist\evon-0.6.0-windows-amd64\lib\std\*"; DestDir: "{app}\lib\std"; Flags: ignoreversion recursesubdirs readonly
Source: "..\dist\evon-0.6.0-windows-amd64\lib\std\*"; DestDir: "{app}\lib\.std_backup"; Flags: ignoreversion recursesubdirs readonly
Source: "..\dist\evon-0.6.0-windows-amd64\lib\std.lock"; DestDir: "{app}\lib"; Flags: ignoreversion readonly
Source: "..\dist\evon-0.6.0-windows-amd64\VERSION"; DestDir: "{app}"; Flags: ignoreversion

[Dirs]
Name: "{app}\lib\pkg"

[Registry]
Root: HKCU; Subkey: "Environment"; ValueType: expandsz; ValueName: "Path"; ValueData: "{olddata};{app}\bin"; Check: NeedsAddPath(ExpandConstant('{app}\bin'))

[Code]
function NeedsAddPath(Param: string): boolean;
var
  OrigPath: string;
begin
  if not RegQueryStringValue(HKEY_CURRENT_USER, 'Environment', 'Path', OrigPath) then
  begin
    Result := True;
    exit;
  end;
  Result := Pos(';' + Param + ';', ';' + OrigPath + ';') = 0;
end;