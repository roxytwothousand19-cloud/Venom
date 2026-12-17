# Venom

Lees eerst `..\RolandShared\CLAUDE.md`: die geldt ook voor dit project (stijl, prefixen, gedeelde code, git).

## Dit project
- Doel: editor voor de M-Audio Venom-synthesizer. Geen Roland-apparaat, maar het gebruikt wel de gedeelde code uit `RolandShared`.
- Omgeving: Lazarus / Free Pascal, met compiler-directives voor Delphi FMX (`{$MODE Delphi}`, `{$IFDEF FPC}`).
- Stijl: de default style met het VSR-880-kleurenschema (`VsrColorScheme` uit `RolandShared\style\uTheme`).
- Documentatie: `docs\midi-sysex.md` (samenvatting van de SysEx, lees die eerst) en `docs\M_Audio_Venom_UG_EN.pdf` (handleiding van M-Audio, niet in git; SysEx in Appendix B, CC/NRPN in Appendix A).
- Opzet: splits functionaliteit zoveel mogelijk in losse units; wat een andere editor kan gebruiken hoort in `RolandShared`.
- Units van dit project: prefix `uVenom...`.
- Repository: https://github.com/roxytwothousand19-cloud/Venom (branch `main`). Pushen alleen als de eigenaar erom vraagt.
- Bouwen: zie README.md.

## Afwijkingen van RolandShared
- Kleurenschema: dat van de VSR-880, niet dat van het eigen apparaat.
