# Venom

Editor voor de M-Audio Venom-synthesizer. Lazarus / Free Pascal, voorbereid op Delphi FMX, in de
default style met het kleurenschema van de VSR-880. De gedeelde code staat in `..\RolandShared`.

## Schermen

| Pagina | Wat |
|---|---|
| VOICE | Oscillatoren 1-3 (wave, coarse, fine, level), oscillator misc, mixer, voice (unison, transpose), glide |
| FILTER | Filter, envelopes 1-3, LFO's 1-3 |
| MOD | Modulatiematrix: 16 routes met bron, bestemming en hoeveelheid |
| FX | Kanaal (volume, pan, sends, insert FX), EQ, tremolo, auto wah, compressor, distortion, band pass, reducer |
| AUX | Reverb, delay, programmavolume en master-EQ, arpeggiator |
| PATCH | Naam, edit buffer ophalen/sturen, INIT, `.syx` openen/bewaren, RECALL en STORE in het geheugen van de Venom |
| MIDI | De gekozen poort, device-ID, MIDI CHECK, NEXT PORT, logboek |

**MIDI-paneel (MIDI SETUP).** Werkt zoals het MIDI-tabblad van de VSR-recorder (`uRolandWatch` en
`TRolandMidiView` uit RolandShared): het zweeft midden boven de pagina's en opent bij het opstarten
vanzelf als de Venom nog niet te bedienen is. Regels: MIDI port, MIDI OUT (TX), MIDI IN (RX) en Venom
answers (met de firmwareversie). De Venom is geen Roland: elk geldig Venom-bericht telt als antwoord, en
bij elke vraag gaat ook een versieverzoek mee. Een klik op de poortregel probeert de volgende poort met
een ingang en een uitgang met dezelfde naam; een klik op een andere regel start een verse test. Zonder
bewaarde poort kiest de editor bij het opstarten de eerste poort met `Venom` in de naam.

Alles gaat over het Single-programma in de edit buffer. Een knop wordt meteen verstuurd als
losse parameter (SysEx, zonder checksum); GET FROM VENOM en SEND TO VENOM sturen de hele Single als
dump (met checksum en ACK).

De instellingen (poorten, device-ID) staan in `Venom.ini` naast het programma.

`Venom -snap <voorvoegsel> [single.syx]` schrijft elke pagina en het MIDI-paneel als PNG (alleen Lazarus), om het
uiterlijk te controleren.

## Bouwen
- Lazarus: `lazbuild Venom.lpi`, uitvoer `bin\Venom.exe` (Linux: `bin/Venom`). Nodig: `..\RolandShared`
  en BGRABitmap in `..\..\lazarus-packages\bgrabitmap`. `rtmidi.dll` komt uit
  `RolandShared\rtmidi\rtmidi-dll\Win32`.

## Tests
Vanuit `tests\`:

```
mkdir ..\.build
fpc -Fu..\src -Fu..\..\RolandShared -Fu..\..\RolandShared\rtmidi\rtmidi-dll -FE..\.build -FU..\.build TestVenom.pas
..\.build\TestVenom.exe
```

Op Linux daarbij `-Fl../../RolandShared/rtmidi/rtmidi-lib/x86_64-linux`.

De test controleert de SysEx met de voorbeelden uit de handleiding, de parametertabel, het model en
de sessie (knoppen versturen, dump ontvangen met ACK/NAK, recall, store, `.syx`) met een
nagebootste verbinding.

## Opbouw

| Unit | Wat |
|---|---|
| `uVenomSysEx` | SysEx-berichten maken en lezen: parameters, dumps (8 in 7 bits, checksum), recall/store, handshake. Zie `docs\midi-sysex.md` |
| `uVenomParams` | De 198 parameters van een Single: offset, naam, bereik, waardenamen |
| `uVenomPatch` | De Single als model (`SetFromDevice`, `SetFromUser`) |
| `uVenomSettings` | Poorten en device-ID in het ini-bestand |
| `uVenomSession` | Verbinding, wachtrij voor knoppen, dumps, recall/store, `.syx` |
| `uVenomPage` | Basis van de pagina's: maakt knoppen en steppers uit de parametertabel |
| `uVenomPages` | VOICE, FILTER, MOD, FX, AUX |
| `uVenomPagePatch`, `uVenomPageMidi` | PATCH en MIDI |
| `uVenomFrame` | Kop, display, tabbladen, pagina's en het MIDI-paneel |
| `uVenomMain` | Het venster |

## Bekende beperkingen
- Het MIDI-paneel kiest een poort die als ingang en als uitgang dezelfde naam heeft. Aparte in- en
  uitgangen met verschillende namen zijn niet meer te kiezen.
- Nog niet getest met een echte Venom.
- Alleen het Single-programma; Multi, Global en arp-patterns nog niet.
- ACK en NAK: de handleiding spreekt zichzelf tegen; `uVenomSysEx` gebruikt `7F` = ACK en `7E` = NAK.
- De grootte van een Single-dump is aangenomen als 198 bytes (de tabel); een kortere dump wordt
  gelezen voor zover hij gaat.
- Negatieve waarden (arp OCTAVES) gaan als byte met teken; niet beschreven in de handleiding.
- VOICE MODE, GLIDE MODE, OSC FLAGS, reverb TYPE en arp ORDER staan als getal: de handleiding
  noemt hun waarden niet of niet passend bij het bereik.
- STORE slaat de edit buffer van de Venom op: na OPEN .SYX eerst SEND TO VENOM.
- Opschriften die op een brede letter eindigen (WAVE, CUTOFF) worden op Linux iets afgesneden;
  dat zit in de tekenroutine van `RolandShared\style`.
