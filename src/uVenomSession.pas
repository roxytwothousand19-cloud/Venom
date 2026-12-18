unit uVenomSession;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ De verbinding met de Venom en alles wat ermee gebeurt: de Single-edit buffer ophalen en sturen,
  veranderde knoppen live versturen, patches laden en opslaan, .syx bewaren en openen. Geen UI en
  geen eigen klok: Poll krijgt de tijd (ms) van de aanroeper. }

interface

uses
{$IFDEF FPC}
  SysUtils, Classes,
{$ELSE}
  System.SysUtils, System.Classes,
{$ENDIF}
  uRolandSysEx, uRolandChannel, uRolandConnection, uRolandWatch, uMidiMessages, uSysExFile, uVenomSysEx, uVenomParams,
  uVenomPatch, uVenomSettings;

type
  { Waar de sessie op wacht. }
  TVenomWait = (vwNone, vwEditBuffer, vwSendAck, vwRecallAck, vwStoreAck);

  TVenomSession = class
  private
    FChannel: TRolandChannel;
    FWatch: TRolandWatch;
    FQueue: TRolandSendQueue;
    FSingle: TVenomSingle;
    FStatus: string;
    FLog: TStringList;
    FRevision: Integer;
    FLogRevision: Integer;
    FNow: Int64;
    FWait: TVenomWait;
    FWaitSince: Int64;
    FAnswered: Boolean;
    FVersion: string;
    procedure ChannelMidi(Sender: TObject; AOutgoing: Boolean; const ABytes: TBytes);
    procedure SingleChange(Sender: TObject; AOffset, AValue: Integer);
    procedure SetStatus(const AValue: string);
    function WatchOpen(Sender: TObject; const AInName, AOutName: string): Boolean;
    procedure WatchAsk(Sender: TObject);
    procedure StartWait(AWait: TVenomWait);
    procedure HandleDump(const AMsg: TVenomMessage);
    procedure HandleAck(AOk: Boolean);
    function DeviceByte: Integer;
  protected
    { Stuurt een bericht meteen naar het apparaat. Virtueel, zodat een test kan meelezen. }
    procedure Transmit(const AMsg: TBytes); virtual;
    function IsConnected: Boolean; virtual;
  public
    Settings: TVenomSettings;
    constructor Create;
    destructor Destroy; override;
    { Opent de poorten uit Settings en vraagt de firmwareversie. False als dat niet lukt; Status
      zegt waarom. }
    function Connect: Boolean;
    procedure Disconnect;
    { Verbindt bij het opstarten: de poorten uit Settings, of anders de eerste poort met 'Venom' in
      de naam. Daarna kiest Watch (het MIDI-paneel) de poort; die komt dan ook in Settings. }
    procedure Start(ANowMs: Int64);
    function Connected: Boolean;
    { Verwerkt wat er binnenkomt, stuurt hooguit een wachtend bericht en bewaakt de wachttijd. }
    procedure Poll(ANowMs: Int64);
    { Verwerkt een binnengekomen bericht (ook door tests te gebruiken). }
    procedure Receive(const AMsg: TBytes);

    { Vraagt de Single-edit buffer op. }
    procedure RequestSingle;
    { Stuurt de hele Single naar de edit buffer van de Venom. False zonder verbinding. }
    function SendSingle: Boolean;
    { Laadt Single ABank (1..4 = A..D), programma AProgram (0..127) in de edit buffer en vraagt
      hem daarna op. }
    procedure Recall(ABank, AProgram: Integer);
    { Slaat de edit buffer van de Venom op als Single ABank/AProgram. Overschrijft die patch. }
    procedure Store(ABank, AProgram: Integer);
    { Vraagt de firmwareversie (ook om te zien of de Venom antwoordt). }
    procedure RequestVersion;
    { Laadt de eerste Single uit een .syx. False als er geen in staat. }
    function LoadSingle(const AFileName: string): Boolean;
    { Bewaart de Single als .syx (een Write Data Dump naar de edit buffer). }
    procedure SaveSingle(const AFileName: string);
    { Stopt het wachten op een antwoord en leegt de wachtrij. }
    procedure Cancel;
    function Waiting: Boolean;
    procedure AddLog(const ALine: string);

    property Single: TVenomSingle read FSingle;
    property Channel: TRolandChannel read FChannel;
    { De bewaking van de verbinding voor het MIDI-paneel. De Venom is geen Roland: elk geldig
      Venom-bericht telt als antwoord (NoteAnswer), en bij elke vraag gaat ook een versieverzoek mee. }
    property Watch: TRolandWatch read FWatch;
    property Status: string read FStatus;
    property Log: TStringList read FLog;
    { True als de Venom sinds het verbinden iets heeft teruggestuurd. }
    property Answered: Boolean read FAnswered;
    property Version: string read FVersion;
    { Telt op als de status verandert; de UI vergelijkt en tekent dan opnieuw. }
    property Revision: Integer read FRevision;
    property LogRevision: Integer read FLogRevision;
  end;

