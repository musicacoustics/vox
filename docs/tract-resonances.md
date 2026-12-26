# Resonances in the tract editor (#82, #84)

Teaching tool in the window "Design of VT area function": change the shape of
the vocal tract, see the transfer function at once, and find the shape with
the strongest resonance. Examples: overtone singing, where the mouth cavity
is tuned to the resonance of the cavity behind the tongue, and vowels between
/u/ and /i/.

## Use

1. Choose a vowel, switch the editor on ("m." next to the vowel) and press
   **Resonances** in the editor.
2. Move the slider: it changes what is selected under **Vary**.
3. **Find maximum** searches the best value for the **Aim** (highest level or
   most energy between two frequencies, or a peak at a target frequency).
   The range starts around the second resonance and ends below the third
   one. Only maxima of the curve within the range count, not the flank of a
   resonance outside; where there is none, the curve has a gap.
4. **Tract Calc** and Combi use the shape of the editor.

| Curve | Meaning |
|---|---|
| grey | original data of the vowel (MRI data for most vowels), stairs model |
| blue | present shape in the model of the editor: stairs (Kelly-Lochbaum) or tubes (cones) |
| green | the same back part of the tract with a Helmholtz resonator as mouth |

Orange marks the lips in the area function and the present value in the lower
plot. The **lower plot** shows how loud the resonance is for every possible
value of what is varied, for example for every lip opening; its highest point
is the best value.

The levels are sound pressures in 1 m distance for the same glottal flow,
relative to the maximum of the original data within the range. The pressure
at the mouth, which Tract Calc shows, is no measure for this: it also rises
when nearly closed lips keep the sound inside.

## Helmholtz resonator

**Helmholtz** takes the resonator from the shape (`voxhelmholtz`):

- cavity: from the tongue constriction (smallest area more than 3 cm above
  the glottis) to the lips; it begins where the area exceeds the geometric
  mean of the constriction and the largest area in front of it
- lips (the neck of the resonator): the last 1 cm, length l. A is the
  equivalent vocal tract area at the lips: a tube of the area A and the
  length l has the same acoustic mass as the lips
- f = c/(2 pi) sqrt(A/(V (l + D r))), r = sqrt(A/pi), D = 1 for the radiation
  "low f" of VOX, 8/(3 pi) for "all f" (piston in a wall)

V, l and A can be entered; a new f changes A. In the transfer function the
resonator is a lumped element at the end of the back part: compliance of the
cavity, mass of the lips, radiation and wall losses of the model. **To
shape** writes it as two cylinders into the area function.

Limits: a cavity is a lumped element only if it is short compared with the
wavelength. **To shape** allows a radius of 40 mm as the editor does; a note
tells it if this limits the shape. For /u/ (3 cm) the second resonance is 6 % higher than with the
same resonator as cylinders. Vowels without a mouth cavity (/i/) give very
small volumes and no useful resonator.

## Ranges: what a mouth can do, and what would need other means

Slider, search and "Play" go far beyond physiology. These parts are red in the
lower plot and below the slider, such values are red, and a note tells the
physiological range. Without the check mark **beyond physiology** everything
keeps to the physiological range. All limits are in `voxrange`.

| Property | physiological | whole range | Basis of the physiological limits |
|---|---|---|---|
| lip opening, area A | 0.1 to 30 cm² | 0.01 to 50 cm² | strongest lip rounding l/A = 8 cm⁻¹, 0.125 cm² for lips of 1 cm [1]; mouths of classical singers 7 to 27 cm², belting 12 to 31 cm², estimated from pictures [2]; sopranos on high notes about 10, some more than 11 cm² [3]. 50 cm² is the radius of 40 mm that the editor allows |
| length l | 5 to 25 mm | 1 to 100 mm | lip section of 10 mm [1]; the limits for retracted and protruded lips are **estimated**. Longer: a tube at the lips |
| volume V | up to 100 cm³ | 0.1 to 1000 cm³ | the vowels of VOX have up to 62 cm³; men hold 71 ± 15 ml of water in the mouth [4]. No lower limit: the tongue can close up to the lips |

1. G. Fant, M. Båvegård: Parametric model of VT area functions: vowels and consonants, TMH-QPSR 38(1), 1997, 1-20
2. I. Titze, A. Worley, B. Story: Source-vocal tract interaction in female operatic singing and theater belting, J. Singing 67(5), 2011, table 1
3. M. Garnier, N. Henrich, J. Smith, J. Wolfe: Vocal tract adjustments in the high soprano range, J. Acoust. Soc. Am. 127(6), 2010, 3771-3780
4. W. Nascimento, R. Cassiani, R. Dantas: Gender effect on oral volume capacity, Dysphagia 27(3), 2012, 384-389, doi:10.1007/s00455-011-9379-4

Good examples, resonances in Hz (stairs, small losses), the shifted ones in bold:

| Vowel, property | lowest value | lower physiological limit | upper physiological limit | highest value |
|---|---|---|---|---|
| /a/, lip opening | 0.01 cm²: **78**, 938 | 0.1 cm²: **234**, 946 | 30 cm²: **822**, 1278 | 50 cm²: **826**, 1318 |
| /u/, volume V | 0.1 cm³: 270, **2418** | (none) | 100 cm³: 254, **434** | 1000 cm³: 118, **298** |
| /u/, length l | 1 mm: 282, **1786** | 5 mm: 278, **1402** | 25 mm: 250, **894** | 100 mm: 190, **634** |
| /y1/ (ny), area A | 0.01 cm²: 86, **890** | 0.1 cm²: 186, **1246** | 30 cm²: 242, **2638** | 50 cm²: 242, **2638** |

