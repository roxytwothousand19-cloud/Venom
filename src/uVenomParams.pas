unit uVenomParams;

{$IFDEF FPC}
  {$MODE Delphi}
{$ENDIF}

{ De parameters van een Single-programma van de Venom (handleiding, Appendix B, "Single Program
  Dump", blz. 95-99): offset, naam uit de handleiding, opschrift, bereik en de namen van de waarden.
  Waardenamen staan er alleen als het aantal klopt met het bereik in de SysEx-tabel (bronnen:
  Appendix A en hoofdstuk 5). Geen UI en geen MIDI. }

interface

uses
{$IFDEF FPC}
  SysUtils;
{$ELSE}
  System.SysUtils;
{$ENDIF}

type
  { Hoe een waarde getoond en ingesteld wordt. }
  TVenomParamKind = (
    pkNumber,       // getal; met Center <> 0 getoond als waarde - Center
    pkList,         // een naam uit Values; voorbij de lijst het getal
    pkOnOff,        // 0..63 uit, 64..127 aan
    pkRate,         // 0..110 vast, 111..123 gesynchroniseerd met het tempo (1/32..4/1)
    pkModDest,      // bestemming van een modulatie: 0..17 namen, 64..79 de hoeveelheid van route 1..16
    pkNote,         // MIDI-noot, C-2..G8
    pkChar);        // een teken van de naam

  TVenomParam = record
    Offset: Integer;       // offset in het Single-programma (addr2/addr3 bij een losse parameter)
    Key: string;           // naam zoals in de handleiding
    Caption: string;       // opschrift op het scherm
    Kind: TVenomParamKind;
    Min: Integer;
    Max: Integer;
    Center: Integer;       // waarde die als 0 getoond wordt (bipolaire knoppen)
    Values: string;        // namen gescheiden door '|'
  end;

const
  VENOM_SINGLE_SIZE = 198;           // offsets 00 00 .. 01 45
  VENOM_SINGLE_NAME = $0BC;          // PatchName[0]; de naam is VENOM_NAME_LEN tekens

  { Vaste offsets die de schermen gebruiken }
  VENOM_OFS_ENV1 = $004;             // 3 envelopes van 5: attack, hold, decay, sustain, release
  VENOM_OFS_OSCMISC = $013;          // 7 parameters
  VENOM_OFS_OSC1 = $01A;             // per oscillator 3: wave, coarse, fine
  VENOM_OFS_BOOST = $020;
  VENOM_OFS_OSC3 = $021;
  VENOM_OFS_LFO1 = $025;             // 3 LFO's van 5: wave, rate, delay, attack, phase
  VENOM_OFS_MOD_SOURCE = $034;       // 16 routes
  VENOM_OFS_MOD_DEST = $044;
  VENOM_OFS_MOD_AMOUNT = $054;
  VENOM_OFS_PREMIX = $064;           // OSC1..3, ext in, ext source
  VENOM_OFS_FILTER = $069;           // type, cutoff, cutoff fine, resonance
  VENOM_OFS_TRANSPOSE = $06D;        // coarse, fine, voice mode, unison, voices, detune
  VENOM_OFS_CHANSTRIP = $073;        // volume, pan, direct, aux1, aux2, insert fx
  VENOM_OFS_HILOEQ = $079;
  VENOM_OFS_TREMOLO = $07D;
  VENOM_OFS_AUTOWAH = $081;
  VENOM_OFS_COMPRESSOR = $085;
  VENOM_OFS_DISTORTION = $08A;
  VENOM_OFS_BANDPASS = $08F;
  VENOM_OFS_REDUCER = $092;
  VENOM_OFS_REVERB = $094;           // 12 parameters
  VENOM_OFS_DELAY = $0A0;            // 11 parameters
  VENOM_OFS_PROG_VOLUME = $0AB;
  VENOM_OFS_MASTER_EQ = $0AC;        // 6 parameters
  VENOM_OFS_ARP = $0B2;              // 10 parameters

  VENOM_SINGLE_PARAMS: array[0..VENOM_SINGLE_SIZE - 1] of TVenomParam = (
    (Offset: $000; Key: 'SglParam.GlideMode'; Caption: 'GLIDE MODE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $001; Key: 'SglParam.GlideTime'; Caption: 'GLIDE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $002; Key: 'SglParam.SaveBank'; Caption: 'SAVE BANK'; Kind: pkList; Min: 0; Max: 1; Center: 0; Values: 'A|B'),
    (Offset: $003; Key: 'SglParam.SavePatch'; Caption: 'SAVE PATCH'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $004; Key: 'Envelope[ENV1].Attack'; Caption: 'ATTACK'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $005; Key: 'Envelope[ENV1].Hold'; Caption: 'HOLD'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $006; Key: 'Envelope[ENV1].Decay'; Caption: 'DECAY'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $007; Key: 'Envelope[ENV1].Sustain'; Caption: 'SUSTAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $008; Key: 'Envelope[ENV1].Release'; Caption: 'RELEASE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $009; Key: 'Envelope[ENV2].Attack'; Caption: 'ATTACK'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $00A; Key: 'Envelope[ENV2].Hold'; Caption: 'HOLD'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $00B; Key: 'Envelope[ENV2].Decay'; Caption: 'DECAY'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $00C; Key: 'Envelope[ENV2].Sustain'; Caption: 'SUSTAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $00D; Key: 'Envelope[ENV2].Release'; Caption: 'RELEASE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $00E; Key: 'Envelope[ENV3].Attack'; Caption: 'ATTACK'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $00F; Key: 'Envelope[ENV3].Hold'; Caption: 'HOLD'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $010; Key: 'Envelope[ENV3].Decay'; Caption: 'DECAY'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $011; Key: 'Envelope[ENV3].Sustain'; Caption: 'SUSTAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $012; Key: 'Envelope[ENV3].Release'; Caption: 'RELEASE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $013; Key: 'OscMisc.StartMod'; Caption: 'START MOD'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $014; Key: 'OscMisc.OscDrift'; Caption: 'DRIFT'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $015; Key: 'OscMisc.BendRange'; Caption: 'BEND RANGE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $016; Key: 'OscMisc.RingMod'; Caption: 'RING MOD'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $017; Key: 'OscMisc.FM_Level'; Caption: 'FM'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $018; Key: 'OscMisc.OscFlags'; Caption: 'OSC FLAGS'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $019; Key: 'OscMisc.WaveShapeWidth'; Caption: 'SHAPE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $01A; Key: 'Oscillator[OSC1].Waveform'; Caption: 'WAVE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $01B; Key: 'Oscillator[OSC1].CoarseTune'; Caption: 'COARSE'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $01C; Key: 'Oscillator[OSC1].FineTune'; Caption: 'FINE'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $01D; Key: 'Oscillator[OSC2].Waveform'; Caption: 'WAVE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $01E; Key: 'Oscillator[OSC2].CoarseTune'; Caption: 'COARSE'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $01F; Key: 'Oscillator[OSC2].FineTune'; Caption: 'FINE'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $020; Key: 'PreMixer.Boost'; Caption: 'BOOST'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $021; Key: 'Oscillator[OSC3].Waveform'; Caption: 'WAVE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $022; Key: 'Oscillator[OSC3].CoarseTune'; Caption: 'COARSE'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $023; Key: 'Oscillator[OSC3].FineTune'; Caption: 'FINE'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $024; Key: 'Reserved.Data2'; Caption: 'RESERVED'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $025; Key: 'Lfo[LFO1].Waveform'; Caption: 'WAVE'; Kind: pkList; Min: 0; Max: 7; Center: 0; Values: 'SIN|SIN+|TRI|SAW|SQR|S&H|LIN S&H|G S&H'),
    (Offset: $026; Key: 'Lfo[LFO1].Rate'; Caption: 'RATE'; Kind: pkRate; Min: 0; Max: 123; Center: 0; Values: ''),
    (Offset: $027; Key: 'Lfo[LFO1].Delay'; Caption: 'DELAY'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $028; Key: 'Lfo[LFO1].Attack'; Caption: 'ATTACK'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $029; Key: 'Lfo[LFO1].StartPhase'; Caption: 'PHASE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $02A; Key: 'Lfo[LFO2].Waveform'; Caption: 'WAVE'; Kind: pkList; Min: 0; Max: 7; Center: 0; Values: 'SIN|SIN+|TRI|SAW|SQR|S&H|LIN S&H|G S&H'),
    (Offset: $02B; Key: 'Lfo[LFO2].Rate'; Caption: 'RATE'; Kind: pkRate; Min: 0; Max: 123; Center: 0; Values: ''),
    (Offset: $02C; Key: 'Lfo[LFO2].Delay'; Caption: 'DELAY'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $02D; Key: 'Lfo[LFO2].Attack'; Caption: 'ATTACK'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $02E; Key: 'Lfo[LFO2].StartPhase'; Caption: 'PHASE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $02F; Key: 'Lfo[LFO3].Waveform'; Caption: 'WAVE'; Kind: pkList; Min: 0; Max: 7; Center: 0; Values: 'SIN|SIN+|TRI|SAW|SQR|S&H|LIN S&H|G S&H'),
    (Offset: $030; Key: 'Lfo[LFO3].Rate'; Caption: 'RATE'; Kind: pkRate; Min: 0; Max: 123; Center: 0; Values: ''),
    (Offset: $031; Key: 'Lfo[LFO3].Delay'; Caption: 'DELAY'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $032; Key: 'Lfo[LFO3].Attack'; Caption: 'ATTACK'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $033; Key: 'Lfo[LFO3].StartPhase'; Caption: 'PHASE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $034; Key: 'ModRoute[MOD1].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $035; Key: 'ModRoute[MOD2].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $036; Key: 'ModRoute[MOD3].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $037; Key: 'ModRoute[MOD4].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $038; Key: 'ModRoute[MOD5].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $039; Key: 'ModRoute[MOD6].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $03A; Key: 'ModRoute[MOD7].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $03B; Key: 'ModRoute[MOD8].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $03C; Key: 'ModRoute[MOD9].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $03D; Key: 'ModRoute[MOD10].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $03E; Key: 'ModRoute[MOD11].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $03F; Key: 'ModRoute[MOD12].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $040; Key: 'ModRoute[MOD13].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $041; Key: 'ModRoute[MOD14].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $042; Key: 'ModRoute[MOD15].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $043; Key: 'ModRoute[MOD16].Source'; Caption: 'SOURCE'; Kind: pkList; Min: 0; Max: 30; Center: 0; Values: 'NONE|EG1|EG2|EG3|EG1 BI|EG2 BI|EG3 BI|LFO1|LFO2|LFO3|LFO1 UNI|LFO2 UNI|LFO3 UNI|LFO1 LO|LFO2 LO|LFO3 LO|LFO1 UNI LO|LFO2 UNI LO|LFO3 UNI LO|VELOCITY|VELOCITY-|KEY|MOD WHEEL|PITCH BEND|CHAN TOUCH|EXPRESSION|EXPRESSION-|SUSTAIN|TOUCH-|CONTROL 1|CONTROL 2'),
    (Offset: $044; Key: 'ModRoute[MOD1].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $045; Key: 'ModRoute[MOD2].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $046; Key: 'ModRoute[MOD3].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $047; Key: 'ModRoute[MOD4].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $048; Key: 'ModRoute[MOD5].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $049; Key: 'ModRoute[MOD6].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $04A; Key: 'ModRoute[MOD7].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $04B; Key: 'ModRoute[MOD8].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $04C; Key: 'ModRoute[MOD9].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $04D; Key: 'ModRoute[MOD10].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $04E; Key: 'ModRoute[MOD11].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $04F; Key: 'ModRoute[MOD12].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $050; Key: 'ModRoute[MOD13].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $051; Key: 'ModRoute[MOD14].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $052; Key: 'ModRoute[MOD15].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $053; Key: 'ModRoute[MOD16].Destination'; Caption: 'DEST'; Kind: pkModDest; Min: 0; Max: 79; Center: 0; Values: ''),
    (Offset: $054; Key: 'ModRoute[MOD1].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $055; Key: 'ModRoute[MOD2].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $056; Key: 'ModRoute[MOD3].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $057; Key: 'ModRoute[MOD4].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $058; Key: 'ModRoute[MOD5].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $059; Key: 'ModRoute[MOD6].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $05A; Key: 'ModRoute[MOD7].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $05B; Key: 'ModRoute[MOD8].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $05C; Key: 'ModRoute[MOD9].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $05D; Key: 'ModRoute[MOD10].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $05E; Key: 'ModRoute[MOD11].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $05F; Key: 'ModRoute[MOD12].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $060; Key: 'ModRoute[MOD13].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $061; Key: 'ModRoute[MOD14].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $062; Key: 'ModRoute[MOD15].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $063; Key: 'ModRoute[MOD16].Scaling'; Caption: 'AMOUNT'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $064; Key: 'PreMixer.OscVolume[OSC1]'; Caption: 'LEVEL'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $065; Key: 'PreMixer.OscVolume[OSC2]'; Caption: 'LEVEL'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $066; Key: 'PreMixer.OscVolume[OSC3]'; Caption: 'LEVEL'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $067; Key: 'PreMixer.ExtInVolume'; Caption: 'EXT IN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $068; Key: 'PreMixer.ExtInSource'; Caption: 'EXT SOURCE'; Kind: pkList; Min: 0; Max: 6; Center: 0; Values: 'NONE|IN L|IN R|IN L+R|USB L|USB R|USB L+R'),
    (Offset: $069; Key: 'Filter.Type'; Caption: 'TYPE'; Kind: pkList; Min: 0; Max: 7; Center: 0; Values: 'BYPASS|LP12|BP12|HP12|LP24|BP24|HP24'),
    (Offset: $06A; Key: 'Filter.Cutoff High'; Caption: 'CUTOFF'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $06B; Key: 'Filter.Cutoff Low'; Caption: 'CUTOFF FINE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $06C; Key: 'Filter.Resonance'; Caption: 'RESONANCE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $06D; Key: 'Transpose.CoarseTune'; Caption: 'COARSE'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $06E; Key: 'Transpose.FineTune'; Caption: 'FINE'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $06F; Key: 'Transpose.VoiceMode'; Caption: 'VOICE MODE'; Kind: pkNumber; Min: 0; Max: 1; Center: 0; Values: ''),
    (Offset: $070; Key: 'Transpose.UnisonMode'; Caption: 'UNISON'; Kind: pkOnOff; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $071; Key: 'Transpose.UnisonCount'; Caption: 'VOICES'; Kind: pkNumber; Min: 2; Max: 12; Center: 0; Values: ''),
    (Offset: $072; Key: 'Transpose.UnisonDetune'; Caption: 'DETUNE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $073; Key: 'ChanStrip.Volume'; Caption: 'VOLUME'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $074; Key: 'ChanStrip.Pan'; Caption: 'PAN'; Kind: pkNumber; Min: 0; Max: 127; Center: 64; Values: ''),
    (Offset: $075; Key: 'ChanStrip.Direct'; Caption: 'DIRECT'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $076; Key: 'ChanStrip.Aux1Send'; Caption: 'AUX1 SEND'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $077; Key: 'ChanStrip.Aux2Send'; Caption: 'AUX2 SEND'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $078; Key: 'ChanStrip.FX_Type'; Caption: 'INSERT FX'; Kind: pkList; Min: 0; Max: 5; Center: 0; Values: 'OFF|EQ BAND|COMP|AUTOWAH|DISTORT|REDUCER'),
    (Offset: $079; Key: 'HiLoEQ.LowFreq'; Caption: 'LOW FREQ'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $07A; Key: 'HiLoEQ.LowGain'; Caption: 'LOW GAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $07B; Key: 'HiLoEQ.HighFreq'; Caption: 'HIGH FREQ'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $07C; Key: 'HiLoEQ.HighGain'; Caption: 'HIGH GAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $07D; Key: 'Tremolo.Waveform'; Caption: 'WAVE'; Kind: pkList; Min: 0; Max: 4; Center: 0; Values: 'SINE|TRI|SAW UP|SAW DOWN|SQUARE'),
    (Offset: $07E; Key: 'Tremolo.Rate'; Caption: 'RATE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $07F; Key: 'Tremolo.VolDepth'; Caption: 'VOL DEPTH'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $080; Key: 'Tremolo.PanDepth'; Caption: 'PAN DEPTH'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $081; Key: 'AutoWah.Type'; Caption: 'TYPE'; Kind: pkList; Min: 0; Max: 1; Center: 0; Values: 'BP|LP'),
    (Offset: $082; Key: 'AutoWah.Cutoff'; Caption: 'CUTOFF'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $083; Key: 'AutoWah.Resonance'; Caption: 'RESONANCE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $084; Key: 'AutoWah.Sensitivity'; Caption: 'SENS'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $085; Key: 'Compressor.Attack'; Caption: 'ATTACK'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $086; Key: 'Compressor.Release'; Caption: 'RELEASE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $087; Key: 'Compressor.Threshold'; Caption: 'THRESHOLD'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $088; Key: 'Compressor.Ratio'; Caption: 'RATIO'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $089; Key: 'Compressor.Gain'; Caption: 'GAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $08A; Key: 'Distortion.Type'; Caption: 'TYPE'; Kind: pkList; Min: 0; Max: 2; Center: 0; Values: 'OVERDRIVE|DISTORTION|FUZZ'),
    (Offset: $08B; Key: 'Distortion.Depth'; Caption: 'DEPTH'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $08C; Key: 'Distortion.PreGain'; Caption: 'PRE GAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $08D; Key: 'Distortion.PostGain'; Caption: 'POST GAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $08E; Key: 'Distortion.HighCutoff'; Caption: 'HIGH CUT'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $08F; Key: 'BandPass.MidFreq'; Caption: 'MID FREQ'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $090; Key: 'BandPass.MidGain'; Caption: 'MID GAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $091; Key: 'BandPass.MidQ'; Caption: 'MID Q'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $092; Key: 'Reducer.BitDepth'; Caption: 'BITS'; Kind: pkNumber; Min: 0; Max: 12; Center: 0; Values: ''),
    (Offset: $093; Key: 'Reducer.SampleRate'; Caption: 'RATE'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $094; Key: 'Aux1Reverb.Mode'; Caption: 'ON'; Kind: pkOnOff; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $095; Key: 'Aux1Reverb.Type'; Caption: 'TYPE'; Kind: pkNumber; Min: 0; Max: 1; Center: 0; Values: ''),
    (Offset: $096; Key: 'Aux1Reverb.Depth'; Caption: 'DEPTH'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $097; Key: 'Aux1Reverb.PreHP'; Caption: 'PRE HP'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $098; Key: 'Aux1Reverb.PreDelay'; Caption: 'PRE DELAY'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $099; Key: 'Aux1Reverb.HighDamp'; Caption: 'DAMP'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $09A; Key: 'Aux1Reverb.Time'; Caption: 'TIME'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $09B; Key: 'Aux1Reverb.EchoFeedback'; Caption: 'FEEDBACK'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $09C; Key: 'Aux1Reverb.GateDelayTime'; Caption: 'GATE TIME'; Kind: pkRate; Min: 0; Max: 123; Center: 0; Values: ''),
    (Offset: $09D; Key: 'Aux1Reverb.GateThresh'; Caption: 'GATE THRESH'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $09E; Key: 'Aux1Reverb.ToneGain'; Caption: 'TONE GAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $09F; Key: 'Aux1Reverb.ToneFreq'; Caption: 'TONE FREQ'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0A0; Key: 'Aux2Delay.Mode'; Caption: 'ON'; Kind: pkOnOff; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0A1; Key: 'Aux2Delay.Type'; Caption: 'TYPE'; Kind: pkList; Min: 0; Max: 4; Center: 0; Values: 'CHORUS|FLANGER|PHASER|DELAY'),
    (Offset: $0A2; Key: 'Aux2Delay.Depth'; Caption: 'DEPTH'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0A3; Key: 'Aux2Delay.ToAux1'; Caption: 'TO AUX1'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0A4; Key: 'Aux2Delay.PreHP'; Caption: 'PRE HP'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0A5; Key: 'Aux2Delay.PreLP'; Caption: 'PRE LP'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0A6; Key: 'Aux2Delay.Time'; Caption: 'TIME'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0A7; Key: 'Aux2Delay.Feedback'; Caption: 'FEEDBACK'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0A8; Key: 'Aux2Delay.HighDamp'; Caption: 'DAMP'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0A9; Key: 'Aux2Delay.LfoRate'; Caption: 'LFO RATE'; Kind: pkRate; Min: 0; Max: 123; Center: 0; Values: ''),
    (Offset: $0AA; Key: 'Aux2Delay.LfoDepth'; Caption: 'LFO DEPTH'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0AB; Key: 'Mixer.ProgVolume'; Caption: 'PROG VOLUME'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0AC; Key: 'MasterEQ.LowFreq'; Caption: 'LOW FREQ'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0AD; Key: 'MasterEQ.LowGain'; Caption: 'LOW GAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0AE; Key: 'MasterEQ.MidFreq'; Caption: 'MID FREQ'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0AF; Key: 'MasterEQ.MidGain'; Caption: 'MID GAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0B0; Key: 'MasterEQ.HighFreq'; Caption: 'HIGH FREQ'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0B1; Key: 'MasterEQ.HighGain'; Caption: 'HIGH GAIN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0B2; Key: 'ArpPatch.Enable'; Caption: 'ON'; Kind: pkOnOff; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0B3; Key: 'ArpPatch.ArpSrc_f'; Caption: 'FROM SINGLE'; Kind: pkOnOff; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0B4; Key: 'ArpPatch.Bank'; Caption: 'BANK'; Kind: pkList; Min: 0; Max: 1; Center: 0; Values: 'A|B'),
    (Offset: $0B5; Key: 'ArpPatch.Pattern'; Caption: 'PATTERN'; Kind: pkNumber; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0B6; Key: 'ArpData.ArpMode'; Caption: 'MODE'; Kind: pkList; Min: 0; Max: 2; Center: 0; Values: 'STANDARD|PHRASE|DRUM'),
    (Offset: $0B7; Key: 'ArpData.NoteOrder'; Caption: 'ORDER'; Kind: pkNumber; Min: 0; Max: 4; Center: 0; Values: ''),
    (Offset: $0B8; Key: 'ArpData.OctaveRange'; Caption: 'OCTAVES'; Kind: pkNumber; Min: -4; Max: 4; Center: 0; Values: ''),
    (Offset: $0B9; Key: 'ArpData.BiPolar'; Caption: 'BIPOLAR'; Kind: pkOnOff; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0BA; Key: 'ArpData.LatchKeys'; Caption: 'LATCH'; Kind: pkOnOff; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0BB; Key: 'ArpData.RootNote'; Caption: 'ROOT'; Kind: pkNote; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0BC; Key: 'PatchName[0]'; Caption: 'NAME'; Kind: pkChar; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0BD; Key: 'PatchName[1]'; Caption: 'NAME'; Kind: pkChar; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0BE; Key: 'PatchName[2]'; Caption: 'NAME'; Kind: pkChar; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0BF; Key: 'PatchName[3]'; Caption: 'NAME'; Kind: pkChar; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0C0; Key: 'PatchName[4]'; Caption: 'NAME'; Kind: pkChar; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0C1; Key: 'PatchName[5]'; Caption: 'NAME'; Kind: pkChar; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0C2; Key: 'PatchName[6]'; Caption: 'NAME'; Kind: pkChar; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0C3; Key: 'PatchName[7]'; Caption: 'NAME'; Kind: pkChar; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0C4; Key: 'PatchName[8]'; Caption: 'NAME'; Kind: pkChar; Min: 0; Max: 127; Center: 0; Values: ''),
    (Offset: $0C5; Key: 'PatchName[9]'; Caption: 'NAME'; Kind: pkChar; Min: 0; Max: 127; Center: 0; Values: '')
  );

{ De parameter op AOffset (0..VENOM_SINGLE_SIZE-1). }
function VenomParam(AOffset: Integer): TVenomParam;
{ De waarde begrensd op het bereik van de parameter. }
function VenomClampValue(AOffset, AValue: Integer): Integer;
{ Een waarde zoals het scherm hem toont, bijvoorbeeld 'SAW', '+12', 'ON' of '1/16'. }
function VenomValueText(AOffset, AValue: Integer): string;
{ Het aantal namen in Values van de parameter. }
function VenomValueNameCount(AOffset: Integer): Integer;
{ De naam van een MIDI-noot: 0 = 'C-2', 60 = 'C3'. }
function VenomNoteName(ANote: Integer): string;
{ De waarde voor een byte uit een dump (bij een negatief bereik: met teken). }
function VenomValueFromByte(AOffset: Integer; AByte: Byte): Integer;
{ De byte voor een dump. }
function VenomValueToByte(AOffset, AValue: Integer): Byte;

implementation

const
  cNoteNames: array[0..11] of string = ('C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A',
    'A#', 'B');
  cSyncNames: array[111..123] of string = ('1/32', '1/24', '1/16', '1/12', '1/8', '1/6', '1/4',
    '1/3', '1/2', '1/1', '2/1', '3/1', '4/1');
  cDestNames: array[0..17] of string = ('LFO3 RATE', 'CUTOFF', 'PITCH', 'OSC1 PITCH',
    'OSC2 PITCH', 'OSC3 PITCH', 'AMPLITUDE', 'RESONANCE', 'RING MOD', 'EXT IN', 'FM AMOUNT',
    'OSC1 SHAPE', 'LFO1 RATE', 'LFO2 RATE', 'OSC DETUNE', 'OSC1 LEVEL', 'OSC2 LEVEL',
    'OSC3 LEVEL');

function VenomParam(AOffset: Integer): TVenomParam;
begin
  if (AOffset < 0) or (AOffset >= VENOM_SINGLE_SIZE) then
    AOffset := 0;
  Result := VENOM_SINGLE_PARAMS[AOffset];
end;

function VenomClampValue(AOffset, AValue: Integer): Integer;
var
  lParam: TVenomParam;
begin
  lParam := VenomParam(AOffset);
  if AValue < lParam.Min then
    Result := lParam.Min
  else if AValue > lParam.Max then
    Result := lParam.Max
  else
    Result := AValue;
end;

{ Het AIndex-de deel van een door '|' gescheiden lijst; leeg als die er niet is. }
function ListItem(const AList: string; AIndex: Integer): string;
var
  lI, lStart, lPart: Integer;
begin
  Result := '';
  if (AList = '') or (AIndex < 0) then
    Exit;
  lPart := 0;
  lStart := 1;
  for lI := 1 to Length(AList) + 1 do
    if (lI > Length(AList)) or (AList[lI] = '|') then
    begin
      if lPart = AIndex then
        Exit(Copy(AList, lStart, lI - lStart));
      Inc(lPart);
      lStart := lI + 1;
    end;
end;

function VenomValueNameCount(AOffset: Integer): Integer;
var
  lList: string;
  lI: Integer;
begin
  lList := VenomParam(AOffset).Values;
  if lList = '' then
    Exit(0);
  Result := 1;
  for lI := 1 to Length(lList) do
    if lList[lI] = '|' then
      Inc(Result);
end;

function VenomNoteName(ANote: Integer): string;
begin
  if ANote < 0 then
    ANote := 0;
  Result := cNoteNames[ANote mod 12] + IntToStr(ANote div 12 - 2);
end;

function Signed(AValue: Integer): string;
begin
  if AValue > 0 then
    Result := '+' + IntToStr(AValue)
  else
    Result := IntToStr(AValue);
end;

function VenomValueText(AOffset, AValue: Integer): string;
var
  lParam: TVenomParam;
begin
  lParam := VenomParam(AOffset);
  case lParam.Kind of
    pkList:
      begin
        Result := ListItem(lParam.Values, AValue - lParam.Min);
        if Result = '' then
          Result := IntToStr(AValue);
      end;
    pkOnOff:
      if AValue >= 64 then
        Result := 'ON'
      else
        Result := 'OFF';
    pkRate:
      if (AValue >= Low(cSyncNames)) and (AValue <= High(cSyncNames)) then
        Result := cSyncNames[AValue]
      else
        Result := IntToStr(AValue);
    pkModDest:
      if (AValue >= Low(cDestNames)) and (AValue <= High(cDestNames)) then
        Result := cDestNames[AValue]
      else if (AValue >= 64) and (AValue <= 79) then
        Result := 'MOD' + IntToStr(AValue - 63) + ' AMOUNT'
      else
        Result := IntToStr(AValue);
    pkNote:
      Result := VenomNoteName(AValue);
    pkChar:
      if (AValue >= 32) and (AValue <= 126) then
        Result := Char(AValue)
      else
        Result := ' ';
  else
    if lParam.Center <> 0 then
      Result := Signed(AValue - lParam.Center)
    else if lParam.Min < 0 then
      Result := Signed(AValue)
    else
      Result := IntToStr(AValue);
  end;
end;

function VenomValueFromByte(AOffset: Integer; AByte: Byte): Integer;
begin
  if (VenomParam(AOffset).Min < 0) and (AByte >= $80) then
    Result := Integer(AByte) - 256
  else
    Result := AByte;
end;

function VenomValueToByte(AOffset, AValue: Integer): Byte;
begin
  Result := Byte(AValue and $FF);
end;

end.
