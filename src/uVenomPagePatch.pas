unit uVenomPagePatch;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ De pagina PATCH: de naam, de edit buffer ophalen en sturen, .syx openen en bewaren, en een
  Single uit het geheugen van de Venom laden of erin opslaan. }

interface

uses
{$IFDEF FPC}
  Classes, SysUtils,
{$ELSE}
  System.Classes, System.SysUtils, System.UITypes,
{$ENDIF}
  uStylePage, uStyleStepper, uStylePlatform, uVenomSysEx, uVenomParams, uVenomSession,
  uVenomPage;

type
  TVenomPatchPage = class(TVenomPage)
  private
    FBank, FProgram: TStyleStepper;
    FStatusText: Integer;
    FVersionText: Integer;
    FFileName: string;
    procedure GetClick(Sender: TObject);
    procedure SendClick(Sender: TObject);
    procedure InitClick(Sender: TObject);
    procedure LoadClick(Sender: TObject);
    procedure SaveClick(Sender: TObject);
    procedure RecallClick(Sender: TObject);
    procedure StoreClick(Sender: TObject);
    function Location: string;
  public
    procedure Setup(ASession: TVenomSession); override;
    procedure SessionChanged; override;
  end;

implementation

procedure TVenomPatchPage.Setup(ASession: TVenomSession);
var
  lI: Integer;
begin
  inherited Setup(ASession);

  AddPanel(8, 8, 904, 122, 'NAME');
  for lI := 0 to VENOM_NAME_LEN - 1 do
    AddParamStepper(22 + lI * 88, 50, 80, 0, VENOM_SINGLE_NAME + lI);
  AddText(22, 90, 880, 16, 'Scroll or click the arrows to change a letter.', 8);

  AddPanel(8, 138, 444, 122, 'SINGLE EDIT BUFFER');
  AddButton(22, 170, 130, 32, 'GET FROM VENOM', GetClick);
  AddButton(160, 170, 130, 32, 'SEND TO VENOM', SendClick);
  AddButton(298, 170, 140, 32, 'INIT', InitClick);
  AddText(22, 214, 420, 16, 'Knobs are sent to the Venom while you turn them.', 8);

  AddPanel(460, 138, 452, 122, 'FILE');
  AddButton(474, 170, 140, 32, 'OPEN .SYX', LoadClick);
  AddButton(622, 170, 140, 32, 'SAVE .SYX', SaveClick);

  AddPanel(8, 268, 904, 122, 'VENOM MEMORY');
  FBank := AddStepper(22, 300, 160, 24, 'BANK', 60, nil);
  for lI := Low(VENOM_BANK_NAMES) to High(VENOM_BANK_NAMES) do
    FBank.Items.Add(VENOM_BANK_NAMES[lI]);
  FProgram := AddStepper(196, 300, 180, 24, 'PROGRAM', 80, nil);
  FProgram.SetNumbers(0, 127);
  AddButton(392, 296, 130, 32, 'RECALL', RecallClick);
  AddButton(530, 296, 130, 32, 'STORE', StoreClick);
  AddText(22, 340, 880, 16, 'RECALL loads the Single and shows it here. STORE saves the edit buffer of the Venom over this Single (after OPEN .SYX, SEND first).', 8);

  AddPanel(8, 398, 904, 124, 'STATUS');
  FStatusText := AddText(22, 428, 880, 18, '', 10);
  FVersionText := AddText(22, 452, 880, 16, '', 8);
  AddText(22, 474, 880, 16, 'Not yet tested with a Venom. See docs\midi-sysex.md for what is uncertain in the manual.', 8);
end;

procedure TVenomPatchPage.SessionChanged;
begin
  inherited SessionChanged;
  SetText(FStatusText, Session.Status);
  if Session.Version <> '' then
    SetText(FVersionText, 'Firmware ' + Session.Version)
  else
    SetText(FVersionText, '');
end;

function TVenomPatchPage.Location: string;
begin
  Result := Format('%s%.3d', [FBank.Text, FProgram.ItemIndex]);
end;

procedure TVenomPatchPage.GetClick(Sender: TObject);
begin
  Session.RequestSingle;
end;

procedure TVenomPatchPage.SendClick(Sender: TObject);
begin
  Session.SendSingle;
end;

procedure TVenomPatchPage.InitClick(Sender: TObject);
begin
  if AskYesNo('Reset all values of the Single in the editor to INIT?') then
    Session.Single.Init;
end;

procedure TVenomPatchPage.LoadClick(Sender: TObject);
begin
  if AskOpenFile('Open Venom Single', 'syx', FFileName) then
    Session.LoadSingle(FFileName);
end;

procedure TVenomPatchPage.SaveClick(Sender: TObject);
begin
  if FFileName = '' then
    FFileName := Session.Single.Name + '.syx';
  if AskSaveFile('Save Venom Single', 'syx', FFileName) then
    Session.SaveSingle(FFileName);
end;

procedure TVenomPatchPage.RecallClick(Sender: TObject);
begin
  Session.Recall(FBank.ItemIndex + 1, FProgram.ItemIndex);
end;

procedure TVenomPatchPage.StoreClick(Sender: TObject);
begin
  if AskYesNo('Overwrite Single ' + Location + ' in the Venom with its edit buffer?') then
    Session.Store(FBank.ItemIndex + 1, FProgram.ItemIndex);
end;

end.
