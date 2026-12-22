program Venom;

{$MODE Delphi}

uses
{$IFDEF UNIX}
  cthreads,
{$ENDIF}
  Interfaces, Forms, uVenomMain, uRolandWatch,
  uKnobModel, uRolandMidiView, RtMidi, uDraw, uGfxLcl, uStyleControl, uStyleKnob, uStyleLcd,
  uStyleList, uStylePad, uStylePage, uStylePlatform, uStyleStepper, uTheme, uToolButton,
  uMidiMessages, uRolandChannel, uRolandConnection, uRolandPaths, uRolandMidiCheck, uRolandSysEx, uSysExFile,
  uVenomFrame, uVenomPageMidi, uVenomPage, uVenomPagePatch, uVenomPages, uVenomParams, uVenomPatch,
  uVenomSession, uVenomSettings, uVenomSysEx;

{$R *.res}

begin
  RequireDerivedFormResource := False;
  Application.Initialize;
  Application.CreateForm(TVenomForm, VenomForm);
  Application.Run;
end.
