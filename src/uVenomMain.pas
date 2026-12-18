unit uVenomMain;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ Het venster van de Venom-editor (Lazarus en FMX), in code gemaakt: sessie, instellingen, de
  timer en het frame. De default style met het VSR-880-kleurenschema.

  Voor controle van het uiterlijk (alleen Lazarus):  Venom -snap <map\voorvoegsel> [single.syx]
  schrijft elke pagina als PNG en stopt. }

interface

uses
{$IFDEF FPC}
  Classes, SysUtils, Forms, Controls, Graphics, ExtCtrls, uGfxLcl,
{$ELSE}
  System.Classes, System.SysUtils, System.UITypes, FMX.Types, FMX.Forms, FMX.Graphics,
{$ENDIF}
  uTheme, uStylePlatform, uVenomSettings, uVenomSession, uVenomFrame;

type
  { Het hoofdvenster van de editor. }
  TVenomForm = class(TForm)
  private
    FSession: TVenomSession;
    FFrame: TVenomFrame;
    FTimer: TTimer;
    FSettingsFile: string;
    FSnapPrefix: string;
    FSnapPage: Integer;
    procedure TimerTick(Sender: TObject);
{$IFDEF FPC}
    procedure SnapStep;
{$ENDIF}
  public
    { Maakt het venster, de sessie en het frame, en verbindt met de bewaarde poorten. }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  VenomForm: TVenomForm;

implementation

constructor TVenomForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  ApplyColorScheme(VsrColorScheme);            // het VSR-880-schema; voordat er iets gemaakt wordt
  Caption := 'Venom editor';
{$IFDEF FPC}
  Color := ToColor(clBackground);
  BorderStyle := bsSingle;
  BorderIcons := [biSystemMenu, biMinimize];
  ClientWidth := Px(VENOM_WIDTH);
  ClientHeight := Px(VENOM_HEIGHT);
  Position := poScreenCenter;
{$ELSE}
  Fill.Kind := TBrushKind.Solid;
  Fill.Color := clBackground;
  BorderStyle := TFmxFormBorderStyle.Single;
  ClientWidth := VENOM_WIDTH;
  ClientHeight := VENOM_HEIGHT;
  Position := TFormPosition.ScreenCenter;
{$ENDIF}

  FSettingsFile := ChangeFileExt(ParamStr(0), '.ini');
  FSession := TVenomSession.Create;
  FSession.Settings := LoadVenomSettings(FSettingsFile);
  FFrame := TVenomFrame.Create(Self);
  FFrame.Parent := Self;
  PlaceControl(FFrame, 0, 0, VENOM_WIDTH, VENOM_HEIGHT);
  FFrame.Setup(FSession);

  if (ParamCount >= 2) and (ParamStr(1) = '-snap') then
  begin
    FSnapPrefix := ParamStr(2);
    if ParamCount >= 3 then
      FSession.LoadSingle(ParamStr(3));
    FFrame.ShowPage(0);
  end
  else if (FSession.Settings.InPort <> '') and (FSession.Settings.OutPort <> '') then
    FSession.Connect;

  FTimer := TTimer.Create(Self);
  if FSnapPrefix <> '' then
    FTimer.Interval := 400
  else
    FTimer.Interval := 10;
  FTimer.OnTimer := TimerTick;
  FTimer.Enabled := True;
end;

destructor TVenomForm.Destroy;
begin
  if FTimer <> nil then
    FTimer.Enabled := False;
  if (FSession <> nil) and (FSnapPrefix = '') then
  try
    SaveVenomSettings(FSettingsFile, FSession.Settings);
  except
    // een map zonder schrijfrecht mag het afsluiten niet verstoren
  end;
  FreeAndNil(FFrame);
  FreeAndNil(FSession);
  inherited Destroy;
end;

procedure TVenomForm.TimerTick(Sender: TObject);
begin
{$IFDEF FPC}
  if FSnapPrefix <> '' then
  begin
    SnapStep;
    Exit;
  end;
{$ENDIF}
  FFrame.Tick;
end;

{$IFDEF FPC}
procedure TVenomForm.SnapStep;
var
  lImage: TBitmap;
  lPng: TPortableNetworkGraphic;
begin
  FFrame.Tick;
  Update;
  lImage := GetFormImage;
  lPng := TPortableNetworkGraphic.Create;
  try
    lPng.Assign(lImage);
    lPng.SaveToFile(Format('%s%d.png', [FSnapPrefix, FSnapPage]));
  finally
    lPng.Free;
    lImage.Free;
  end;
  Inc(FSnapPage);
  if FSnapPage < VENOM_PAGE_COUNT then
    FFrame.ShowPage(FSnapPage)
  else
    Close;
end;
{$ENDIF}

end.
