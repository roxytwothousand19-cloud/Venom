unit uVenomPatch;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ Een Single-programma van de Venom: de 198 waarden uit uVenomParams. Een waarde van het apparaat
  komt binnen via SetFromDevice (niet terugsturen), een waarde van de gebruiker via SetFromUser
  (meldt OnUserChange, zodat de sessie hem kan versturen). Geen UI en geen MIDI. }

interface

uses
{$IFDEF FPC}
  SysUtils,
{$ELSE}
  System.SysUtils,
{$ENDIF}
  uVenomSysEx, uVenomParams;

type
  { De gebruiker heeft de waarde op AOffset veranderd. }
  TVenomValueEvent = procedure(Sender: TObject; AOffset, AValue: Integer) of object;

  TVenomSingle = class
  private
    FValues: array[0..VENOM_SINGLE_SIZE - 1] of Integer;
    FRevision: Integer;
    FOnUserChange: TVenomValueEvent;
    function GetName: string;
    procedure Store(AOffset, AValue: Integer);
  public
    constructor Create;
    { Zet alle waarden op hun beginstand (midden voor bipolaire waarden) en de naam op 'INIT'. }
    procedure Init;
    { De waarde op AOffset; 0 buiten het bereik. }
    function Value(AOffset: Integer): Integer;
    { Een waarde van het apparaat: opslaan zonder OnUserChange. }
    procedure SetFromDevice(AOffset, AValue: Integer);
    { Een waarde van de gebruiker: opslaan en, als hij veranderd is, OnUserChange melden. }
    procedure SetFromUser(AOffset, AValue: Integer);
    { Zet de naam (VENOM_NAME_LEN tekens, aangevuld met spaties) als wijziging van de gebruiker. }
    procedure SetNameFromUser(const AName: string);
    { Leest uitgepakte dumpdata (8 bits per waarde, op volgorde van de offsets). Kortere data
      zet alleen wat er is; langere data wordt afgekapt. Geeft het aantal gelezen waarden. }
    function LoadFromData(const AData: TBytes): Integer;
    { De waarden als dumpdata (VENOM_SINGLE_SIZE bytes). }
    function ToData: TBytes;
    { De naam zonder spaties aan het eind. }
    property Name: string read GetName;
    { Telt op bij elke verandering; de UI vergelijkt en tekent dan opnieuw. }
    property Revision: Integer read FRevision;
    property OnUserChange: TVenomValueEvent read FOnUserChange write FOnUserChange;
  end;

implementation

constructor TVenomSingle.Create;
begin
  inherited Create;
  Init;
end;

procedure TVenomSingle.Init;
var
  lI: Integer;
  lParam: TVenomParam;
  lName: TBytes;
begin
  for lI := 0 to VENOM_SINGLE_SIZE - 1 do
  begin
    lParam := VenomParam(lI);
    if lParam.Center <> 0 then
      FValues[lI] := lParam.Center
    else if lParam.Min > 0 then
      FValues[lI] := lParam.Min
    else
      FValues[lI] := 0;
  end;
  lName := VenomNameToData('INIT');
  for lI := 0 to VENOM_NAME_LEN - 1 do
    FValues[VENOM_SINGLE_NAME + lI] := lName[lI];
  Inc(FRevision);
end;

function TVenomSingle.Value(AOffset: Integer): Integer;
begin
  if (AOffset < 0) or (AOffset >= VENOM_SINGLE_SIZE) then
    Result := 0
  else
    Result := FValues[AOffset];
end;

procedure TVenomSingle.Store(AOffset, AValue: Integer);
begin
  FValues[AOffset] := VenomClampValue(AOffset, AValue);
  Inc(FRevision);
end;

procedure TVenomSingle.SetFromDevice(AOffset, AValue: Integer);
begin
  if (AOffset < 0) or (AOffset >= VENOM_SINGLE_SIZE) then
    Exit;
  Store(AOffset, AValue);
end;

procedure TVenomSingle.SetFromUser(AOffset, AValue: Integer);
begin
  if (AOffset < 0) or (AOffset >= VENOM_SINGLE_SIZE) then
    Exit;
  AValue := VenomClampValue(AOffset, AValue);
  if FValues[AOffset] = AValue then
    Exit;
  Store(AOffset, AValue);
  if Assigned(FOnUserChange) then
    FOnUserChange(Self, AOffset, AValue);
end;

procedure TVenomSingle.SetNameFromUser(const AName: string);
var
  lData: TBytes;
  lI: Integer;
begin
  lData := VenomNameToData(AName);
  for lI := 0 to VENOM_NAME_LEN - 1 do
    SetFromUser(VENOM_SINGLE_NAME + lI, lData[lI]);
end;

function TVenomSingle.LoadFromData(const AData: TBytes): Integer;
var
  lI: Integer;
begin
  Result := Length(AData);
  if Result > VENOM_SINGLE_SIZE then
    Result := VENOM_SINGLE_SIZE;
  for lI := 0 to Result - 1 do
    FValues[lI] := VenomClampValue(lI, VenomValueFromByte(lI, AData[lI]));
  Inc(FRevision);
end;

function TVenomSingle.ToData: TBytes;
var
  lI: Integer;
begin
  Result := nil;
  SetLength(Result, VENOM_SINGLE_SIZE);
  for lI := 0 to VENOM_SINGLE_SIZE - 1 do
    Result[lI] := VenomValueToByte(lI, FValues[lI]);
end;

function TVenomSingle.GetName: string;
var
  lData: TBytes;
  lI: Integer;
begin
  lData := nil;
  SetLength(lData, VENOM_NAME_LEN);
  for lI := 0 to VENOM_NAME_LEN - 1 do
    lData[lI] := Byte(FValues[VENOM_SINGLE_NAME + lI]);
  Result := VenomNameFromData(lData);
end;

end.
