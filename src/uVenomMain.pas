unit uVenomMain;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ Het venster van de Venom-editor, in code gemaakt. Zet de default style met het kleurenschema
  van de VSR-880; de schermen komen later. }

interface

uses
{$IFDEF FPC}
  Classes, SysUtils, Forms, Controls, Graphics, uGfxLcl,
{$ELSE}
  System.Classes, System.SysUtils, System.UITypes, FMX.Types, FMX.Forms, FMX.Graphics,
{$ENDIF}
  uTheme;

const
  VENOM_WIDTH = 1000;
  VENOM_HEIGHT = 640;

type
  { Het hoofdvenster van de editor. }
  TVenomForm = class(TForm)
  public
    { Maakt het venster en zet het kleurenschema. }
    constructor Create(AOwner: TComponent); override;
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
end;

end.
