program TestVenom;

{$MODE Delphi}
{$APPTYPE CONSOLE}

{ Controleert de Venom-SysEx zonder apparaat, met de voorbeelden uit de handleiding (Appendix B). }

uses
{$IFDEF UNIX}
  cthreads,
{$ENDIF}
  SysUtils, uVenomSysEx, uVenomParams, uVenomPatch, uVenomSession;

type
  { De sessie met een verbinding die alleen onthoudt wat er verstuurd wordt. }
  TFakeSession = class(TVenomSession)
  protected
    procedure Transmit(const AMsg: TBytes); override;
    function IsConnected: Boolean; override;
  public
    Sent: array of TBytes;
    Online: Boolean;
    function LastSent: string;
  end;

var
  Passed: Integer = 0;
  Failed: Integer = 0;

procedure TFakeSession.Transmit(const AMsg: TBytes);
begin
  SetLength(Sent, Length(Sent) + 1);
  Sent[High(Sent)] := Copy(AMsg);
end;

function TFakeSession.IsConnected: Boolean;
begin
  Result := Online;
end;

procedure Check(ACondition: Boolean; const AName: string);
begin
  if ACondition then
    Inc(Passed)
  else
  begin
    Inc(Failed);
    WriteLn('MISLUKT: ', AName);
  end;
end;

function Hex(const ABytes: TBytes): string;
var
  lI: Integer;
begin
  Result := '';
  for lI := 0 to High(ABytes) do
  begin
    if lI > 0 then
      Result := Result + ' ';
    Result := Result + IntToHex(ABytes[lI], 2);
  end;
end;

function TFakeSession.LastSent: string;
begin
  if Length(Sent) = 0 then
    Result := ''
  else
    Result := Hex(Sent[High(Sent)]);
end;

procedure CheckBytes(const AActual: TBytes; const AExpected: string; const AName: string);
begin
  Check(Hex(AActual) = AExpected, AName + ': ' + Hex(AActual) + ' <> ' + AExpected);
end;

procedure TestManualExamples;
begin
  // blz. 88: Multi Part2, parameter 180 opvragen
  CheckBytes(BuildVenomParamRequest(VENOM_DEVICE_ALL, VenomMultiPartParamType(2), 180),
    'F0 00 01 05 21 7F 01 0C 01 34 F7', 'parameter opvragen');
  // blz. 88-89: dezelfde parameter op $2FF zetten
  CheckBytes(BuildVenomParamWrite(VENOM_DEVICE_ALL, VenomMultiPartParamType(2), 180, $2FF),
    'F0 00 01 05 21 7F 02 0C 01 34 05 7F F7', 'parameter zetten');
  // blz. 88: alle arp-data opvragen
  CheckBytes(BuildVenomDumpRequest(VENOM_DEVICE_ALL, VENOM_TYPE_ARP_DATA, VENOM_DUMP_ALL, 0),
    'F0 00 01 05 21 7F 01 03 00 00 F7', 'arp-data opvragen');
  // blz. 90: Single uit Bank D, programma 15 laden
  CheckBytes(BuildVenomRecall(VENOM_DEVICE_ALL, VENOM_TYPE_SINGLE, 4, 15),
    'F0 00 01 05 21 7F 05 01 04 0F F7', 'recall');
  // blz. 91: Multi-edit buffer opslaan in Bank B, programma 40
  CheckBytes(BuildVenomStore(VENOM_DEVICE_ALL, VENOM_TYPE_MULTI, 2, 40),
    'F0 00 01 05 21 7F 06 02 02 28 F7', 'store');
  // blz. 91-92: handshake
  CheckBytes(BuildVenomHandshake(VENOM_DEVICE_ALL, VENOM_CMD_ACK), 'F0 00 01 05 21 7F 7F F7', 'ACK');
  CheckBytes(BuildVenomHandshake(VENOM_DEVICE_ALL, VENOM_CMD_NAK), 'F0 00 01 05 21 7F 7E F7', 'NAK');
  CheckBytes(BuildVenomHandshake(VENOM_DEVICE_ALL, VENOM_CMD_CANCEL), 'F0 00 01 05 21 7F 7D F7', 'Cancel');
  // blz. 90: checksum van het naamvoorbeeld, vanaf <cmd> tot en met de laatste databyte
  Check(VenomChecksum([$02, $07, $01, $00, $14, $53, $6F, $66, $74, $20, $42, $00, $61, $73,
    $73, $20, $31]) = $4C, 'checksum van het naamvoorbeeld');
