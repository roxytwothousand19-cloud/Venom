unit uVenomPageMidi;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ De pagina MIDI: de gekozen poort, het device-ID, de knop voor het MIDI-paneel en het logboek. De
  poort kies je op het MIDI-paneel (zoals bij de VSR-recorder); VenomMidiChecks maakt de regels van
  dat paneel. }

interface

uses
{$IFDEF FPC}
  Classes, SysUtils, uGfxLcl,
{$ELSE}
  System.Classes, System.SysUtils, FMX.Types,
{$ENDIF}
  uStylePage, uStyleStepper, uStyleList, uStylePlatform, uRolandChannel, uRolandMidiCheck,
  uRolandWatch, uVenomSession, uVenomPage;

type
  TVenomMidiPage = class(TVenomPage)
  private
    FDevice: TStyleStepper;
    FPortText: Integer;
    FShownPort: string;
    FLog: TStyleList;
    FLogRevision: Integer;
    FOnShowChecks: TNotifyEvent;
    procedure DeviceChange(Sender: TObject);
    procedure ChecksClick(Sender: TObject);
    procedure NextPortClick(Sender: TObject);
    function GetLogLine(Sender: TObject; AIndex: Integer): string;
  public
    procedure Setup(ASession: TVenomSession); override;
    { Regelmatig aanroepen: werkt de poort en het logboek bij. }
    procedure Tick;
    { De knop MIDI CHECK: de host toont het MIDI-paneel. }
    property OnShowChecks: TNotifyEvent read FOnShowChecks write FOnShowChecks;
  end;

{ De regels van het MIDI-paneel: de vier van de VSR (poort, TX, RX, de Venom antwoordt). De
  antwoordregel toont de firmwareversie. }
function VenomMidiChecks(ASession: TVenomSession; ANowMs: Int64): TMidiChecks;

implementation

function VenomMidiChecks(ASession: TVenomSession; ANowMs: Int64): TMidiChecks;
begin
  Result := RolandWatchChecks(ASession.Watch, ANowMs, 'Venom',
    'No answer from the Venom. Check the USB or MIDI cables|and the DEVICE ID (MIDI page and the Venom).');
  if Result[3].Ok and (ASession.Version <> '') then
    Result[3].Detail := 'Firmware ' + ASession.Version;
end;

procedure TVenomMidiPage.Setup(ASession: TVenomSession);
begin
  inherited Setup(ASession);

  AddPanel(8, 8, 352, 287, 'CONNECTION');
  AddText(22, 36, 90, 24, 'MIDI PORT', 9);
  FPortText := AddText(112, 36, 234, 24, '', 9, TTextAlign.Leading, True);
  FDevice := AddStepper(22, 66, 324, 24, 'DEVICE ID', 90, DeviceChange);
  FDevice.SetNumbers(0, 127);
  FDevice.SetIndexSilent(Session.Settings.DeviceId);
  AddButton(22, 104, 158, 28, 'MIDI CHECK', ChecksClick);
  AddButton(188, 104, 158, 28, 'NEXT PORT', NextPortClick);
  AddText(22, 146, 324, 16, 'MIDI CHECK shows whether the Venom answers.', 8);
  AddText(22, 176, 324, 16, 'DEVICE ID 127 is used in the examples', 8);
  AddText(22, 194, 324, 16, 'of the manual.', 8);
  AddText(22, 220, 324, 16, 'Windows: long SysEx (GET, SEND, OPEN)', 8);
  AddText(22, 238, 324, 16, 'needs the M-Audio driver or the 5-pin', 8);
  AddText(22, 256, 324, 16, 'MIDI ports with another interface.', 8);

  AddPanel(8, 303, 904, 219, 'LOG (TX sent, RX received)');
  FLog := TStyleList.Create(Self);
  FLog.OnGetLine := GetLogLine;
  AddControl(FLog, 18, 328, 884, 184);

  FShownPort := #0;
  Tick;
end;

procedure TVenomMidiPage.DeviceChange(Sender: TObject);
begin
  Session.Settings.DeviceId := FDevice.ItemIndex;
end;

procedure TVenomMidiPage.ChecksClick(Sender: TObject);
begin
  if Assigned(FOnShowChecks) then
    FOnShowChecks(Self);
end;

procedure TVenomMidiPage.NextPortClick(Sender: TObject);
begin
  Session.Watch.CyclePort(NowMs);
  Tick;
end;

procedure TVenomMidiPage.Tick;
var
  lPort: string;
begin
  if Session.Settings.OutPort = '' then
    lPort := 'none - click NEXT PORT'
  else
    lPort := RolandStripPortIndex(Session.Settings.OutPort);
  if not Session.Connected then
    lPort := lPort + ' (closed)';
  if lPort <> FShownPort then
  begin
    FShownPort := lPort;
    SetText(FPortText, lPort);
  end;
  if FLogRevision <> Session.LogRevision then
  begin
    FLogRevision := Session.LogRevision;
    FLog.SetCount(Session.Log.Count, True);
  end;
end;

function TVenomMidiPage.GetLogLine(Sender: TObject; AIndex: Integer): string;
begin
  Result := Session.Log[AIndex];
end;

end.
