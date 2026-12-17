# Venom

Editor voor de M-Audio Venom-synthesizer. Lazarus / Free Pascal, voorbereid op Delphi FMX, in de
default style met het kleurenschema van de VSR-880. De gedeelde code staat in `..\RolandShared`.

## Status
Alleen het lege hoofdvenster; de schermen komen later.

## Bouwen
- Lazarus: `lazbuild Venom.lpi`, uitvoer `bin\Venom.exe` (Linux: `bin/Venom`). Nodig: `..\RolandShared`
  en BGRABitmap in `..\..\lazarus-packages\bgrabitmap`.

## Bekende beperkingen
- Nog geen MIDI en geen schermen.
