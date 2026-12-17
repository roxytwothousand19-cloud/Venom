unit uVenomSysEx;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ De SysEx van de M-Audio Venom (handleiding, Appendix B, blz. 86-103; samenvatting in
  docs\midi-sysex.md). Berichten maken en lezen: losse parameters (14-bit offset en waarde, zonder
  checksum), dumps (8 bits in 7 bits, met checksum), patches laden en opslaan, en de handshake.
  Geen MIDI-toegang en geen UI. }

interface

uses
{$IFDEF FPC}
  SysUtils;
{$ELSE}
  System.SysUtils;
{$ENDIF}

const
  VENOM_CLASS = $21;               // device class van de Venom, na de fabrikant-ID 00 01 05
  VENOM_DEVICE_ALL = $7F;          // device-ID uit de voorbeelden van de handleiding
  VENOM_HEADER_LEN = 6;            // F0 + 00 01 05 + 21 + <id>
  VENOM_MAX_VALUE = $3FFF;         // een parameterwaarde is 14 bits
  VENOM_MAX_OFFSET = $3FFF;        // een parameteroffset is 14 bits
  VENOM_NAME_LEN = 10;             // namen van patches en patterns

  { <cmd> }
  VENOM_CMD_VERSION = $00;         // firmwareversie als ASCII
  VENOM_CMD_REQUEST = $01;         // Request Data Dump
  VENOM_CMD_WRITE = $02;           // Write Data Dump (ook het antwoord op een request)
  VENOM_CMD_RECALL = $05;          // patch in de edit buffer laden
  VENOM_CMD_STORE = $06;           // edit buffer opslaan
  VENOM_CMD_FACTORY = $09;         // fabrieksinstellingen terugzetten
  VENOM_CMD_CANCEL = $7D;
  { De handleiding spreekt zichzelf tegen: de opdrachtentabel noemt 7E ACK en 7F NAK, de uitleg
    over de handshake en beide voorbeelden zeggen 7F ACK en 7E NAK. Die laatste lezing staat hier;
    nog controleren met een echt apparaat. }
  VENOM_CMD_ACK = $7F;
  VENOM_CMD_NAK = $7E;

  { <addr1>: dumps (00-07, met checksum) }
  VENOM_TYPE_EDIT_BUFFER = $00;
  VENOM_TYPE_SINGLE = $01;
  VENOM_TYPE_MULTI = $02;
  VENOM_TYPE_ARP_DATA = $03;
  VENOM_TYPE_ARP_PATTERN = $04;
  VENOM_TYPE_SINGLE_NAME = $05;
  VENOM_TYPE_MULTI_NAME = $06;
  VENOM_TYPE_ARP_NAME = $07;
  { <addr1>: losse parameters (08-14, zonder checksum) }
  VENOM_TYPE_GLOBAL_PARAM = $08;
  VENOM_TYPE_SINGLE_PARAM = $09;
  VENOM_TYPE_MULTI_PARAM = $0A;
  VENOM_TYPE_PART1_PARAM = $0B;    // Multi Part 1..4: $0B..$0E
  VENOM_TYPE_EFFECT_PARAM = $0F;
  VENOM_TYPE_ARP_SINGLE_PARAM = $10;
  VENOM_TYPE_ARP_PART1_PARAM = $11; // Arp Part 1..4: $11..$14
  VENOM_TYPE_LAST = $14;

  { <addr2> bij VENOM_TYPE_EDIT_BUFFER: welke buffer }
  VENOM_BUF_GLOBAL = $00;
  VENOM_BUF_SINGLE = $01;
  VENOM_BUF_MULTI = $02;
  VENOM_BUF_MULTI_PART1 = $03;     // Part 1..4: $03..$06
  VENOM_BUF_EFFECT = $07;
  VENOM_BUF_ARP_HEADER_SINGLE = $08;
  VENOM_BUF_ARP_HEADER_PART1 = $09; // Part 1..4: $09..$0C
  VENOM_BUF_ARP_PATTERN_SINGLE = $0D;
  VENOM_BUF_ARP_PATTERN_PART1 = $0E; // Part 1..4: $0E..$11
  VENOM_BUF_LAST = $11;

  { <addr2> bij dumps 01-07 }
  VENOM_DUMP_ALL = 0;              // alle patches (addr3 = 0)
  VENOM_DUMP_ONE = 1;              // een patch (addr3 = nummer 0..127)