const
  { Namen van de banken voor het scherm (1..4). }
  VENOM_BANK_NAMES: array[1..4] of string = ('A', 'B', 'C', 'D');

implementation

const
  cTimeoutMs = 3000;
  cRecallWaitMs = 800;      // geen ACK op een recall: dan toch de edit buffer opvragen
  cMaxLog = 500;
  cParamIntervalMs = 15;

constructor TVenomSession.Create;
begin
  inherited Create;
  Settings := VenomDefaultSettings;
  // het Roland-profiel wordt niet gebruikt: alle Venom-berichten gaan via SendNow en OnMidi
  FChannel := TRolandChannel.Create(RolandProfile([$00], 1), 0, 40, 'Venom');
  FChannel.OnMidi := ChannelMidi;
  FWatch := TRolandWatch.Create(FChannel);
  FWatch.OnOpen := WatchOpen;
  FWatch.OnAsk := WatchAsk;
  FQueue := TRolandSendQueue.Create(cParamIntervalMs);
  FSingle := TVenomSingle.Create;
  FSingle.OnUserChange := SingleChange;
  FLog := TStringList.Create;
  FStatus := 'Not connected';
end;

destructor TVenomSession.Destroy;
begin
  FChannel.OnMidi := nil;
  FWatch.Free;
  FChannel.Free;
  FLog.Free;
  FSingle.Free;
  FQueue.Free;
  inherited Destroy;
end;

function TVenomSession.DeviceByte: Integer;
begin
  Result := Settings.DeviceId;
end;

procedure TVenomSession.SetStatus(const AValue: string);
begin
  FStatus := AValue;
  Inc(FRevision);
end;

procedure TVenomSession.StartWait(AWait: TVenomWait);
begin
  FWait := AWait;
  FWaitSince := FNow;
  Inc(FRevision);
end;

procedure TVenomSession.Transmit(const AMsg: TBytes);
begin
  FChannel.SendNow(AMsg);
end;

function TVenomSession.IsConnected: Boolean;
begin
  Result := FChannel.Connected;
end;

function TVenomSession.Connected: Boolean;
begin
  Result := IsConnected;
end;

function TVenomSession.WatchOpen(Sender: TObject; const AInName, AOutName: string): Boolean;
begin
  Settings.InPort := AInName;
  Settings.OutPort := AOutName;
  Result := Connect;
end;

procedure TVenomSession.WatchAsk(Sender: TObject);
begin
  RequestVersion;
end;

procedure TVenomSession.Start(ANowMs: Int64);
begin
  FWatch.SetPorts(Settings.InPort, Settings.OutPort);
  if FWatch.PreferPort('Venom') then
    FWatch.Connect(ANowMs);
end;

function TVenomSession.Connect: Boolean;
begin
  Cancel;
  FAnswered := False;
  FVersion := '';
  Result := (Settings.InPort <> '') and (Settings.OutPort <> '') and
    FChannel.Open(Settings.InPort, Settings.OutPort);
  if Result then
  begin
    SetStatus('Connected');
    RequestVersion;
  end
  else if FChannel.LastError <> '' then
    SetStatus(FChannel.LastError)
  else
    SetStatus('Choose a MIDI input and output first');
end;

procedure TVenomSession.Disconnect;
begin
  Cancel;
  FChannel.Close;
  FAnswered := False;
  SetStatus('Not connected');
end;

procedure TVenomSession.Cancel;
begin
  FQueue.Clear;
  FWait := vwNone;
  Inc(FRevision);
end;

function TVenomSession.Waiting: Boolean;
begin
  Result := FWait <> vwNone;
end;

