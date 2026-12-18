unit uVenomSettings;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ De instellingen van de editor (MIDI-poorten en device-ID), bewaard in een ini-bestand. Geen UI. }

interface

uses
{$IFDEF FPC}
  SysUtils, IniFiles;
{$ELSE}
  System.SysUtils, System.IniFiles;
{$ENDIF}

type
  TVenomSettings = record
    InPort: string;
    OutPort: string;
    DeviceId: Integer;        // 0..127; 127 zoals in de voorbeelden van de handleiding
  end;

{ De standaardinstellingen: geen poorten, device-ID 127. }
function VenomDefaultSettings: TVenomSettings;
{ Leest de instellingen; ontbrekende of onleesbare waarden worden de standaardwaarden. }
function LoadVenomSettings(const AFileName: string): TVenomSettings;
{ Schrijft de instellingen (een bestaand bestand wordt bijgewerkt). }
procedure SaveVenomSettings(const AFileName: string; const ASettings: TVenomSettings);

implementation

const
  cSection = 'Venom';

function VenomDefaultSettings: TVenomSettings;
begin
  Result.InPort := '';
  Result.OutPort := '';
  Result.DeviceId := 127;
end;

function LoadVenomSettings(const AFileName: string): TVenomSettings;
var
  lIni: TIniFile;
begin
  Result := VenomDefaultSettings;
  if not FileExists(AFileName) then
    Exit;
  lIni := TIniFile.Create(AFileName);
  try
    Result.InPort := lIni.ReadString(cSection, 'InPort', '');
    Result.OutPort := lIni.ReadString(cSection, 'OutPort', '');
    Result.DeviceId := lIni.ReadInteger(cSection, 'DeviceId', 127);
    if (Result.DeviceId < 0) or (Result.DeviceId > 127) then
      Result.DeviceId := 127;
  finally
    lIni.Free;
  end;
end;

procedure SaveVenomSettings(const AFileName: string; const ASettings: TVenomSettings);
var
  lIni: TIniFile;
begin
  lIni := TIniFile.Create(AFileName);
  try
    lIni.WriteString(cSection, 'InPort', ASettings.InPort);
    lIni.WriteString(cSection, 'OutPort', ASettings.OutPort);
    lIni.WriteInteger(cSection, 'DeviceId', ASettings.DeviceId);
  finally
    lIni.Free;
  end;
end;

end.