end;

procedure TestPacking;
var
  lData, lPacked, lBack: TBytes;
  lI, lLen: Integer;
  lSame: Boolean;
begin
  CheckBytes(VenomPack([$80, $01, $FF, $00, $7F, $81, $02]), '25 00 01 7F 00 7F 01 02', 'pack 7 bytes');
  CheckBytes(VenomPack([$FF, $01, $80]), '05 7F 01 00', 'pack kortere groep');
  Check(Length(VenomPack([])) = 0, 'pack leeg');
  for lLen := 0 to 30 do
  begin
    SetLength(lData, lLen);
    for lI := 0 to lLen - 1 do
      lData[lI] := Byte(lI * 37 + 200);
    lPacked := VenomPack(lData);
    lSame := Length(lPacked) = lLen + (lLen + 6) div 7;
    for lI := 0 to High(lPacked) do
      if lPacked[lI] > $7F then
        lSame := False;
    lBack := VenomUnpack(lPacked);
    lSame := lSame and (Length(lBack) = lLen);
    if lSame then
      for lI := 0 to lLen - 1 do
        if lBack[lI] <> lData[lI] then
          lSame := False;
    Check(lSame, 'pack/unpack heen en terug, lengte ' + IntToStr(lLen));
  end;
end;

procedure TestParse;
var
  lMsg: TBytes;
  lRes: TVenomMessage;
begin
  // dump met checksum heen en terug
  lMsg := BuildVenomDumpWrite(3, VENOM_TYPE_EDIT_BUFFER, VENOM_BUF_ARP_HEADER_PART1, 0,
    [$00, $80, $FF, $41, $7F, $10, $20, $30, $C0]);
  Check(Copy(Hex(lMsg), 1, 29) = 'F0 00 01 05 21 03 02 00 09 00', 'dump: kop');
  Check(VenomChecksum(Copy(lMsg, 6, Length(lMsg) - 7)) = 0, 'dump: som met checksum is 0');
  Check(ParseVenom(lMsg, lRes), 'dump: gelezen');
  Check(lRes.Kind = vkDump, 'dump: soort');
  Check(lRes.Device = 3, 'dump: device');
  Check((lRes.Addr1 = 0) and (lRes.Addr2 = VENOM_BUF_ARP_HEADER_PART1), 'dump: adres');
  Check(lRes.ChecksumOk, 'dump: checksum');
  Check(Hex(lRes.Data) = '00 80 FF 41 7F 10 20 30 C0', 'dump: data ' + Hex(lRes.Data));

  // een verkeerde checksum wordt gemeld
  lMsg[10] := lMsg[10] xor $01;
  Check(ParseVenom(lMsg, lRes) and not lRes.ChecksumOk, 'dump: verkeerde checksum');

  // parameter
  Check(ParseVenom(BuildVenomParamWrite(0, VENOM_TYPE_SINGLE_PARAM, $13C, 9000), lRes),
    'parameter: gelezen');
  Check((lRes.Kind = vkParam) and (lRes.Offset = $13C) and (lRes.Value = 9000),
    'parameter: offset en waarde');
  Check(ParseVenom(BuildVenomParamRequest(0, VENOM_TYPE_GLOBAL_PARAM, 5), lRes) and
    (lRes.Kind = vkParam) and (lRes.Offset = 5) and (lRes.Value = -1), 'parameter: vraag');

  // begrenzing
  CheckBytes(BuildVenomParamWrite(200, VENOM_TYPE_EFFECT_PARAM, 99999, -4),
    'F0 00 01 05 21 7F 02 0F 7F 7F 00 00 F7', 'begrenzing');

  // handshake en andere berichten
  Check(ParseVenom(BuildVenomHandshake(1, VENOM_CMD_ACK), lRes) and (lRes.Kind = vkAck), 'ACK lezen');
  Check(ParseVenom(BuildVenomHandshake(1, VENOM_CMD_NAK), lRes) and (lRes.Kind = vkNak), 'NAK lezen');
  Check(ParseVenom(BuildVenomHandshake(1, VENOM_CMD_CANCEL), lRes) and (lRes.Kind = vkCancel), 'Cancel lezen');
  Check(ParseVenom(BuildVenomRecall(1, VENOM_TYPE_SINGLE, 4, 15), lRes) and (lRes.Kind = vkRecall)
    and (lRes.Addr2 = 4) and (lRes.Addr3 = 15), 'recall lezen');
  Check(ParseVenom(BuildVenomEditBufferRequest(1, VENOM_BUF_GLOBAL), lRes) and
    (lRes.Kind = vkRequest), 'request lezen');
  Check(ParseVenom(BuildVenomVersionRequest(1), lRes) and (lRes.Kind = vkVersion) and
    (Length(lRes.Data) = 0), 'versie lezen');

  // geen Venom
  Check(not ParseVenom(TBytes.Create($F0, $41, $10, $00, $13, $12, $F7), lRes), 'Roland-bericht');
  Check(not ParseVenom(TBytes.Create($F0, $00, $01, $05, $21, $7F, $02, $09, $F7), lRes), 'te kort');
  Check(not ParseVenom(nil, lRes), 'leeg');