type
  { De soort bericht, bepaald uit <cmd> en <addr1>. }
  TVenomKind = (vkUnknown, vkVersion, vkRequest, vkParam, vkDump, vkRecall, vkStore, vkFactory,
    vkAck, vkNak, vkCancel);

  { Een gelezen Venom-bericht. }
  TVenomMessage = record
    Kind: TVenomKind;
    Device: Byte;
    Cmd: Byte;
    Addr1: Byte;
    Addr2: Byte;
    Addr3: Byte;
    Offset: Integer;               // vkParam: 14-bit offset uit addr2/addr3
    Value: Integer;                // vkParam met waarde: 14-bit waarde; anders -1
    Data: TBytes;                  // vkDump: uitgepakte 8-bit data; vkVersion: de ruwe bytes
    ChecksumOk: Boolean;           // vkDump: of de checksum klopt; anders True
  end;

{ Pakt 8-bit data in voor MIDI: per groep van hoogstens 7 bytes eerst een byte met de hoogste
  bits (bit 0 = eerste byte van de groep), daarna de bytes zonder hoogste bit. Een laatste,
  kortere groep krijgt evenveel bytes als hij heeft (aanname; de handleiding beschrijft alleen
  volle groepen). }
function VenomPack(const AData: array of Byte): TBytes;
{ Het omgekeerde van VenomPack. }
function VenomUnpack(const AData: array of Byte): TBytes;
{ De checksum over de bytes vanaf <cmd> tot en met de laatste databyte: (0 - som) and $7F. }
function VenomChecksum(const ABytes: array of Byte): Byte;

{ Het device-ID begrensd op 0..127. }
function VenomDeviceByte(ADevice: Integer): Byte;
{ True als AType een losse-parametersoort is ($08..$14). }
function VenomIsParamType(AType: Byte): Boolean;
{ True als AType een dumpsoort is ($00..$07). }
function VenomIsDumpType(AType: Byte): Boolean;
{ De parametersoort van Multi Part APart (1..4). }
function VenomMultiPartParamType(APart: Integer): Byte;
{ De parametersoort van Arp Part APart (1..4). }
function VenomArpPartParamType(APart: Integer): Byte;

{ Vraagt de firmwareversie op. }
function BuildVenomVersionRequest(ADevice: Integer): TBytes;
{ Vraagt een dump op: AType $00..$07 met addr2 en addr3 zoals in de handleiding. }
function BuildVenomDumpRequest(ADevice: Integer; AType, AAddr2, AAddr3: Byte): TBytes;
{ Vraagt een edit buffer op (VENOM_BUF_...). }
function BuildVenomEditBufferRequest(ADevice: Integer; ABuffer: Byte): TBytes;
{ Stuurt een dump: de data wordt ingepakt en krijgt een checksum. }
function BuildVenomDumpWrite(ADevice: Integer; AType, AAddr2, AAddr3: Byte;
  const AData: array of Byte): TBytes;
{ Vraagt een losse parameter op: AType $08..$14, AOffset 0..$3FFF. }
function BuildVenomParamRequest(ADevice: Integer; AType: Byte; AOffset: Integer): TBytes;
{ Zet een losse parameter: AValue 0..$3FFF, als twee bytes van 7 bits. Geen checksum. }
function BuildVenomParamWrite(ADevice: Integer; AType: Byte; AOffset, AValue: Integer): TBytes;
{ Laadt een patch in de edit buffer: AType VENOM_TYPE_SINGLE of VENOM_TYPE_MULTI. ABank zoals in
  de voorbeelden (Bank B = 2, Bank D = 4; 0 = alleen van modus wisselen), AProgram 0..127. }
function BuildVenomRecall(ADevice: Integer; AType: Byte; ABank, AProgram: Integer): TBytes;
{ Slaat de edit buffer op als patch; argumenten als bij BuildVenomRecall. }
function BuildVenomStore(ADevice: Integer; AType: Byte; ABank, AProgram: Integer): TBytes;
{ Zet de fabrieksinstellingen terug. }
function BuildVenomFactoryReset(ADevice: Integer): TBytes;
{ ACK, NAK of Cancel (VENOM_CMD_ACK, VENOM_CMD_NAK, VENOM_CMD_CANCEL). }
function BuildVenomHandshake(ADevice: Integer; ACmd: Byte): TBytes;