procedure TVenomSession.AddLog(const ALine: string);
begin
  FLog.Add(ALine);
  while FLog.Count > cMaxLog do
    FLog.Delete(0);
  Inc(FLogRevision);
end;

procedure TVenomSession.ChannelMidi(Sender: TObject; AOutgoing: Boolean; const ABytes: TBytes);
begin
  RolandLogMidi(FLog, AOutgoing, ABytes, cMaxLog);
  Inc(FLogRevision);
  if not AOutgoing then
    Receive(ABytes);
end;

procedure TVenomSession.SingleChange(Sender: TObject; AOffset, AValue: Integer);
var
  lValue: Integer;
begin
  // een negatieve waarde gaat als de byte van de dump (aanname, zie docs\midi-sysex.md)
  lValue := VenomValueToByte(AOffset, AValue);
  FQueue.Enqueue(BuildVenomParamWrite(DeviceByte, VENOM_TYPE_SINGLE_PARAM, AOffset, lValue), AOffset);
end;

procedure TVenomSession.Poll(ANowMs: Int64);
var
  lMsg: TBytes;
begin
  FNow := ANowMs;
  FChannel.Poll(ANowMs);
  if IsConnected and FQueue.TryDequeue(ANowMs, lMsg) then
    Transmit(lMsg);
  case FWait of
    vwRecallAck:
      if FNow - FWaitSince > cRecallWaitMs then
        RequestSingle;
    vwEditBuffer, vwSendAck, vwStoreAck:
      if FNow - FWaitSince > cTimeoutMs then
      begin
        FWait := vwNone;
        SetStatus('No answer from the Venom');
      end;
  end;
end;

{ Bytes als tekst; alleen afdrukbare ASCII. }
function AsciiText(const AData: TBytes): string;
var
  lI: Integer;
begin
  Result := '';
  for lI := 0 to High(AData) do
    if (AData[lI] >= 32) and (AData[lI] <= 126) then
      Result := Result + Char(AData[lI]);
end;

procedure TVenomSession.Receive(const AMsg: TBytes);
var
  lMsg: TVenomMessage;
begin
  if not ParseVenom(AMsg, lMsg) then
    Exit;
  FWatch.NoteAnswer;
  if not FAnswered then
  begin
    FAnswered := True;
    Inc(FRevision);
  end;
  case lMsg.Kind of
    vkVersion:
      // het MIDI-paneel vraagt regelmatig opnieuw: alleen melden als de versie nieuw is
      if (Length(lMsg.Data) > 0) and (FVersion <> Trim(AsciiText(lMsg.Data))) then
      begin
        FVersion := Trim(AsciiText(lMsg.Data));
        SetStatus('Venom firmware ' + FVersion);
      end;
    vkParam:
      if (lMsg.Value >= 0) and (lMsg.Addr1 = VENOM_TYPE_SINGLE_PARAM) then
        FSingle.SetFromDevice(lMsg.Offset,
          VenomValueFromByte(lMsg.Offset, Byte(lMsg.Value and $FF)));
    vkDump:
      HandleDump(lMsg);
    vkAck:
      HandleAck(True);
    vkNak:
      HandleAck(False);
    vkCancel:
      begin
        FWait := vwNone;
        SetStatus('The Venom cancelled the transfer');
      end;
  end;
end;

procedure TVenomSession.HandleDump(const AMsg: TVenomMessage);
var
  lSingle: Boolean;
begin
  lSingle := ((AMsg.Addr1 = VENOM_TYPE_EDIT_BUFFER) and (AMsg.Addr2 = VENOM_BUF_SINGLE)) or
    (AMsg.Addr1 = VENOM_TYPE_SINGLE);
  if not AMsg.ChecksumOk then
  begin
    Transmit(BuildVenomHandshake(DeviceByte, VENOM_CMD_NAK));
    SetStatus('Checksum error, asked the Venom to send again');
    Exit;
  end;
  Transmit(BuildVenomHandshake(DeviceByte, VENOM_CMD_ACK));
  if not lSingle then
    Exit;
  FSingle.LoadFromData(AMsg.Data);
  if FWait = vwEditBuffer then
    FWait := vwNone;
  SetStatus(Format('Received %s (%d bytes)', [FSingle.Name, Length(AMsg.Data)]));
end;

