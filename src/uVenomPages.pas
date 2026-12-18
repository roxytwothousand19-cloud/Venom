unit uVenomPages;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ De pagina's met de parameters van de Single: VOICE, FILTER, MOD, FX en AUX. Elke pagina is
  alleen de indeling van de panelen; de besturingen maakt TVenomPage. }

interface

uses
{$IFDEF FPC}
  Classes, SysUtils, uGfxLcl,
{$ELSE}
  System.Classes, System.SysUtils, System.UITypes,
{$ENDIF}
  uStylePage, uVenomParams, uVenomSession, uVenomPage;

type
  { Oscillatoren, menging, stem en glide. }
  TVenomVoicePage = class(TVenomPage)
  public
    procedure Setup(ASession: TVenomSession); override;
  end;

  { Filter, de drie envelopes en de drie LFO's. }
  TVenomFilterPage = class(TVenomPage)
  public
    procedure Setup(ASession: TVenomSession); override;
  end;

  { De modulatiematrix: 16 routes met bron, bestemming en hoeveelheid. }
  TVenomModPage = class(TVenomPage)
  public
    procedure Setup(ASession: TVenomSession); override;
  end;

  { Kanaal, EQ en de insert-effecten. }
  TVenomFxPage = class(TVenomPage)
  public
    procedure Setup(ASession: TVenomSession); override;
  end;

  { Reverb, delay, master-EQ en arpeggiator. }
  TVenomAuxPage = class(TVenomPage)
  public
    procedure Setup(ASession: TVenomSession); override;
  end;

implementation

const
  cGap = 8;

function RowTop(ARow: Integer): Single;
begin
  Result := cGap + ARow * VENOM_ROW_PITCH;
end;

procedure TVenomVoicePage.Setup(ASession: TVenomSession);
var
  lX: Single;
  lI: Integer;
begin
  inherited Setup(ASession);
  lX := cGap;
  for lI := 0 to 2 do
  begin
    if lI < 2 then
      lX := lX + AddParamPanel(lX, RowTop(0), 'OSCILLATOR ' + IntToStr(lI + 1),
        [VENOM_OFS_OSC1 + lI * 3, VENOM_OFS_OSC1 + lI * 3 + 1, VENOM_OFS_OSC1 + lI * 3 + 2,
         VENOM_OFS_PREMIX + lI]) + cGap
    else
      lX := lX + AddParamPanel(lX, RowTop(0), 'OSCILLATOR 3',
        [VENOM_OFS_OSC3, VENOM_OFS_OSC3 + 1, VENOM_OFS_OSC3 + 2, VENOM_OFS_PREMIX + 2]) + cGap;
  end;

  lX := cGap;
  lX := lX + AddParamPanel(lX, RowTop(1), 'OSCILLATOR MISC', OffsetRange(VENOM_OFS_OSCMISC, 7)) + cGap;
  AddParamPanel(lX, RowTop(1), 'MIXER', [VENOM_OFS_BOOST, VENOM_OFS_PREMIX + 3, VENOM_OFS_PREMIX + 4]);

  lX := cGap;
  lX := lX + AddParamPanel(lX, RowTop(2), 'VOICE',
    [VENOM_OFS_TRANSPOSE + 3, VENOM_OFS_TRANSPOSE + 2, VENOM_OFS_TRANSPOSE + 4,
     VENOM_OFS_TRANSPOSE + 5, VENOM_OFS_TRANSPOSE, VENOM_OFS_TRANSPOSE + 1]) + cGap;
  AddParamPanel(lX, RowTop(2), 'GLIDE', [0, 1]);

  AddText(cGap, RowTop(3) + 4, 900, 16,
    'WAVE follows the numbering of the current sound bank. VOICE MODE, GLIDE MODE and OSC FLAGS are shown as numbers:', 8);
  AddText(cGap, RowTop(3) + 22, 900, 16,
    'the manual does not name their values.', 8);
end;

procedure TVenomFilterPage.Setup(ASession: TVenomSession);
var
  lI: Integer;
  lX: Single;
begin
  inherited Setup(ASession);
  AddParamPanel(cGap, RowTop(0), 'FILTER', OffsetRange(VENOM_OFS_FILTER, 4));
  for lI := 0 to 2 do
  begin
    lX := cGap + AddParamPanel(cGap, RowTop(lI + 1), 'ENVELOPE ' + IntToStr(lI + 1),
      OffsetRange(VENOM_OFS_ENV1 + lI * 5, 5)) + cGap;
    AddParamPanel(lX, RowTop(lI + 1), 'LFO ' + IntToStr(lI + 1), OffsetRange(VENOM_OFS_LFO1 + lI * 5, 5));
  end;
end;

procedure TVenomModPage.Setup(ASession: TVenomSession);
var
  lI: Integer;
  lTop: Single;
begin
  inherited Setup(ASession);
  AddPanel(cGap, cGap, VENOM_PAGE_WIDTH - 2 * cGap, VENOM_PAGE_HEIGHT - 2 * cGap, 'MODULATION MATRIX');
  for lI := 0 to 15 do
  begin
    lTop := 36 + lI * 29;
    AddText(22, lTop + 4, 60, 16, 'MOD ' + IntToStr(lI + 1), 9, TTextAlign.Leading, True);
    AddParamStepper(84, lTop, 270, 64, VENOM_OFS_MOD_SOURCE + lI);
    AddParamStepper(366, lTop, 300, 50, VENOM_OFS_MOD_DEST + lI);
    AddParamStepper(678, lTop, 222, 70, VENOM_OFS_MOD_AMOUNT + lI);
  end;
end;

procedure TVenomFxPage.Setup(ASession: TVenomSession);
var
  lX: Single;
begin
  inherited Setup(ASession);
  lX := cGap + AddParamPanel(cGap, RowTop(0), 'CHANNEL', OffsetRange(VENOM_OFS_CHANSTRIP, 6)) + cGap;
  AddParamPanel(lX, RowTop(0), 'EQ', OffsetRange(VENOM_OFS_HILOEQ, 4));
  lX := cGap + AddParamPanel(cGap, RowTop(1), 'TREMOLO', OffsetRange(VENOM_OFS_TREMOLO, 4)) + cGap;
  AddParamPanel(lX, RowTop(1), 'AUTO WAH', OffsetRange(VENOM_OFS_AUTOWAH, 4));
  lX := cGap + AddParamPanel(cGap, RowTop(2), 'COMPRESSOR', OffsetRange(VENOM_OFS_COMPRESSOR, 5)) + cGap;
  AddParamPanel(lX, RowTop(2), 'DISTORTION', OffsetRange(VENOM_OFS_DISTORTION, 5));
  lX := cGap + AddParamPanel(cGap, RowTop(3), 'BAND PASS', OffsetRange(VENOM_OFS_BANDPASS, 3)) + cGap;
  lX := lX + AddParamPanel(lX, RowTop(3), 'REDUCER', OffsetRange(VENOM_OFS_REDUCER, 2)) + cGap;
  AddText(lX + 8, RowTop(3) + 30, 900 - lX, 16, 'INSERT FX on CHANNEL chooses which', 8);
  AddText(lX + 8, RowTop(3) + 48, 900 - lX, 16, 'insert effect is active.', 8);
end;

procedure TVenomAuxPage.Setup(ASession: TVenomSession);
begin
  inherited Setup(ASession);
  AddParamPanel(cGap, RowTop(0), 'AUX 1 REVERB', OffsetRange(VENOM_OFS_REVERB, 12));
  AddParamPanel(cGap, RowTop(1), 'AUX 2 DELAY', OffsetRange(VENOM_OFS_DELAY, 11));
  AddParamPanel(cGap, RowTop(2), 'PROGRAM LEVEL AND MASTER EQ', OffsetRange(VENOM_OFS_PROG_VOLUME, 7));
  AddParamPanel(cGap, RowTop(3), 'ARPEGGIATOR', OffsetRange(VENOM_OFS_ARP, 10));
end;

end.