So most of the shift lies within physiology. Openings above 10 cm² change
little (/a/: 798 to 826 Hz); small openings, long lips and large volumes move the resonance of the
mouth cavity down without a limit. For the overtone vowels /o2/ to /o4/ the
resonance that is searched belongs to the back part of the tract: with the lip
opening its frequency changes only by some 10 Hz, its level by up to 40 dB.

How far the resonator model holds beyond physiology:

- The resonance of a large cavity: well. Its size grows only with the cube root
  of V, its wavelength with the square root.
- Higher frequencies: only as a rough guide, because standing waves inside the
  cavity or a tube are missing. A sixth of the wavelength equals the edge of a
  cube of the volume V at 1260 Hz for 100 cm³ and at 580 Hz for 1000 cm³, and a
  length of 100 mm at 580 Hz.
- From 100 to 1000 cm³ the second resonance becomes about 20 to 25 dB weaker; its
  loudest volume lies below 60 cm³ for all vowels.

Best lip opening of the overtone vowels (level against the original data):

| Vowel | Lip opening | Resonance | Gain |
|---|---|---|---|
| /o1/ | 1.0 cm² (was 11.4) | 1290 Hz | +8.0 dB |
| /o2/ | 3.1 cm² (was 7.7) | 1542 Hz | +5.4 dB |
| /o3/ | 2.7 cm² (was 8.9) | 1654 Hz | +7.6 dB |
| /o4/ | 5.7 cm² (was 9.7) | 1954 Hz | +2.0 dB |

/o3/ with the Helmholtz resonator: A = 2.4 cm², 1655 Hz, +7.6 dB.

## Vowel /yy/: Swedish "y" as in "ny", estimated

There were no area data for this vowel. The area function (`areadata`, case
22) is an **estimate, not a measurement**: /ii/ of Story et al. with narrower
lips (0.67 cm²) and 8 mm longer, changed as little as possible until the
resonances agree with the mean formants of 24 male speakers (G. Fant, G.
Henningsson, U. Stålhammar: Formant frequencies of Swedish vowels, STL-QPSR
4/1969, table I-B-1).

| | F1 | F2 | F3 | F4 |
|---|---|---|---|---|
| published | 260 | 2060 | 2675 | 3310 Hz |
| model | 221 | 2060 | 2672 | 3333 Hz |

F1 was not fitted closely: the walls of the model are rigid, which lowers a
low first formant. Many shapes give the same formants; lip openings from 0.4
to 0.9 cm² with 4 to 12 mm longer lips fit equally well.

## Vowel /yy/ from published measurements

Two more entries of the vowel menu hold measured shapes (#86); the estimate
above is /y1/ (ny, est.), 22. Nothing was
fitted; the published sections were only resampled to the spacing of the other
vowels (3.97 mm, mean of the logarithm of the area).

| Menu | Source | Length | Constriction | Lips |
|---|---|---|---|---|
| /y2/ (ny, MRI), 23 | C. Ericsdotter: Articulatory-Acoustic Relationships in Swedish Vowel Sounds, thesis, Stockholm University 2005, appendix E5: one man, areas perpendicular to the midline ("CE"), geometric mean of the tokens DM30y and DM41y | 18.3 cm | 0.22 cm² | 1.16 cm² |
| /y3/ (ny, X-ray), 24 | G. Fant: Swedish vowels and a new three-parameter model, TMH-QPSR 42(1), 2001, 43-49: one man, read from the curve in figure 4, ±0.15 cm² | 19.0 cm | 0.68 cm² | 4.37 cm² |

| | F1 | F2 | F3 |
|---|---|---|---|
| MRI, stairs model | 194 | 2098 | 2636 Hz |
| the same man, spoken (mean of both tokens) | 222 | 2089 | 2483 Hz |
| X-ray, stairs model | 238 | 1888 | 2758 Hz |
| X-ray, calculated by Fant (read from figure 2) | 275 | 1800 | 2665 Hz |
| the same man, spoken (read from figure 2) | 300 | 1870 | 2360 Hz |

F1 is too low because the walls of the model are rigid. The areas of the MRI
data perpendicular to the midline are calculated by the author from measured
distances with equations fitted to the measured areas of the same speaker; the
tube of 2 cm above the glottis has a fixed area (0.88 cm²). Fant writes that
the lip opening of the X-ray picture is unusually large.

## Calculation

`voxtracttransfer` works in the frequency domain. For the stairs it uses the
equations of `voctract` with every delay replaced by exp(-j 2 pi f dt); the
result equals the spectrum of Tract Calc (deviation below 1e-13). The tubes
are cones with spherical waves and the wall losses of `ctim2`; the formants
agree within 0.6 %. Tests: `voxtest_tractvary`, `voxtest_helmholtz`.

Known fault of Tract Calc with stairs and the radiation "all f": `voctract`
divides the mass part of the piston impedance by (kd)² instead of kd (compare
`coneprepare` and `initract`). /a/ then has its first resonance at 882 instead
of 768 Hz. The blue and grey curves show the same fault, because they follow
Tract Calc; the resonator uses the correct impedance.
