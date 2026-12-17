# Venom

Editor voor de M-Audio Venom-synthesizer. Lazarus / Free Pascal, voorbereid op Delphi FMX, in de
default style met het kleurenschema van de VSR-880. De gedeelde code staat in `..\RolandShared`.

## Status
Alleen het lege hoofdvenster; de schermen komen later.

## Bouwen
- Lazarus: `lazbuild Venom.lpi`, uitvoer `bin\Venom.exe` (Linux: `bin/Venom`). Nodig: `..\RolandShared`
  en BGRABitmap in `..\..\lazarus-packages\bgrabitmap`.

## Tests
Vanuit `tests\`:

```
mkdir ..\.build
fpc -Fu..\src -FE..\.build -FU..\.build TestVenom.pas
..\.build\TestVenom.exe
```

## Opbouw

| Unit | Wat |
|---|---|
| `uVenomMain` | Het hoofdvenster |
| `uVenomSysEx` | SysEx-berichten maken en lezen: parameters, dumps (8 in 7 bits, checksum), recall/store, handshake. Zie `docs\midi-sysex.md` |

## Bekende beperkingen
- Nog geen MIDI-verbinding en geen schermen.
- ACK en NAK: de handleiding spreekt zichzelf tegen; `uVenomSysEx` gebruikt `7F` = ACK en `7E` = NAK. Nog niet getest met een echt apparaat.
