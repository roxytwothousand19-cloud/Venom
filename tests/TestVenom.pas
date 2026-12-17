program TestVenom;

{$MODE Delphi}
{$APPTYPE CONSOLE}

{ Controleert de Venom-SysEx zonder apparaat, met de voorbeelden uit de handleiding (Appendix B). }

uses
  SysUtils, uVenomSysEx;

var
  Passed: Integer = 0;
  Failed: Integer = 0;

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

begin
  TestManualExamples;
  TestPacking;
  TestParse;
  TestNames;
  WriteLn(Passed, ' geslaagd, ', Failed, ' mislukt');
  if Failed > 0 then
    Halt(1);
end.
