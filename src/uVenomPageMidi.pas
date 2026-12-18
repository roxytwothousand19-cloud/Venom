unit uVenomPageMidi;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ De pagina MIDI: poorten en device-ID, de controles van de verbinding (het gedeelde MIDI-tabblad)
  en het logboek. }

interface

uses
{$IFDEF FPC}
  Classes, SysUtils,
{$ELSE}
  System.Classes, System.SysUtils,
{$ENDIF}
  uStylePage, uStyleStepper, uStyleList, uStylePlatform, uRolandMidiView, uRolandChannel,
  uVenomSession, uVenomPage;

type
  TVenomMidiPage = class(TVenomPage)
  private
    FIn, FOut, FDevice: TStyleStepper;
    FView: TRolandMidiView;
    FLog: TStyleList;
    FLogRevision: Integer;
    FShownChecks: string;
    FOnClose: TNotifyEvent;
    procedure ViewClose(Sender: TObject);
    procedure FillPorts;
    procedure PortChange(Sender: TObject);
    procedure DeviceChange(Sender: TObject);
    procedure ConnectClick(Sender: TObject);
    procedure DisconnectClick(Sender: TObject);
    procedure RefreshClick(Sender: TObject);
    procedure CheckClick(Sender: TObject; AIndex: Integer);
    function GetLogLine(Sender: TObject; AIndex: Integer): string;
    procedure UpdateChecks;
  public
    procedure Setup(ASession: TVenomSession); override;
    { Regelmatig aanroepen: werkt de controles en het logboek bij. }
    procedure Tick;
    { De X van het MIDI-tabblad. }
    property OnClose: TNotifyEvent read FOnClose write FOnClose;
  end;

implementation

procedure TVenomMidiPage.Setup(ASession: TVenomSession);
begin
  inherited Setup(ASession);

  AddPanel(8, 8, 352, 287, 'CONNECTION');
  FIn := AddStepper(22, 36, 324, 24, 'MIDI IN', 90, PortChange);
  FOut := AddStepper(22, 66, 324, 24, 'MIDI OUT', 90, PortChange);
  FDevice := AddStepper(22, 96, 324, 24, 'DEVICE ID', 90, DeviceChange);
  FDevice.SetNumbers(0, 127);
  FDevice.SetIndexSilent(Session.Settings.DeviceId);
  AddButton(22, 134, 100, 28, 'CONNECT', ConnectClick);
  AddButton(128, 134, 100, 28, 'DISCONNECT', DisconnectClick);
  AddButton(234, 134, 112, 28, 'PORTS', RefreshClick);
  AddText(22, 176, 324, 16, 'DEVICE ID 127 is used in the examples', 8);
  AddText(22, 194, 324, 16, 'of the manual.', 8);
  AddText(22, 220, 324, 16, 'Windows: long SysEx (GET, SEND, OPEN)', 8);
  AddText(22, 238, 324, 16, 'needs the M-Audio driver or the 5-pin', 8);
  AddText(22, 256, 324, 16, 'MIDI ports with another interface.', 8);

  AddPanel(8, 303, 904, 219, 'LOG (TX sent, RX received)');
  FLog := TStyleList.Create(Self);
  FLog.OnGetLine := GetLogLine;
  AddControl(FLog, 18, 328, 884, 184);

  FView := TRolandMidiView.Create(Self);
  FView.Parent := Self;
  PlaceControl(FView, 368, 8, 544, 287);
  FView.Title := 'VENOM';
  FView.OnCheckClick := CheckClick;
  FView.OnClose := ViewClose;
  FView.OkText := 'THE VENOM IS CONNECTED';
  FView.NotOkText := 'THE VENOM CANNOT BE CONTROLLED YET';

  FillPorts;
  UpdateChecks;
end;

procedure TVenomMidiPage.FillPorts;
var
  lIns, lOuts: TStringList;

  procedure Fill(AStepper: TStyleStepper; APorts: TStringList; var AChosen: string);
  var
    lI, lFound: Integer;
  begin
    AStepper.Items.Clear;
    lFound := -1;
    for lI := 0 to APorts.Count - 1 do
    begin
      AStepper.Items.Add(RolandStripPortIndex(APorts[lI]));
      if (AChosen <> '') and (AStepper.Items[lI] = AChosen) then
        lFound := lI;
    end;
    if lFound >= 0 then
      AStepper.SetIndexSilent(lFound)
    else if AStepper.Items.Count > 0 then
    begin
      AStepper.SetIndexSilent(0);
      if AChosen = '' then
        AChosen := AStepper.Text;
    end;
  end;

begin
  lIns := TStringList.Create;
  lOuts := TStringList.Create;
  try
    Session.Channel.ListPorts(lIns, lOuts);
    Fill(FIn, lIns, Session.Settings.InPort);
    Fill(FOut, lOuts, Session.Settings.OutPort);
  finally
    lOuts.Free;
    lIns.Free;
  end;
end;

procedure TVenomMidiPage.ViewClose(Sender: TObject);
begin
  if Assigned(FOnClose) then
    FOnClose(Self);
end;

procedure TVenomMidiPage.PortChange(Sender: TObject);
begin
  Session.Settings.InPort := FIn.Text;
  Session.Settings.OutPort := FOut.Text;
  if Session.Connected then
    Session.Connect;
end;

procedure TVenomMidiPage.DeviceChange(Sender: TObject);
begin
  Session.Settings.DeviceId := FDevice.ItemIndex;
end;

procedure TVenomMidiPage.ConnectClick(Sender: TObject);
begin
  Session.Settings.InPort := FIn.Text;
  Session.Settings.OutPort := FOut.Text;
  Session.Connect;
  UpdateChecks;
end;

procedure TVenomMidiPage.DisconnectClick(Sender: TObject);
begin
  Session.Disconnect;
  UpdateChecks;
end;

procedure TVenomMidiPage.RefreshClick(Sender: TObject);
begin
  FillPorts;
end;

procedure TVenomMidiPage.CheckClick(Sender: TObject; AIndex: Integer);
begin
  if (AIndex = 0) or not Session.Connected then
    ConnectClick(Sender)
  else
    Session.RequestVersion;
end;

procedure TVenomMidiPage.UpdateChecks;
var
  lChecks: TMidiChecks;
  lKey: string;
  lI: Integer;

  procedure Add(AIndex: Integer; const ACaption, ADetail, AFix: string; AOk: Boolean);
  begin
    lChecks[AIndex].Caption := ACaption;
    lChecks[AIndex].Detail := ADetail;
    lChecks[AIndex].Fix := AFix;
    lChecks[AIndex].Ok := AOk;
    lChecks[AIndex].Clickable := True;
  end;

begin
  lChecks := nil;
  SetLength(lChecks, 2);
  Add(0, 'MIDI ports', Session.Settings.InPort + ' / ' + Session.Settings.OutPort,
    'Choose the ports on the left and click here.', Session.Connected);
  Add(1, 'Venom answers', 'Firmware version request',
    'Power on, USB or MIDI cables, same DEVICE ID.|Click to test again.', Session.Answered);
  lKey := '';
  for lI := 0 to High(lChecks) do
    lKey := lKey + lChecks[lI].Detail + IntToStr(Ord(lChecks[lI].Ok)) + ';';
  if lKey <> FShownChecks then
  begin
    FShownChecks := lKey;
    FView.SetChecks(lChecks);
  end;
end;

procedure TVenomMidiPage.Tick;
begin
  UpdateChecks;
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
