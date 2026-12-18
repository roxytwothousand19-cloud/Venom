unit uVenomFrame;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ Het hele scherm van de editor: kop met titel, display en tabbladen, de pagina's en het MIDI-paneel.
  Los van het venster, zodat een ander programma het kan inbouwen. De host roept Tick aan (elke
  10-20 ms).

  Het MIDI-paneel werkt zoals dat van de VSR-recorder: het zweeft midden boven de pagina's, opent
  bij het opstarten vanzelf als de Venom nog niet te bedienen is, en een klik op een regel lost het
  op (poortregel: volgende poort; de andere: een verse test). }

interface

uses
{$IFDEF FPC}
  Classes, SysUtils, uGfxLcl,
{$ELSE}
  System.Classes, System.SysUtils, System.UITypes, FMX.Types,
{$ENDIF}
  uTheme, uStylePage, uRolandMidiView, uRolandMidiCheck, uStyleLcd, uToolButton, uStylePlatform, uVenomSession, uVenomPage,
  uVenomPages, uVenomPagePatch, uVenomPageMidi;

const
  VENOM_PAGE_COUNT = 7;
  VENOM_WIDTH = VENOM_PAGE_WIDTH;
  VENOM_HEIGHT = VENOM_PAGE_HEIGHT + 62;

