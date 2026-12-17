# Venom: MIDI SysEx (samenvatting)

Samenvatting van Appendix B "System Exclusive Implementation" (blz. 86–103) uit
`docs\M_Audio_Venom_UG_EN.pdf`. CC- en NRPN-nummers per parameter staan in Appendix A (blz. 80–85).
Waar de handleiding zichzelf tegenspreekt staat dat onder "Onduidelijk in de handleiding".

## Opbouw van een bericht

```
F0  00 01 05  21  <id>  <cmd>  <addr1> <addr2> <addr3>  <data...>  [<cs>]  F7
    M-Audio   klasse device
```

| Deel | Bytes | Betekenis |
|---|---|---|
| `00 01 05` | 3 | fabrikant-ID van M-Audio |
| `21` | 1 | device class (Venom) |
| `<id>` | 1 | device-ID; de voorbeelden gebruiken `7F` (waarschijnlijk "alle apparaten", niet beschreven) |
| `<cmd>` | 1 | opdracht, zie hieronder |
| `<addr1..3>` | 3 | wat er bedoeld wordt, zie "Adressen" |
| `<data>` | variabel | alleen bij Write Data Dump |
| `<cs>` | 1 | checksum, alleen bij dumps (addr1 `00`–`07`) |

### Opdrachten (`<cmd>`)

| Cmd | Functie |
|---|---|
| `00` | firmwareversie als ASCII |
| `01` | Request Data Dump (opvragen) |
| `02` | Write Data Dump (sturen; ook het antwoord van de Venom op een request) |
| `05` | Recall Patch (patch in de edit buffer laden) |
| `06` | Store Patch (edit buffer opslaan) |
| `09` | fabrieksinstellingen terugzetten |
| `7D` | Cancel |
| `7E` / `7F` | ACK / NAK; volgorde onzeker, zie onderaan |

## Adressen

### `<addr1>`: soort data

| Addr1 | Soort | Addr2 / Addr3 |
|---|---|---|
| `00` | Edit buffer dump | addr2 = welke buffer (tabel hieronder), addr3 = `00` |
| `01` | Single patch dump | addr2: `0` = alles, `1` = een patch; addr3 = patch 0–127 |
| `02` | Multi patch dump | idem |
| `03` | Arp data dump | idem |
| `04` | Arp pattern dump | idem |
| `05` | Single naam | idem |
| `06` | Multi naam | idem |
| `07` | Arp naam | idem |
| `08` | Global parameter | addr2/addr3 = 14-bit offset (hoog 7 bits / laag 7 bits) |
| `09` | Single parameter | idem |
| `0A` | Multi parameter | idem |
| `0B`–`0E` | Multi Part 1–4 parameter | idem |
| `0F` | Effect parameter | idem |
| `10` | Arp Single parameter | idem |
| `11`–`14` | Arp Part 1–4 parameter | idem |

### Edit buffers (addr1 = `00`, keuze in addr2)

| Addr2 | Buffer | Addr2 | Buffer |
|---|---|---|---|
| `00` | Global | `09`–`0C` | Arp header Part 1–4 |
| `01` | Single | `0D` | Arp pattern Single |
| `02` | Multi | `0E`–`11` | Arp pattern Part 1–4 |
| `03`–`06` | Multi Part 1–4 | | |
| `07` | Effect | | |
| `08` | Arp header Single | | |

## Losse parameters (addr1 `08`–`14`)

- Opvragen: `F0 00 01 05 21 <id> 01 <addr1> <offs-hi> <offs-lo> F7`.
- Zetten (en antwoord): `... 02 <addr1> <offs-hi> <offs-lo> <val-hi> <val-lo> F7`. De waarde is
  14-bit, verdeeld over twee bytes van 7 bits.
- Geen checksum en geen ACK/NAK.
- Voorbeeld: Multi Part2, parameter 180 (`01 34`) op `0x2FF` zetten:
  `F0 00 01 05 21 <id> 02 0C 01 34 05 7F F7`.
- De offsets staan in de tabellen hieronder (kolom "Addr" in de handleiding).

## Dumps (addr1 `00`–`07`)

### Data: 8 bits in 7 bits
De Venom bewaart 8-bit data. Per 7 bytes intern gaan er 8 bytes over MIDI:
- eerst een byte met de hoogste bits van de 7 bytes (bit 0 = byte 0, ..., bit 6 = byte 6);
- daarna de 7 bytes met hun hoogste bit op 0.

Namen (ASCII, hoogstens 10 tekens) gaan ook in dit formaat. Er is geen lengtebyte: het bericht
eindigt bij `F7`.