procedure TVenomSession.HandleAck(AOk: Boolean);
begin
  case FWait of
    vwSendAck:
      begin
        FWait := vwNone;
        if AOk then
          SetStatus('Sent to the Venom')
        else
          SetStatus('The Venom did not accept the data');
      end;
    vwStoreAck:
      begin
        FWait := vwNone;
        if AOk then
          SetStatus('Stored')
        else
          SetStatus('Store failed (read-only memory?)');
      end;
    vwRecallAck:
      if AOk then
        RequestSingle
      else
      begin
        FWait := vwNone;
        SetStatus('Recall failed');
      end;
  end;
end;

procedure TVenomSession.RequestVersion;
begin
  if IsConnected then
    Transmit(BuildVenomVersionRequest(DeviceByte));
end;

procedure TVenomSession.RequestSingle;
begin
  if not IsConnected then
  begin
    SetStatus('Not connected');
    Exit;
  end;
  Transmit(BuildVenomEditBufferRequest(DeviceByte, VENOM_BUF_SINGLE));
  StartWait(vwEditBuffer);
  SetStatus('Requesting the Single edit buffer');
end;

function TVenomSession.SendSingle: Boolean;
begin
  Result := IsConnected;
  if not Result then
  begin
    SetStatus('Not connected');
    Exit;
  end;
  FQueue.Clear;
  Transmit(BuildVenomDumpWrite(DeviceByte, VENOM_TYPE_EDIT_BUFFER, VENOM_BUF_SINGLE, 0,
    FSingle.ToData));
  StartWait(vwSendAck);
  SetStatus('Sending ' + FSingle.Name);
end;

function ClampBank(ABank: Integer): Integer;
begin
  if ABank < Low(VENOM_BANK_NAMES) then
    Result := Low(VENOM_BANK_NAMES)
  else if ABank > High(VENOM_BANK_NAMES) then
    Result := High(VENOM_BANK_NAMES)
  else
    Result := ABank;
end;

procedure TVenomSession.Recall(ABank, AProgram: Integer);
begin
  ABank := ClampBank(ABank);
  if not IsConnected then
  begin
    SetStatus('Not connected');
    Exit;
  end;
  Transmit(BuildVenomRecall(DeviceByte, VENOM_TYPE_SINGLE, ABank, AProgram));
  StartWait(vwRecallAck);
  SetStatus(Format('Recalling Single %s%.3d', [VENOM_BANK_NAMES[ABank], AProgram]));
end;

procedure TVenomSession.Store(ABank, AProgram: Integer);
begin
  ABank := ClampBank(ABank);
  if not IsConnected then
  begin
    SetStatus('Not connected');
    Exit;
  end;
  Transmit(BuildVenomStore(DeviceByte, VENOM_TYPE_SINGLE, ABank, AProgram));
  StartWait(vwStoreAck);
  SetStatus(Format('Storing as Single %s%.3d', [VENOM_BANK_NAMES[ABank], AProgram]));
end;

function TVenomSession.LoadSingle(const AFileName: string): Boolean;
var
  lMessages: TMidiMessages;
  lMsg: TVenomMessage;
  lI: Integer;
begin
  Result := False;
  lMessages := LoadSysExFile(AFileName);
  for lI := 0 to High(lMessages) do
    if ParseVenom(lMessages[lI], lMsg) and (lMsg.Kind = vkDump) and lMsg.ChecksumOk and
       (((lMsg.Addr1 = VENOM_TYPE_EDIT_BUFFER) and (lMsg.Addr2 = VENOM_BUF_SINGLE)) or
        (lMsg.Addr1 = VENOM_TYPE_SINGLE)) then
    begin
      FSingle.LoadFromData(lMsg.Data);
      SetStatus('Loaded ' + FSingle.Name + ' - SEND puts it in the Venom');
      Exit(True);
    end;
  SetStatus('No Venom Single in ' + ExtractFileName(AFileName));
end;

procedure TVenomSession.SaveSingle(const AFileName: string);
var
  lMessages: TMidiMessages;
begin
  lMessages := nil;
  SetLength(lMessages, 1);
  lMessages[0] := BuildVenomDumpWrite(DeviceByte, VENOM_TYPE_EDIT_BUFFER, VENOM_BUF_SINGLE, 0,
    FSingle.ToData);
  SaveSysExFile(AFileName, lMessages);
  SetStatus('Saved ' + ExtractFileName(AFileName));
end;

end.