type
  TVenomFrame = class(TStylePage)
  private
    FSession: TVenomSession;
    FLcd: TStyleLcd;
    FPages: array[0..VENOM_PAGE_COUNT - 1] of TVenomPage;
    FTabs: array[0..VENOM_PAGE_COUNT - 1] of TToolButton;
    FMidi: TVenomMidiPage;
    FChecks: TRolandMidiView;
    FStartMs: Int64;
    FChecksAutoShown: Boolean;
    FAutoShowChecks: Boolean;
    FRevision: Integer;
    FSingleRevision: Integer;
    FActive: Integer;
    procedure TabClick(Sender: TObject);
    procedure ChecksShow(Sender: TObject);
    procedure ChecksClose(Sender: TObject);
    procedure ChecksClick(Sender: TObject; AIndex: Integer);
    procedure UpdateChecks(ANow: Int64);
    procedure ShowStatus;
  public
    procedure Setup(ASession: TVenomSession);
    procedure ShowPage(AIndex: Integer);
    procedure Tick;
    { Toont het MIDI-paneel. }
    procedure ShowChecks;
    { Aantal schermen voor de snap-modus: de pagina's en het MIDI-paneel. }
    function SnapCount: Integer;
    { Toont scherm AIndex (0 .. SnapCount - 1) voor de snap-modus. }
    procedure ShowSnap(AIndex: Integer);
    { False: het MIDI-paneel niet vanzelf openen (bijvoorbeeld bij -snap). Standaard True. }
    property AutoShowChecks: Boolean read FAutoShowChecks write FAutoShowChecks;
  end;

implementation

const
  cTabNames: array[0..VENOM_PAGE_COUNT - 1] of string = ('VOICE', 'FILTER', 'MOD', 'FX', 'AUX',
    'PATCH', 'MIDI');

procedure TVenomFrame.Setup(ASession: TVenomSession);
var
  lI: Integer;
begin
  FSession := ASession;
  BackColor := clBackground;
  AddText(14, 10, 110, 24, 'Venom', 15, TTextAlign.Leading, True);
  AddText(14, 36, 110, 18, 'editor', 9);
  FLcd := TStyleLcd.Create(Self);
  AddControl(FLcd, 112, 10, 250, 44);
  for lI := 0 to VENOM_PAGE_COUNT - 1 do
  begin
    FTabs[lI] := AddButton(372 + lI * 78, 16, 74, 32, cTabNames[lI], TabClick);
    FTabs[lI].Tag := lI;
  end;

  FPages[0] := TVenomVoicePage.Create(Self);
  FPages[1] := TVenomFilterPage.Create(Self);
  FPages[2] := TVenomModPage.Create(Self);
  FPages[3] := TVenomFxPage.Create(Self);
  FPages[4] := TVenomAuxPage.Create(Self);
  FPages[5] := TVenomPatchPage.Create(Self);
  FMidi := TVenomMidiPage.Create(Self);
  FPages[6] := FMidi;
  FMidi.OnShowChecks := ChecksShow;
  for lI := 0 to VENOM_PAGE_COUNT - 1 do
  begin
    FPages[lI].Visible := False;
    AddControl(FPages[lI], 0, 62, VENOM_PAGE_WIDTH, VENOM_PAGE_HEIGHT);
    FPages[lI].Setup(FSession);
  end;

  // het MIDI-paneel, midden boven de pagina's (als laatste gemaakt, dus bovenop)
  FChecks := TRolandMidiView.Create(Self);
  FChecks.Parent := Self;
  FChecks.Title := 'MIDI SETUP';
  FChecks.OkText := 'ALL SETTINGS OK - YOU CAN CLOSE THIS SCREEN';
  FChecks.NotOkText := 'THE VENOM CANNOT BE CONTROLLED YET';
  FChecks.OnCheckClick := ChecksClick;
  FChecks.OnClose := ChecksClose;
  FChecks.Visible := False;

  FAutoShowChecks := True;
  FStartMs := NowMs;
  FRevision := -1;
  FSingleRevision := -1;
  FActive := -1;
  ShowPage(0);                                // VOICE; het MIDI-paneel komt erover als dat nodig is
  ShowStatus;
end;

procedure TVenomFrame.ShowPage(AIndex: Integer);
var
  lI: Integer;
begin
  FActive := AIndex;
  for lI := 0 to VENOM_PAGE_COUNT - 1 do
  begin
    FPages[lI].Visible := lI = AIndex;
    FTabs[lI].Selected := lI = AIndex;
  end;
  FPages[AIndex].SessionChanged;
end;

procedure TVenomFrame.TabClick(Sender: TObject);
begin
  ShowPage(TToolButton(Sender).Tag);
end;

function TVenomFrame.SnapCount: Integer;
begin
  Result := VENOM_PAGE_COUNT + 1;
end;

procedure TVenomFrame.ShowSnap(AIndex: Integer);
begin
  FChecks.Visible := False;
  if AIndex < VENOM_PAGE_COUNT then
    ShowPage(AIndex)
  else
  begin
    ShowPage(0);
    ShowChecks;
  end;
end;

procedure TVenomFrame.ShowChecks;
const
  cWidth = 370;                               // de breedte van het VSR-tabblad
var
  lHeight: Single;
begin
  UpdateChecks(NowMs);
  lHeight := 66 + 62 * Length(FChecks.Checks); // kop, regels en eindmelding (zie uRolandMidiView)
  PlaceControl(FChecks, (VENOM_WIDTH - cWidth) / 2, 62 + (VENOM_PAGE_HEIGHT - lHeight) / 2,
    cWidth, lHeight);
  FChecks.Visible := True;
  FChecks.BringToFront;
  FSession.Watch.AskSoon(NowMs);              // meteen een verse controle
end;

procedure TVenomFrame.ChecksShow(Sender: TObject);
begin
  ShowChecks;
end;

procedure TVenomFrame.ChecksClose(Sender: TObject);
begin
  FChecks.Visible := False;
end;

{ Poortregel: de volgende poort; de andere: een verse test. }
procedure TVenomFrame.ChecksClick(Sender: TObject; AIndex: Integer);
begin
  if AIndex = 0 then
    FSession.Watch.CyclePort(NowMs)
  else
    FSession.Watch.RunTest(NowMs);
  UpdateChecks(NowMs);
end;

procedure TVenomFrame.UpdateChecks(ANow: Int64);
begin
  FChecks.SetChecks(VenomMidiChecks(FSession, ANow));
end;

procedure TVenomFrame.ShowStatus;
var
  lLine: string;
begin
  if FSession.Connected and FSession.Answered then
    lLine := 'CONNECTED'
  else if FSession.Connected then
    lLine := 'PORTS OPEN'
  else
    lLine := 'NOT CONNECTED';
  FLcd.SetLines(lLine + '  ' + FSession.Single.Name, FSession.Status);
end;

procedure TVenomFrame.Tick;
var
  lNow: Int64;
begin
  lNow := NowMs;
  FSession.Poll(lNow);
  // de verbinding alleen bewaken zolang het paneel open is, of in de eerste seconden
  FSession.Watch.Tick(lNow, FChecks.Visible or (FAutoShowChecks and not FChecksAutoShown));
  if FChecks.Visible then
    UpdateChecks(lNow);
  if FAutoShowChecks and not FChecksAutoShown and (lNow - FStartMs >= 1500) then
  begin
    FChecksAutoShown := True;
    UpdateChecks(lNow);
    if not MidiChecksAllOk(FChecks.Checks) then
      ShowChecks;
  end;
  FMidi.Tick;
  if (FRevision <> FSession.Revision) or (FSingleRevision <> FSession.Single.Revision) then
  begin
    FRevision := FSession.Revision;
    FSingleRevision := FSession.Single.Revision;
    ShowStatus;
    FPages[FActive].SessionChanged;
  end;
end;

end.