### Checksum
`cs = (0 - som van alle bytes vanaf <cmd> t/m de laatste databyte) and $7F`. Bij ontvangst: de som
vanaf `<cmd>` tot en met `cs` heeft `0` in de onderste 7 bits. Nagerekend op het voorbeeld uit de
handleiding (`... 4C F7`): klopt.

### Handshake
- Na een goed ontvangen dump: ACK; de zender stuurt dan het volgende pakket.
- Bij een verkeerde checksum of lengte: NAK; de zender stuurt het laatste pakket opnieuw.
- Na 3 mislukte pogingen, of als er binnen 1 seconde geen verwacht pakket komt: Cancel (`7D`).
- Een editor moet dus zelf ACK sturen na elk dump-pakket dat hij ontvangt.

### Voorbeelden
- Alle arp-data opvragen: `F0 00 01 05 21 <id> 01 03 00 00 F7`.
- Arp-header naar de edit buffer van Multi Part1 sturen:
  `F0 00 01 05 21 <id> 02 00 09 00 <data> <cs> F7`.

## Patches laden en opslaan

- Recall: `F0 00 01 05 21 <id> 05 <soort> <bank> <programma> F7`. Soort `01` = Single (Venom gaat
  naar Single-modus), `02` = Multi (naar Multi-modus). Bank `0` = niets laden, alleen van modus
  wisselen. Voorbeeld uit de handleiding: Bank D = `04`, programma 15 = `0F`.
- Store: `F0 00 01 05 21 <id> 06 <soort> <bank> <programma> F7` slaat de edit buffer op.
  Voorbeeld: Multi naar Bank B (`02`), programma 40 (`28`).
- De Venom antwoordt met ACK als het klaar is, met NAK als het mislukt (bijvoorbeeld een
  alleen-lezen geheugenplaats).

## Indeling van de dumps (offsets in hex)

### Single program (`01 45` is de laatste offset, 198 parameters)
| Offset | Groep |
|---|---|
| `00 00` | SglParam (glide e.d.) |
| `00 04` | Envelope (3 envelopes) |
| `00 13` | OscMisc |
| `00 1A` | Oscillator 1–3 (met PreMixer.Boost en een gereserveerde byte ertussen) |
| `00 25` | Lfo (3) |
| `00 34` | ModRoute (16 routes) |
| `00 64` | PreMixer (oscillatorvolumes) |
| `00 69` | Filter |
| `00 6D` | Transpose |
| `00 73` | ChanStrip |
| `00 79` | HiLoEQ |
| `00 7D` | Insert-effecten: Tremolo, AutoWah (`01 01`), Compressor (`01 05`), Distortion (`01 0A`), BandPass (`01 0F`), Reducer (`01 12`) |
| `01 14` | Aux1 Reverb |
| `01 20` | Aux2 Delay |
| `01 2B` | Mixer.ProgVolume |
| `01 2C` | MasterEQ |
| `01 32` | ArpPatch |
| `01 36` | ArpData |
| `01 3C` | PatchName (10 tekens, t/m `01 45`) |

### Multi program (t/m `01 2C`)
| Offset | Groep |
|---|---|
| `00 00` | MltParam: PartSrc per part (bitvlaggen*), Aux1/Aux2/Mixer-bron, SaveBank, SavePatch |
| `00 09` | PartMap Enable per part |
| `00 0D`, `00 21`, `00 35`, `00 49` | per part 1–4: PartMap (bank, programma), Transpose, ChanStrip, KeyMap |
| `00 5D` | Aux1 Reverb |
| `00 69` | Aux2 Delay |
| `00 74` | Mixer.ProgVolume |
| `00 75` | MasterEQ |
| `00 7B` | per part 1–4: ArpPatch en ArpData (`00 7B`, `01 05`, `01 0F`, `01 19`) |
| `01 23` | PatchName (10 tekens) |

\* PartSrc_f: bit 0 = ChanStrip uit de Single, bit 1 = Transpose uit de Single, bit 2 = Arp uit de
Single. KeyMap.CtrlEnable_f: bit 0 pitchbend, 1 modwheel, 2 sustain, 3 expression, 4 keyboard,
5 externe MIDI-in.

### Effects en mixer (t/m `00 1D`)
Aux1 Reverb (`00 00`), Aux2 Delay (`00 0C`), Mixer.ProgVolume (`00 17`), MasterEQ (`00 18`).

### Arp header (t/m `00 13`)
ArpPatch (`00 00`), ArpData (`00 04`), PatchName (`00 0A`, 10 tekens).