{ True als AMsg een volledig Venom-bericht is (F0 00 01 05 21 ... F7). }
function IsVenomSysEx(const AMsg: TBytes): Boolean;
{ Leest een Venom-bericht. False als het geen Venom-bericht is of te kort voor zijn soort. Bij een
  dump met een verkeerde checksum is het resultaat True en ChecksumOk False. }
function ParseVenom(const AMsg: TBytes; out AResult: TVenomMessage): Boolean;
{ Maakt een naam van uitgepakte naamdata: tot het eerste #0, hoogstens VENOM_NAME_LEN tekens,
  zonder spaties aan het eind. }
function VenomNameFromData(const AData: array of Byte): string;
{ De naam als VENOM_NAME_LEN bytes ASCII, aangevuld met spaties; tekens buiten 32..126 worden '?'. }
function VenomNameToData(const AName: string): TBytes;

implementation

const
  cManufacturer: array[0..2] of Byte = ($00, $01, $05);

function Clamp(AValue, AMin, AMax: Integer): Integer;
begin
  if AValue < AMin then
    Result := AMin
  else if AValue > AMax then
    Result := AMax
  else
    Result := AValue;
end;

function VenomPack(const AData: array of Byte): TBytes;
var
  lCount, lGroup, lInGroup, lI, lOut, lHigh: Integer;
begin
  lCount := Length(AData);
  Result := nil;
  SetLength(Result, lCount + (lCount + 6) div 7);
  lOut := 0;
  lGroup := 0;
  while lGroup < lCount do
  begin
    lInGroup := Clamp(lCount - lGroup, 0, 7);
    lHigh := 0;
    for lI := 0 to lInGroup - 1 do
      if AData[lGroup + lI] and $80 <> 0 then
        lHigh := lHigh or (1 shl lI);
    Result[lOut] := Byte(lHigh);
    Inc(lOut);
    for lI := 0 to lInGroup - 1 do
    begin
      Result[lOut] := AData[lGroup + lI] and $7F;
      Inc(lOut);
    end;
    Inc(lGroup, 7);
  end;
end;

function VenomUnpack(const AData: array of Byte): TBytes;
var
  lCount, lPos, lInGroup, lI, lOut: Integer;
  lHigh: Byte;
begin
  lCount := Length(AData);
  Result := nil;
  SetLength(Result, lCount);       // ruim genoeg; aan het eind ingekort
  lOut := 0;
  lPos := 0;
  while lPos < lCount do
  begin
    lHigh := AData[lPos];
    Inc(lPos);
    lInGroup := Clamp(lCount - lPos, 0, 7);
    for lI := 0 to lInGroup - 1 do
    begin
      Result[lOut] := AData[lPos + lI] and $7F;
      if lHigh and (1 shl lI) <> 0 then
        Result[lOut] := Result[lOut] or $80;
      Inc(lOut);
    end;
    Inc(lPos, lInGroup);
  end;
  SetLength(Result, lOut);
end;

function VenomChecksum(const ABytes: array of Byte): Byte;
var
  lI, lSum: Integer;
begin
  lSum := 0;
  for lI := 0 to High(ABytes) do
    Inc(lSum, ABytes[lI]);
  Result := Byte((0 - lSum) and $7F);
end;

function VenomDeviceByte(ADevice: Integer): Byte;
begin
  Result := Byte(Clamp(ADevice, 0, $7F));
end;

function VenomIsParamType(AType: Byte): Boolean;
begin
  Result := (AType >= VENOM_TYPE_GLOBAL_PARAM) and (AType <= VENOM_TYPE_LAST);
end;

function VenomIsDumpType(AType: Byte): Boolean;
begin
  Result := AType <= VENOM_TYPE_ARP_NAME;
end;

function VenomMultiPartParamType(APart: Integer): Byte;
begin
  Result := Byte(VENOM_TYPE_PART1_PARAM + Clamp(APart, 1, 4) - 1);
end;

function VenomArpPartParamType(APart: Integer): Byte;
begin
  Result := Byte(VENOM_TYPE_ARP_PART1_PARAM + Clamp(APart, 1, 4) - 1);
end;

