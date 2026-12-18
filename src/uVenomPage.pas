unit uVenomPage;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ De basis van de pagina's van de Venom-editor. Een pagina zet panelen met parameters neer;
  elke parameter wordt een knop (getallen) of een stepper (keuzes, aan/uit, tempo, noten) die met
  de Single van de sessie verbonden is. }

interface

uses
{$IFDEF FPC}
  Classes, SysUtils,
{$ELSE}
  System.Classes, System.SysUtils,
{$ENDIF}
  uStylePage, uStyleKnob, uStyleStepper, uVenomParams, uVenomSession;

const
  VENOM_PAGE_WIDTH = 920;
  VENOM_PAGE_HEIGHT = 530;
  VENOM_PANEL_HEIGHT = 122;        // een paneel met een rij knoppen
  VENOM_ROW_PITCH = 130;           // van paneel tot paneel onder elkaar

type
  TIntArray = array of Integer;

  TVenomParamControl = record
    Offset: Integer;
    Knob: TStyleKnob;
    Stepper: TStyleStepper;
  end;

  TVenomPage = class(TStylePage)
  private
    FSession: TVenomSession;
    FControls: array of TVenomParamControl;
    FShown: Integer;
    procedure ControlChange(Sender: TObject);
    procedure AddControlRecord(AOffset: Integer; AKnob: TStyleKnob; AStepper: TStyleStepper);
  protected
    { Zet de waarden van alle parameterbesturingen uit de Single, zonder iets te versturen. }
    procedure ShowValues; virtual;
  public
    { Zet de besturingen neer; ASession blijft van de aanroeper. }
    procedure Setup(ASession: TVenomSession); virtual;
    { De Single of de status is veranderd. }
    procedure SessionChanged; virtual;
    { Een knop voor de parameter op AOffset. }
    function AddParamKnob(ALeft, ATop: Single; AOffset: Integer): TStyleKnob;
    { Een stepper voor de parameter op AOffset; ATitle leeg = het opschrift van de parameter. }
    function AddParamStepper(ALeft, ATop, AWidth, ATitleWidth: Single; AOffset: Integer;
      const ATitle: string = ''): TStyleStepper;
    { Een paneel met de parameters AOffsets: eerst de steppers in kolommen van drie, dan de
      knoppen in een rij. Geeft de breedte van het paneel. }
    function AddParamPanel(ALeft, ATop: Single; const ATitle: string;
      const AOffsets: array of Integer): Single;
    property Session: TVenomSession read FSession;
  end;

{ ACount opeenvolgende offsets vanaf AFirst. }
function OffsetRange(AFirst, ACount: Integer): TIntArray;
{ Twee lijsten achter elkaar. }
function JoinOffsets(const AFirst, ASecond: array of Integer): TIntArray;

implementation

const
  cKnobWidth = 66;
  cKnobHeight = 92;
  cKnobPitch = 70;
  cStepperWidth = 168;
  cStepperPitch = 176;
  cStepperTitle = 74;
  cMargin = 8;

function OffsetRange(AFirst, ACount: Integer): TIntArray;
var
  lI: Integer;
begin
  Result := nil;
  SetLength(Result, ACount);
  for lI := 0 to ACount - 1 do
    Result[lI] := AFirst + lI;
end;

function JoinOffsets(const AFirst, ASecond: array of Integer): TIntArray;
var
  lI: Integer;
begin
  Result := nil;
  SetLength(Result, Length(AFirst) + Length(ASecond));
  for lI := 0 to High(AFirst) do
    Result[lI] := AFirst[lI];
  for lI := 0 to High(ASecond) do
    Result[Length(AFirst) + lI] := ASecond[lI];
end;

function IsKnob(AOffset: Integer): Boolean;
begin
  Result := VenomParam(AOffset).Kind = pkNumber;
end;

procedure TVenomPage.Setup(ASession: TVenomSession);
begin
  FSession := ASession;
  FShown := -1;
end;

procedure TVenomPage.SessionChanged;
begin
  if FShown <> FSession.Single.Revision then
  begin
    FShown := FSession.Single.Revision;
    ShowValues;
  end;
end;

procedure TVenomPage.AddControlRecord(AOffset: Integer; AKnob: TStyleKnob; AStepper: TStyleStepper);
var
  lIndex: Integer;