end;

procedure TestNames;
begin
  Check(VenomNameFromData([$53, $6F, $66, $74, $20, $42, $61, $73, $73, $20, $31, $32]) = 'Soft Bass',
    'naam: hoogstens 10 tekens');
  Check(VenomNameFromData([$4C, $65, $61, $64, $20, $20, $00, $41]) = 'Lead', 'naam: tot #0, zonder spaties');
  Check(Hex(VenomNameToData('Bass' + #10)) = '42 61 73 73 3F 20 20 20 20 20', 'naam naar data');
end;

procedure TestParams;
var
  lI: Integer;
  lOk: Boolean;
begin
  lOk := True;
  for lI := 0 to VENOM_SINGLE_SIZE - 1 do
    if VENOM_SINGLE_PARAMS[lI].Offset <> lI then
      lOk := False;
  Check(lOk, 'parametertabel: offsets op volgorde');
  Check(VenomParam(VENOM_SINGLE_NAME).Key = 'PatchName[0]', 'naam op ' + IntToHex(VENOM_SINGLE_NAME, 3));
  Check(VenomParam(VENOM_OFS_ARP).Key = 'ArpPatch.Enable', 'arp-offset');
  Check(VenomParam(VENOM_OFS_REVERB).Key = 'Aux1Reverb.Mode', 'reverb-offset');
  Check(VenomParam(VENOM_OFS_OSC3).Key = 'Oscillator[OSC3].Waveform', 'osc3-offset');
  Check(VenomValueText(VENOM_OFS_LFO1, 3) = 'SAW', 'LFO-golfvorm');
  Check(VenomValueText(VENOM_OFS_LFO1 + 1, 113) = '1/16', 'LFO-tempo');
  Check(VenomValueText(VENOM_OFS_LFO1 + 1, 50) = '50', 'LFO-snelheid');
  Check(VenomValueText(VENOM_OFS_MOD_DEST, 1) = 'CUTOFF', 'bestemming');
  Check(VenomValueText(VENOM_OFS_MOD_DEST, 66) = 'MOD3 AMOUNT', 'bestemming mod-hoeveelheid');
  Check(VenomValueText(VENOM_OFS_MOD_SOURCE, 22) = 'MOD WHEEL', 'bron');
  Check(VenomValueText(VENOM_OFS_CHANSTRIP + 1, 64) = '0', 'pan midden');
  Check(VenomValueText(VENOM_OFS_CHANSTRIP + 1, 70) = '+6', 'pan rechts');
  Check(VenomValueText(VENOM_OFS_FILTER, 7) = '7', 'filtertype buiten de lijst');
  Check(VenomValueText(VENOM_OFS_REVERB, 100) = 'ON', 'aan');
  Check(VenomValueText(VENOM_OFS_ARP + 9, 60) = 'C3', 'noot');
  Check(VenomValueText(VENOM_OFS_ARP + 6, -2) = '-2', 'octaven');
  Check(VenomClampValue(VENOM_OFS_TRANSPOSE + 4, 0) = 2, 'unison voices minimaal 2');
  Check(VenomValueFromByte(VENOM_OFS_ARP + 6, $FE) = -2, 'byte met teken');
  Check(VenomValueToByte(VENOM_OFS_ARP + 6, -2) = $FE, 'teken naar byte');
end;

procedure TestSingle;
var
  lSingle: TVenomSingle;
  lData: TBytes;
  lI: Integer;
begin
  lSingle := TVenomSingle.Create;
  try
    Check(lSingle.Name = 'INIT', 'naam na Init');
    Check(lSingle.Value(VENOM_OFS_CHANSTRIP + 1) = 64, 'pan na Init in het midden');
    lSingle.SetNameFromUser('Soft Bass 1x');
    Check(lSingle.Name = 'Soft Bass', 'naam: 10 tekens, zonder spaties aan het eind');
    lData := lSingle.ToData;
    Check(Length(lData) = VENOM_SINGLE_SIZE, 'dumpgrootte');
    lData[VENOM_OFS_FILTER + 1] := 99;
    lData[VENOM_OFS_ARP + 6] := $FD;
    Check(lSingle.LoadFromData(lData) = VENOM_SINGLE_SIZE, 'dump gelezen');
    Check(lSingle.Value(VENOM_OFS_FILTER + 1) = 99, 'cutoff uit de dump');
    Check(lSingle.Value(VENOM_OFS_ARP + 6) = -3, 'octaven uit de dump');
    lData := lSingle.ToData;
    Check(lData[VENOM_OFS_ARP + 6] = $FD, 'octaven terug naar de dump');
    SetLength(lData, 10);
    for lI := 0 to 9 do
      lData[lI] := 5;
    Check(lSingle.LoadFromData(lData) = 10, 'korte dump');
    Check(lSingle.Value(VENOM_OFS_FILTER + 1) = 99, 'rest blijft staan');
  finally
    lSingle.Free;
  end;
end;

procedure TestSession;
var
  lSession: TFakeSession;
  lData: TBytes;
  lFile: string;
begin
  lSession := TFakeSession.Create;
  try
    lSession.Settings.DeviceId := 127;
    lSession.Online := True;

    // een knop van de gebruiker gaat via de wachtrij; snelle stappen worden samengevoegd
    lSession.Single.SetFromUser(VENOM_OFS_FILTER + 1, 10);
    lSession.Single.SetFromUser(VENOM_OFS_FILTER + 1, 20);
    lSession.Poll(1000);
    Check(Length(lSession.Sent) = 1, 'een bericht voor twee stappen');
    Check(lSession.LastSent = 'F0 00 01 05 21 7F 02 09 00 6A 00 14 F7', 'cutoff verstuurd: ' + lSession.LastSent);
    lSession.Poll(1100);
    Check(Length(lSession.Sent) = 1, 'daarna niets meer');

    // een waarde van het apparaat wordt niet teruggestuurd
    lSession.Receive(BuildVenomParamWrite(127, VENOM_TYPE_SINGLE_PARAM, VENOM_OFS_FILTER + 2, 33));
    lSession.Poll(1200);
    Check(lSession.Single.Value(VENOM_OFS_FILTER + 2) = 33, 'waarde van het apparaat');
    Check(Length(lSession.Sent) = 1, 'waarde van het apparaat niet teruggestuurd');
    Check(lSession.Answered, 'Venom heeft geantwoord');

    // edit buffer opvragen en ontvangen; de sessie stuurt ACK
    lSession.RequestSingle;
    Check(lSession.LastSent = 'F0 00 01 05 21 7F 01 00 01 00 F7', 'edit buffer opvragen');
    Check(lSession.Waiting, 'wacht op de edit buffer');
    lData := lSession.Single.ToData;
    lData[VENOM_OFS_FILTER] := 4;
    lSession.Receive(BuildVenomDumpWrite(127, VENOM_TYPE_EDIT_BUFFER, VENOM_BUF_SINGLE, 0, lData));
    Check(lSession.Single.Value(VENOM_OFS_FILTER) = 4, 'edit buffer gelezen');
    Check(lSession.LastSent = 'F0 00 01 05 21 7F 7F F7', 'ACK na de dump');
    Check(not lSession.Waiting, 'klaar met wachten');

    // een dump met een verkeerde checksum: NAK, niets veranderd
    lData := BuildVenomDumpWrite(127, VENOM_TYPE_EDIT_BUFFER, VENOM_BUF_SINGLE, 0, lSession.Single.ToData);
    lData[12] := lData[12] xor 1;
    lSession.Receive(lData);
    Check(lSession.LastSent = 'F0 00 01 05 21 7F 7E F7', 'NAK bij een verkeerde checksum');

    // sturen en ACK
    Check(lSession.SendSingle, 'Single sturen');
    Check(Copy(lSession.LastSent, 1, 29) = 'F0 00 01 05 21 7F 02 00 01 00', 'dump naar de edit buffer');
    lSession.Receive(BuildVenomHandshake(127, VENOM_CMD_ACK));
    Check(lSession.Status = 'Sent to the Venom', 'status na ACK: ' + lSession.Status);

    // recall: na de ACK wordt de edit buffer opgevraagd
    lSession.Recall(4, 15);
    Check(lSession.LastSent = 'F0 00 01 05 21 7F 05 01 04 0F F7', 'recall');
    lSession.Receive(BuildVenomHandshake(127, VENOM_CMD_ACK));
    Check(lSession.LastSent = 'F0 00 01 05 21 7F 01 00 01 00 F7', 'na recall de edit buffer opvragen');

    // recall zonder ACK: na een tijdje toch opvragen
    lSession.Cancel;
    lSession.Poll(5000);
    lSession.Recall(1, 0);
    lSession.Poll(5500);
    Check(lSession.LastSent = 'F0 00 01 05 21 7F 05 01 01 00 F7', 'nog wachten op ACK');
    lSession.Poll(6000);
    Check(lSession.LastSent = 'F0 00 01 05 21 7F 01 00 01 00 F7', 'zonder ACK toch opvragen');
    lSession.Poll(9100);
    Check(not lSession.Waiting and (lSession.Status = 'No answer from the Venom'), 'geen antwoord');

    // store met NAK
    lSession.Store(2, 40);
    Check(lSession.LastSent = 'F0 00 01 05 21 7F 06 01 02 28 F7', 'store');
    lSession.Receive(BuildVenomHandshake(127, VENOM_CMD_NAK));
    Check(Pos('failed', lSession.Status) > 0, 'store mislukt');

    // bewaren en weer openen
    lFile := ExtractFilePath(ParamStr(0)) + 'test-single.syx';
    lSession.Single.SetNameFromUser('FILE TEST');
    lSession.Single.SetFromUser(VENOM_OFS_DELAY + 6, 77);
    lSession.SaveSingle(lFile);
    lSession.Single.Init;
    Check(lSession.LoadSingle(lFile), 'syx geopend');
    Check((lSession.Single.Name = 'FILE TEST') and (lSession.Single.Value(VENOM_OFS_DELAY + 6) = 77),
      'syx: naam en waarde');
    DeleteFile(lFile);

    // zonder verbinding wordt niets verstuurd
    lSession.Online := False;
    SetLength(lSession.Sent, 0);
    lSession.Single.SetFromUser(VENOM_OFS_FILTER + 1, 50);
    lSession.Poll(20000);
    Check(not lSession.SendSingle and (Length(lSession.Sent) = 0), 'offline niets versturen');
  finally
    lSession.Free;
  end;
end;

begin
  TestManualExamples;
  TestParams;
  TestSingle;
  TestSession;
  TestPacking;
  TestParse;
  TestNames;
  WriteLn(Passed, ' geslaagd, ', Failed, ' mislukt');
  if Failed > 0 then
    Halt(1);
end.