{ F0, fabrikant, klasse, device en <cmd>; ALen is de totale lengte van het bericht. }
function NewMessage(ADevice: Integer; ACmd: Byte; ALen: Integer): TBytes;
begin
  Result := nil;
  SetLength(Result, ALen);
  Result[0] := $F0;
  Result[1] := cManufacturer[0];
  Result[2] := cManufacturer[1];
  Result[3] := cManufacturer[2];
  Result[4] := VENOM_CLASS;
  Result[5] := VenomDeviceByte(ADevice);
  Result[6] := ACmd;
  Result[ALen - 1] := $F7;
end;

{ Een bericht met <cmd> en drie adresbytes, zonder data. }
function AddrMessage(ADevice: Integer; ACmd, AAddr1, AAddr2, AAddr3: Byte): TBytes;
begin
  Result := NewMessage(ADevice, ACmd, 11);
  Result[7] := AAddr1 and $7F;
  Result[8] := AAddr2 and $7F;
  Result[9] := AAddr3 and $7F;
end;

function BuildVenomVersionRequest(ADevice: Integer): TBytes;
begin
  Result := NewMessage(ADevice, VENOM_CMD_VERSION, 8);
end;

function BuildVenomDumpRequest(ADevice: Integer; AType, AAddr2, AAddr3: Byte): TBytes;
begin
  Result := AddrMessage(ADevice, VENOM_CMD_REQUEST, AType, AAddr2, AAddr3);
end;

function BuildVenomEditBufferRequest(ADevice: Integer; ABuffer: Byte): TBytes;
begin
  Result := BuildVenomDumpRequest(ADevice, VENOM_TYPE_EDIT_BUFFER, ABuffer, 0);
end;

function BuildVenomDumpWrite(ADevice: Integer; AType, AAddr2, AAddr3: Byte;
  const AData: array of Byte): TBytes;
var
  lPacked: TBytes;
  lI, lEnd: Integer;
begin
  lPacked := VenomPack(AData);
  Result := NewMessage(ADevice, VENOM_CMD_WRITE, 12 + Length(lPacked));
  Result[7] := AType and $7F;
  Result[8] := AAddr2 and $7F;
  Result[9] := AAddr3 and $7F;
  for lI := 0 to High(lPacked) do
    Result[10 + lI] := lPacked[lI];
  lEnd := 10 + Length(lPacked);    // plaats van de checksum
  Result[lEnd] := VenomChecksum(Copy(Result, 6, lEnd - 6));
end;

function OffsetMessage(ADevice: Integer; ACmd, AType: Byte; AOffset, ALen: Integer): TBytes;
begin
  AOffset := Clamp(AOffset, 0, VENOM_MAX_OFFSET);
  Result := NewMessage(ADevice, ACmd, ALen);
  Result[7] := AType and $7F;
  Result[8] := Byte(AOffset shr 7);
  Result[9] := Byte(AOffset and $7F);
end;

function BuildVenomParamRequest(ADevice: Integer; AType: Byte; AOffset: Integer): TBytes;
begin
  Result := OffsetMessage(ADevice, VENOM_CMD_REQUEST, AType, AOffset, 11);
end;

function BuildVenomParamWrite(ADevice: Integer; AType: Byte; AOffset, AValue: Integer): TBytes;
begin
  AValue := Clamp(AValue, 0, VENOM_MAX_VALUE);
  Result := OffsetMessage(ADevice, VENOM_CMD_WRITE, AType, AOffset, 13);
  Result[10] := Byte(AValue shr 7);
  Result[11] := Byte(AValue and $7F);
end;

function BuildVenomRecall(ADevice: Integer; AType: Byte; ABank, AProgram: Integer): TBytes;
begin
  Result := AddrMessage(ADevice, VENOM_CMD_RECALL, AType, Byte(Clamp(ABank, 0, $7F)),
    Byte(Clamp(AProgram, 0, $7F)));
end;

function BuildVenomStore(ADevice: Integer; AType: Byte; ABank, AProgram: Integer): TBytes;
begin
  Result := AddrMessage(ADevice, VENOM_CMD_STORE, AType, Byte(Clamp(ABank, 0, $7F)),
    Byte(Clamp(AProgram, 0, $7F)));
end;

function BuildVenomFactoryReset(ADevice: Integer): TBytes;
begin
  Result := NewMessage(ADevice, VENOM_CMD_FACTORY, 8);
end;

function BuildVenomHandshake(ADevice: Integer; ACmd: Byte): TBytes;
begin
  Result := NewMessage(ADevice, ACmd and $7F, 8);
end;