### Global (t/m `00 12`)
Octave, Transpose, MasterTune, MasterTempo, GlobalChan, MidiOutMode, LocalMode, VelCurve, FixedVel,
ontvangen/zenden van MIDI-clock, MidiSingleSel_f, MidiMultiSel_f, ArpegRoute, SustainPedal,
ExpressionPedal, ModulationWheel CC (`00 10`, 0–131), UsbRecord_f, MonoRecord_f.

Aan/uit-waarden: 0–63 = uit, 64–127 = aan.

## Arpeggiator-pattern

- Een event is 4 bytes: 16 bits tijd (96 ticks per kwartnoot, vanaf het begin van het pattern),
  dan twee bytes die elk een vlagbit en 7 databits bevatten.
- Vlaggen (F2, F1): `0 0` = noot (D1 noot, D2 velocity; note-off = velocity 0), `0 1` = controller
  (D1 CC, D2 waarde), `1 1` = pitchbend (D1 LSB, D2 MSB).
- Einde: 4 nul-bytes (`00000000`).
- Hoogstens 1024 bytes (256 events), 2 maten, 5 verschillende controllers, geen RPN/NRPN.
- De header (tempo, modus enz.) is een apart blok: zie "Arp header" hierboven.

## Onduidelijk in de handleiding

- **ACK en NAK:** de tabel met opdrachten zegt `7E` = ACK en `7F` = NAK. De uitleg over de
  handshake zegt `7E` = NAK en `7F` = ACK, en het ACK-voorbeeld noemt `7F` "Cancel". `uVenomSysEx`
  volgt de meerderheid (`7F` = ACK, `7E` = NAK). Uitzoeken met een echt apparaat.
- **Bank in addr2:** volgens "Address Patch Format" betekent addr2 `0` = alles en `1` = een patch.
  Bij Recall/Store staat in addr2 het banknummer (Bank B = `02`, Bank D = `04`), en het
  naamvoorbeeld noemt addr2 = `01` "Bank A". Waarschijnlijk is het banknummer 1-based en betekent
  `0` "alles" of "geen".
- **Aantal banken:** addr2 heet "Bank 0~1", PartMap.Bank loopt van 0 tot 3 en het
  recall-voorbeeld gebruikt Bank D.
- **Naamvoorbeeld:** de tekst noemt een request voor Single-namen, maar het voorbeeld gebruikt
  addr1 = `07` (Arp-namen). Het antwoord voor patch 20 "Soft Bass 1"
  (`F0 00 01 05 21 7F 02 07 01 00 14 53 6F 66 74 20 42 00 61 73 73 20 31 4C F7`) heeft een byte
  `14` (= 20) na het adres en een `00` midden in de naam. Dat past niet bij het beschreven
  8-in-7-formaat. De checksum klopt wel.
- **Device-ID:** niet beschreven. Er is ook geen Identity Request (`F0 7E ... 06 01`) genoemd;
  versie opvragen gaat met cmd `00`.
- **Grens voor lange SysEx:** de handleiding zegt niet vanaf hoeveel bytes de driver nodig is (zie
  "Driver" hieronder).

## Driver

Uit de handleiding, blz. 3–4 ("M-Audio Venom Drivers").

- **Windows:** zonder driver werkt de Venom class-compliant: noten, CC, NRPN en korte SysEx. De
  M-Audio-driver is nodig voor lange SysEx (dumps: patches, edit buffers, namen, arp-patterns) en
  om de Venom in meer dan één programma tegelijk te gebruiken. Zonder driver kunnen een DAW en de
  editor de poort dus niet tegelijk open hebben. Een losse parameter is 13 bytes en werkt naar
  verwachting zonder driver (niet getest).
- **Mac OS X:** geen driver nodig, ook niet voor SysEx. De driver is daar alleen voor Pro Tools en
  het importeren van MIDI-bestanden voor de arpeggiator.
- **Linux:** niet genoemd. Werkt via de standaard USB-MIDI-ondersteuning van ALSA; lange SysEx is
  daar naar verwachting geen probleem (niet getest).
- **Zonder USB:** via de 5-pins MIDI-poorten en een andere MIDI-interface doet de USB-driver van de
  Venom niet mee. Dumps zijn dan trager.
- De handleiding noemt alleen Windows XP, Vista en 7. Of er een driver voor Windows 10/11 is, staat
  er niet in.

Gevolg voor de editor: live bewerken via losse parameters werkt overal; dumps en backups hebben op
Windows de driver of een MIDI-interface via de 5-pins poorten nodig.