begin
  lIndex := Length(FControls);
  SetLength(FControls, lIndex + 1);
  FControls[lIndex].Offset := AOffset;
  FControls[lIndex].Knob := AKnob;
  FControls[lIndex].Stepper := AStepper;
  if AKnob <> nil then
    AKnob.Tag := lIndex
  else
    AStepper.Tag := lIndex;
end;

function TVenomPage.AddParamKnob(ALeft, ATop: Single; AOffset: Integer): TStyleKnob;
var
  lParam: TVenomParam;
begin
  lParam := VenomParam(AOffset);
  Result := AddKnob(ALeft, ATop, cKnobWidth, cKnobHeight, lParam.Caption, lParam.Min - lParam.Center,
    lParam.Max - lParam.Center, 0, ControlChange);
  Result.ShowPlus := (lParam.Center <> 0) or (lParam.Min < 0);
  AddControlRecord(AOffset, Result, nil);
end;

function TVenomPage.AddParamStepper(ALeft, ATop, AWidth, ATitleWidth: Single; AOffset: Integer;
  const ATitle: string): TStyleStepper;
var
  lParam: TVenomParam;
  lTitle: string;
  lValue: Integer;
begin
  lParam := VenomParam(AOffset);
  lTitle := ATitle;
  if lTitle = '' then
    lTitle := lParam.Caption;
  Result := AddStepper(ALeft, ATop, AWidth, 24, lTitle, ATitleWidth, ControlChange);
  if lParam.Kind = pkOnOff then
  begin
    Result.Items.Add('OFF');
    Result.Items.Add('ON');
  end
  else
    for lValue := lParam.Min to lParam.Max do
      Result.Items.Add(VenomValueText(AOffset, lValue));
  AddControlRecord(AOffset, nil, Result);
end;

function TVenomPage.AddParamPanel(ALeft, ATop: Single; const ATitle: string;
  const AOffsets: array of Integer): Single;
var
  lI, lSteppers, lKnobs: Integer;
  lKnobLeft: Single;
begin
  lSteppers := 0;
  for lI := 0 to High(AOffsets) do
    if not IsKnob(AOffsets[lI]) then
      Inc(lSteppers);
  lKnobs := Length(AOffsets) - lSteppers;
  lKnobLeft := ALeft + cMargin + ((lSteppers + 2) div 3) * cStepperPitch;
  Result := lKnobLeft - ALeft + lKnobs * cKnobPitch + cMargin;
  AddPanel(ALeft, ATop, Result, VENOM_PANEL_HEIGHT, ATitle);

  lSteppers := 0;
  lKnobs := 0;
  for lI := 0 to High(AOffsets) do
    if IsKnob(AOffsets[lI]) then
    begin
      AddParamKnob(lKnobLeft + lKnobs * cKnobPitch, ATop + 24, AOffsets[lI]);
      Inc(lKnobs);
    end
    else
    begin
      AddParamStepper(ALeft + cMargin + (lSteppers div 3) * cStepperPitch,
        ATop + 28 + (lSteppers mod 3) * 30, cStepperWidth, cStepperTitle, AOffsets[lI]);
      Inc(lSteppers);
    end;
end;

procedure TVenomPage.ShowValues;
var
  lI, lValue: Integer;
  lParam: TVenomParam;
begin
  for lI := 0 to High(FControls) do
  begin
    lParam := VenomParam(FControls[lI].Offset);
    lValue := FSession.Single.Value(FControls[lI].Offset);
    if FControls[lI].Knob <> nil then
      FControls[lI].Knob.SetValueSilent(lValue - lParam.Center)
    else if lParam.Kind = pkOnOff then
      FControls[lI].Stepper.SetIndexSilent(Ord(lValue >= 64))
    else
      FControls[lI].Stepper.SetIndexSilent(lValue - lParam.Min);
  end;
end;

procedure TVenomPage.ControlChange(Sender: TObject);
var
  lControl: TVenomParamControl;
  lParam: TVenomParam;
  lValue: Integer;
begin
  lControl := FControls[TComponent(Sender).Tag];
  lParam := VenomParam(lControl.Offset);
  if lControl.Knob <> nil then
    lValue := lControl.Knob.Value + lParam.Center
  else if lParam.Kind = pkOnOff then
    lValue := lControl.Stepper.ItemIndex * 127
  else
    lValue := lControl.Stepper.ItemIndex + lParam.Min;
  FSession.Single.SetFromUser(lControl.Offset, lValue);
  FShown := FSession.Single.Revision;       // deze besturing staat al goed
end;

end.
