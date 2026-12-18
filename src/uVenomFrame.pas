unit uVenomFrame;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ Het hele scherm van de editor: kop met titel, display en tabbladen, en de pagina's. Los van het
  venster, zodat een ander programma het kan inbouwen. De host roept Tick aan (elke 10-20 ms). }

interface

uses
{$IFDEF FPC}
  Classes, SysUtils, uGfxLcl,
{$ELSE}
  System.Classes, System.SysUtils, System.UITypes, FMX.Types,
{$ENDIF}
  uTheme, uStylePage, uStyleLcd, uToolButton, uStylePlatform, uVenomSession, uVenomPage,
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
    FRevision: Integer;
    FSingleRevision: Integer;
    FActive: Integer;
    procedure TabClick(Sender: TObject);
    procedure MidiClose(Sender: TObject);
    procedure ShowStatus;
  public
    procedure Setup(ASession: TVenomSession);
    procedure ShowPage(AIndex: Integer);
    procedure Tick;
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
  FMidi.OnClose := MidiClose;
  for lI := 0 to VENOM_PAGE_COUNT - 1 do
  begin
    FPages[lI].Visible := False;
    AddControl(FPages[lI], 0, 62, VENOM_PAGE_WIDTH, VENOM_PAGE_HEIGHT);
    FPages[lI].Setup(FSession);
  end;

  FRevision := -1;
  FSingleRevision := -1;
  FActive := -1;
  ShowPage(VENOM_PAGE_COUNT - 1);             // begin bij MIDI: eerst verbinden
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

procedure TVenomFrame.MidiClose(Sender: TObject);
begin
  ShowPage(0);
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
begin
  FSession.Poll(NowMs);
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