function IsVenomSysEx(const AMsg: TBytes): Boolean;
begin
  Result := (Length(AMsg) >= VENOM_HEADER_LEN + 2) and (AMsg[0] = $F0) and
    (AMsg[1] = cManufacturer[0]) and (AMsg[2] = cManufacturer[1]) and
    (AMsg[3] = cManufacturer[2]) and (AMsg[4] = VENOM_CLASS) and (AMsg[High(AMsg)] = $F7);
end;

function ParseVenom(const AMsg: TBytes; out AResult: TVenomMessage): Boolean;
var
  lLen, lBody: Integer;
begin
  Result := False;
  AResult.Kind := vkUnknown;
  AResult.Device := 0;
  AResult.Cmd := 0;
  AResult.Addr1 := 0;
  AResult.Addr2 := 0;
  AResult.Addr3 := 0;
  AResult.Offset := 0;
  AResult.Value := -1;
  AResult.Data := nil;
  AResult.ChecksumOk := True;
  if not IsVenomSysEx(AMsg) then
    Exit;
  lLen := Length(AMsg);
  AResult.Device := AMsg[5];
  AResult.Cmd := AMsg[6];
  case AResult.Cmd of
    VENOM_CMD_VERSION:
      begin
        AResult.Kind := vkVersion;
        AResult.Data := Copy(AMsg, 7, lLen - 8);
        Exit(True);
      end;
    VENOM_CMD_FACTORY:
      begin
        AResult.Kind := vkFactory;
        Exit(True);
      end;
    VENOM_CMD_ACK:
      begin
        AResult.Kind := vkAck;
        Exit(True);
      end;
    VENOM_CMD_NAK:
      begin
        AResult.Kind := vkNak;
        Exit(True);
      end;
    VENOM_CMD_CANCEL:
      begin
        AResult.Kind := vkCancel;
        Exit(True);
      end;
  end;

  // de overige opdrachten hebben drie adresbytes
  if lLen < 11 then
    Exit;
  AResult.Addr1 := AMsg[7];
  AResult.Addr2 := AMsg[8];
  AResult.Addr3 := AMsg[9];
  lBody := lLen - 11;              // bytes tussen addr3 en F7
  case AResult.Cmd of
    VENOM_CMD_RECALL: AResult.Kind := vkRecall;
    VENOM_CMD_STORE: AResult.Kind := vkStore;
    VENOM_CMD_REQUEST:
      if VenomIsParamType(AResult.Addr1) then
      begin
        AResult.Kind := vkParam;
        AResult.Offset := (AResult.Addr2 shl 7) or AResult.Addr3;
      end
      else
        AResult.Kind := vkRequest;
    VENOM_CMD_WRITE:
      if VenomIsParamType(AResult.Addr1) then
      begin
        if lBody < 2 then
          Exit;
        AResult.Kind := vkParam;
        AResult.Offset := (AResult.Addr2 shl 7) or AResult.Addr3;
        AResult.Value := (AMsg[10] shl 7) or AMsg[11];
      end
      else if VenomIsDumpType(AResult.Addr1) then
      begin
        if lBody < 1 then          // in elk geval een checksum
          Exit;
        AResult.Kind := vkDump;
        AResult.ChecksumOk := VenomChecksum(Copy(AMsg, 6, lLen - 7)) = 0;
        AResult.Data := VenomUnpack(Copy(AMsg, 10, lBody - 1));
      end
      else
        Exit;
  else
    Exit;
  end;
  Result := True;
end;

function VenomNameFromData(const AData: array of Byte): string;
var
  lI: Integer;
begin
  Result := '';
  for lI := 0 to High(AData) do
  begin
    if (AData[lI] = 0) or (Length(Result) >= VENOM_NAME_LEN) then
      Break;
    Result := Result + Char(AData[lI] and $7F);
  end;
  Result := TrimRight(Result);
end;

function VenomNameToData(const AName: string): TBytes;
var
  lI, lCode: Integer;
begin
  Result := nil;
  SetLength(Result, VENOM_NAME_LEN);
  for lI := 0 to VENOM_NAME_LEN - 1 do
  begin
    if lI < Length(AName) then
    begin
      lCode := Ord(AName[lI + 1]);
      if (lCode < 32) or (lCode > 126) then
        lCode := Ord('?');
    end
    else
      lCode := 32;
    Result[lI] := Byte(lCode);
  end;
end;

end.
