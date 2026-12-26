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

V, l and A can be entered; a new f changes A. V may be up to 1000 cm³, far
more than a mouth has: the mouth cavities of the vowels in VOX have 0.1 to
62 cm³. Everything above 100 cm³ is marked in red as "not realistic": in the
lower plot, below the slider, in the fields and by a note. In the transfer function the
resonator is a lumped element at the end of the back part: compliance of the
cavity, mass of the lips, radiation and wall losses of the model. **To
shape** writes it as two cylinders into the area function.

What large volumes do: the resonance of the cavity itself falls with 1/sqrt(V)
(for /o3/ to 333 Hz at 1000 cm³), far below the second resonance. The search
range then hears only the back part of the tract through a cavity that keeps
the sound inside: from 100 to 1000 cm³ the level falls by 20 to 25 dB. The
loudest second resonance lies below 60 cm³ for all vowels.

Limits: a cavity is a lumped element only if it is short compared with the
wavelength. This holds for the resonance of a large cavity (its size grows
only with the cube root of V, the wavelength with the square root), but not
for the higher frequencies: a sixth of the wavelength equals the edge of a
cube of the volume V at 2150 Hz for 20 cm³, 1260 Hz for 100 cm³ and 580 Hz for
1000 cm³. Above these frequencies the result is only a rough guide, because
standing waves inside the cavity are missing. **To shape** allows a radius of
40 mm as the editor does; for a larger volume the note tells the volume that
was written. For /u/ (3 cm) the second resonance is 6 % higher than with the
same resonator as cylinders. Vowels without a mouth cavity (/i/) give very
small volumes and no useful resonator.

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
