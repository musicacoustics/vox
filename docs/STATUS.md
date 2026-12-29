# State of the project

As of 30 December 2026, after pull requests [#110] and [#115]. This page says what
works, what differs from older versions, which limits are known, and what every
issue means. How it came to this state: [HISTORY.md](HISTORY.md). Update this
page when an issue is opened or solved.

## What works

| Part | State | Details |
|---|---|---|
| Vocal folds (Fold Calc) | multi-mass model with modal, head and falsetto register; flow out of the lungs and into the lungs | [fold-ranges.md](fold-ranges.md) |
| Vocal tract, stairs | cylindrical segments (Kelly-Lochbaum), 24 area functions | |
| Vocal tract, tubes | conical segments, stable for any duration; at most 10 cones by default | [conical-tubes.md](conical-tubes.md) |
| Convolution (VF*VT) and Combi | with stairs and tubes; turbulence noise with stairs only | |
| Variation over time | control files for pressure, tension, mouth opening and fold positions; batch and parameter mode | [parametermode.md](parametermode.md), [format of the control files](../VOX/matlab/examples/control/README.md) |
| Tract editor | resonances at once, search for the strongest one, Helmholtz resonator as mouth cavity | [tract-resonances.md](tract-resonances.md) |
| Displays | mass deflection, phonovibrogram, waves in the vocal tract with the area function, spectrum, spectrogram; drawn while the calculation runs | |
| Tests | 26 tests, run hidden in the background | [tests/README.md](../tests/README.md) |

## Results that differ from older versions

Folds, tract with stairs and Combi with stairs give the same numbers as
before, bit by bit, with the settings of the 20 regression runs. These
results are different:

| Calculation | Difference | Since |
|---|---|---|
| Tract Calc and Combi with tubes | new, stable model instead of one that grew without limit after about 15 ms; the source is no longer about 10 times louder than with stairs | [#65] |
| the same | up to 10 cones instead of 2, 50 ms instead of 20 ms. First resonance of /i/ (heed): 230 instead of 480 Hz; 225 Hz with all points of the area function | [#98] |
| Combi with stairs, vowels 11 to 21 | VOX sets the nearest sample frequency that fits the segments of the vowel; with 22050 Hz these runs stopped with an error before | [#80] |
| Batch mode, second and further runs | pressure and stress start from the set values again; they drifted from run to run | [#75] |
| Fold Calc and Combi with negative pressure | flow into the lungs as the mirror image of the flow out of the lungs; the sign was wrong | [#109] |
| Fold Calc and Combi with a rest width of about 250 µm or more | real instead of complex numbers; with 300 µm the mean flow rises by 2.5 %, the fundamental frequency from 251 to 266 Hz | [#110] |

## Known limits

**Vocal folds**
- No regular ingressive voice: the suction closes the glottis, or the folds
  flutter irregularly ([#108]).
- The falsetto register with the settings of the modal register can stop with
  "Stimmbänder gerissen" (vocal folds torn, `strains.m`).
- No turbulence noise for flow into the lungs.
- Waves that return from the vocal tract do not act on the folds, neither with
  stairs nor with tubes ([conical-tubes.md](conical-tubes.md), section 6.6).

**Vocal tract**
- The walls are rigid. The first formant of close vowels is therefore too low,
  for example 221 instead of 260 Hz for the estimated /y/.
- Stairs with the radiation "all f": one term of the radiation impedance is
  divided by (kd)² instead of kd. /a/ has its first resonance at 882 instead
  of 768 Hz. The default "low f" is not affected ([#113]).
- Combi with stairs uses the default damping, not the value of the field
  "Damping" in the tract editor ([#114]).
- The tube model has no turbulence noise.
- Combi with stairs, vowels 15 to 21: the rate of the tract model is right only
  for vowel 16. The formants of 15, 17 and 18 are up to 3 % too low, those of
  19 (`/o_/`) 15 % too high, those of 20 (`/u_/`) and 21 (`/cy/`) about 3 times
  too high ([#112]). Tract Calc does not have this fault.
- Vowel 20 (`/u_/`) is wrong in every calculation: its data are damaged and
  belong to /i/. The tract editor stops with an error for it ([#116]).
- Tubes: the last section at the lips can be lost. With the default of 10
  segments this happens for `/uu/`, `/o_/` and `/y3/`; the first resonance of
  `/uu/` is 452 instead of 396 Hz ([#117]).
- Tract editor: a click in the left half of a cylinder changes its left
  neighbour; a typed radius is used but not drawn at once; a changed shape is
  lost when you change between stairs and tubes ([#118]).

**Program**
- Combi with an imported area function (`.ror`) stops with an error. The import
  also uses a wrong length of the vocal tract ([#58]).
- After **Load** in the vocal fold panel, Combi calculates the folds again
  instead of using the loaded signal, unless the register button is switched
  off ([#62]).
- The arrow keys step through the vowels in the main window only.

## All issues

61 issues, as of 30 December 2026: 17 open, 44 solved.

### Open

**Faults that wait for a decision,** because the correction changes results or
the intended behaviour is not clear:

| Issue | Topic | Meaning | State |
|---|---|---|---|
| [#112] | Combi with stairs, vowels 15 to 21 | Combi results of the vowels `/i_/`, `/ä_/`, `/a_/`, `/o_/`, `/u_/` and `/cy/` have shifted formants; do not use those of `/o_/`, `/u_/` and `/cy/` | **first priority** for the next improvement (maintainer, 29 December), not now; cause known, correction proposed |
| [#116] | Area data of vowel 20 `/u_/` | the menu entry gives neither /u/ nor /i/, in every calculation; do not use it | cause known; to be decided: data for /u/, or the /i/ data under another name |
| [#117] | Last section at the lips in the tube model | some shapes are 3 to 4 mm too short and end with the wrong lip opening | cause known, correction proposed |
| [#118] | Mouse and fields of the tract editor | you can change another cylinder than intended, and a changed shape is lost between stairs and tubes | cause known |
| [#113] | Stairs with the radiation "all f" | the resonances are wrong, the first one of /a/ is 15 % too high; "low f" is right | cause known, one line in two files |
| [#114] | Field "Damping" and Combi with stairs | a changed damping has no effect in Combi with stairs | to be decided: use the value, or show that it does not apply |
| [#58] | Combi with an imported area function | measured area functions over time (`.ror`) cannot be used in Combi, and their length is wrong | postponed; draft [#61], to be decided: how far the glottis opens before and after the phonation |
| [#62] | Fold Load and Combi | a loaded fold signal is calculated again instead of being used, so a stored voice source cannot simply be combined with another tract | postponed; proposal in draft [#63] |

**Extensions postponed by the maintainer** (label `postponed`; ask before starting):

| Issue | Topic | Meaning | State |
|---|---|---|---|
| [#105] | Ranges in the vocal fold window | the sliders do not show yet what is physiological, as those of the main window do | prepared, literature needed |
| [#106] | Ranges in the tract editor, noise and control files | the same for these fields | prepared, literature needed |
| [#108] | Ingressive voice | with negative pressure air flows into the lungs, but the folds do not vibrate regularly: VOX cannot demonstrate ingressive phonation yet | measurements and ideas in the issue |

**Long-term:**

| Issue | Topic | Meaning | State |
|---|---|---|---|
| [#81] | One function for the time loop of the folds | Fold Calc and Combi would take about half the time | measured in an experiment (branch `experiment-core-loops`), not compared bit by bit |
| [#16] | Automatic tests on GitHub | every pull request would be checked without a person starting the tests; also the basis for the Python port | tests exist and are started by hand |
| [#18] | Structure of the code | global variables, hidden errors and the mixture of calculation and windows make changes risky and the port to Python difficult | continuous |
| [#66] | Tube model with Webster-Lokshin waveguides | more exact wall losses in conical tubes | plan: [tubes-m3](tubes-m3-webster-lokshin.md) |
| [#67] | Tube model with finite differences | an independent calculation to check the tube model against | plan: [tubes-m5](tubes-m5-finite-differences.md) |
| [#4] | Generated files in the repository | keeps the repository small and free of files of single computers | done except for one question: keep the example results in `VOX/matlab/examples/`? |

Not documented and only known to the authors of that time: the meaning of the
columns and the sign of the coordinates in the old `FE*.txt` files
([parametermode.md](parametermode.md), section 6).

### Solved

**Calculation**

| Issue | Meaning | Solved by |
|---|---|---|
| [#28] | Tract Calc with tubes stopped with an error at the first sample | [#45] |
| [#64] | the tube model is stable and uses real cones instead of a staircase | [#65] |
| [#50] | Combi with tubes was about 10 times louder than with stairs | [#65] |
| [#97] | tubes: at most 10 cones and 50 ms by default, so that the resonances are close to those of the area function | [#98] |
| [#49] | Combi with a fold signal from a file stopped with an error | [#59] |
| [#79] | Combi with stairs stopped for vowels 11 to 21 and left VOX locked | [#80] |
| [#77] | the calculations take a fraction of the former time, with identical results | [#78] |
| [#104] | subglottal pressure and active stress show the physiological range; negative pressure is possible and gives the right flow | [#109] |
| [#107] | Fold Calc and Combi gave complex numbers with a wide glottis | [#110] |

**Vocal tract, teaching and displays**

| Issue | Meaning | Solved by |
|---|---|---|
| [#82] | the effect of the lip opening on the resonances is visible at once in the tract editor, with a search for the strongest resonance | [#83] |
| [#84] | the mouth cavity can be studied as Helmholtz resonator (volume, length and area of the neck) | [#85] |
| [#86] | Swedish /y/ as in "ny" from published MRI and X-ray data in the vowel menu | [#90] |
| [#100] | lip opening, area, length and volume can go beyond physiology; the physiological range is marked | [#103] |
| [#101] | the button Resonances displaced the controls of the tract editor | [#102] |
| [#87] | the waterfall plot shows the area function beside the waves | [#91] |
| [#76] | the arrow keys step through the vowels and show the result at once | [#92] |
| [#95] | self-running show `voxdemo` | [#96] |
| [#70] | the 3D view drew the masses wrongly when the folds close | [#71] |
| [#3] | the graphics are readable in the light and the dark theme of MATLAB | [#48] |
| [#14] | the phonovibrogram stopped with an error without negative values | [#31] |

**Control, files and operation**

| Issue | Meaning | Solved by |
|---|---|---|
| [#74] | control files vary pressure, tension and mouth opening over time (vibrato); the parameter mode works | [#75] |
| [#15] | the parameter mode needed a file that was not in the repository | [#38] |
| [#29] | everything VOX writes goes into `out/` | [#73] |
| [#37] | Combicalc after a fold calculation showed "not present" | [#43] |
| [#89] | Break was sometimes ignored in Combi | [#94] |
| [#26] | Break and Quit gave an error or had no effect | [#27] |
| [#88] | error after the tract editor was closed with X | [#93] |
| [#5] | import of WAV files: function that MATLAB removed is replaced | [#32] |
| [#6] | recording: function that MATLAB removed is replaced | [#32] |
| [#7] | export of movies: functions that MATLAB removed are replaced | [#33] |
| [#57] | the time axis of the WAV check plot was wrong | [#60] |
| [#56] | a tract loaded from a file showed another display than the one chosen in the menu | [#60] |
| [#9] | the display "Imp-g" (impedance at the glottis) of a tract from a file read the wrong file | [#20] |
| [#10] | saving a tract result proposed a broken file name | [#31] |
| [#11] | cancelled file dialogs caused errors | [#30], [#38] |
| [#12] | paths work on every operating system | [#60] |
| [#13] | old `.mat` files are converted when they are loaded | [#24] |

**Code and cooperation**

| Issue | Meaning | Solved by |
|---|---|---|
| [#2] | all files in UTF-8, so that umlauts are right everywhere | [#25] |
| [#8] | functions that MATLAB no longer has or recommends are replaced | [#35] |
| [#19] | 33 unused files removed | [#72] |
| [#17] | license, README and citation | [#23] |
| [#51] | rules for work on several computers | [#53] |
| [#54] | the tube test uses the default duration | [#55] |
| [#111] | this documentation | [#115] |

## Tested

| State | MATLAB | Result |
|---|---|---|
| [#110] | R2026a, Windows, hidden | 20 of 20 regression runs bit-identical, 105 controls of the main window without error, 11 further tests of the fold calculation passed |
| [#109] | R2026a, Windows, hidden | 20 of 20 regression runs bit-identical, 105 controls without error, 17 further tests passed. `yydata` was stopped by its time limit in one run, before its first check, and passed when repeated; the cause is unknown |
| [#99] | R2026a, Windows, hidden | 20 of 20 regression runs bit-identical, 105 controls without error, 12 further tests passed; `signals` and `tubestairs` passed for the last time shortly before |

Not tested with the changes of December 2026: R2022b, R2025a, Linux, macOS, the dark theme,
recording and playback, and movie export with a real file.

[#2]: https://github.com/musicacoustics/vox/issues/2
[#3]: https://github.com/musicacoustics/vox/issues/3
[#4]: https://github.com/musicacoustics/vox/issues/4
[#5]: https://github.com/musicacoustics/vox/issues/5
[#6]: https://github.com/musicacoustics/vox/issues/6
[#7]: https://github.com/musicacoustics/vox/issues/7
[#8]: https://github.com/musicacoustics/vox/issues/8
[#9]: https://github.com/musicacoustics/vox/issues/9
[#10]: https://github.com/musicacoustics/vox/issues/10
[#11]: https://github.com/musicacoustics/vox/issues/11
[#12]: https://github.com/musicacoustics/vox/issues/12
[#13]: https://github.com/musicacoustics/vox/issues/13
[#14]: https://github.com/musicacoustics/vox/issues/14
[#15]: https://github.com/musicacoustics/vox/issues/15
[#16]: https://github.com/musicacoustics/vox/issues/16
[#17]: https://github.com/musicacoustics/vox/issues/17
[#18]: https://github.com/musicacoustics/vox/issues/18
[#19]: https://github.com/musicacoustics/vox/issues/19
[#20]: https://github.com/musicacoustics/vox/issues/20
[#23]: https://github.com/musicacoustics/vox/issues/23
[#24]: https://github.com/musicacoustics/vox/issues/24
[#25]: https://github.com/musicacoustics/vox/issues/25
[#26]: https://github.com/musicacoustics/vox/issues/26
[#27]: https://github.com/musicacoustics/vox/issues/27
[#28]: https://github.com/musicacoustics/vox/issues/28
[#29]: https://github.com/musicacoustics/vox/issues/29
[#30]: https://github.com/musicacoustics/vox/issues/30
[#31]: https://github.com/musicacoustics/vox/issues/31
[#32]: https://github.com/musicacoustics/vox/issues/32
[#33]: https://github.com/musicacoustics/vox/issues/33
[#35]: https://github.com/musicacoustics/vox/issues/35
[#37]: https://github.com/musicacoustics/vox/issues/37
[#38]: https://github.com/musicacoustics/vox/issues/38
[#43]: https://github.com/musicacoustics/vox/issues/43
[#45]: https://github.com/musicacoustics/vox/issues/45
[#48]: https://github.com/musicacoustics/vox/issues/48
[#49]: https://github.com/musicacoustics/vox/issues/49
[#50]: https://github.com/musicacoustics/vox/issues/50
[#51]: https://github.com/musicacoustics/vox/issues/51
[#53]: https://github.com/musicacoustics/vox/issues/53
[#54]: https://github.com/musicacoustics/vox/issues/54
[#55]: https://github.com/musicacoustics/vox/issues/55
[#56]: https://github.com/musicacoustics/vox/issues/56
[#57]: https://github.com/musicacoustics/vox/issues/57
[#58]: https://github.com/musicacoustics/vox/issues/58
[#59]: https://github.com/musicacoustics/vox/issues/59
[#60]: https://github.com/musicacoustics/vox/issues/60
[#61]: https://github.com/musicacoustics/vox/issues/61
[#62]: https://github.com/musicacoustics/vox/issues/62
[#63]: https://github.com/musicacoustics/vox/issues/63
[#64]: https://github.com/musicacoustics/vox/issues/64
[#65]: https://github.com/musicacoustics/vox/issues/65
[#66]: https://github.com/musicacoustics/vox/issues/66
[#67]: https://github.com/musicacoustics/vox/issues/67
[#70]: https://github.com/musicacoustics/vox/issues/70
[#71]: https://github.com/musicacoustics/vox/issues/71
[#72]: https://github.com/musicacoustics/vox/issues/72
[#73]: https://github.com/musicacoustics/vox/issues/73
[#74]: https://github.com/musicacoustics/vox/issues/74
[#75]: https://github.com/musicacoustics/vox/issues/75
[#76]: https://github.com/musicacoustics/vox/issues/76
[#77]: https://github.com/musicacoustics/vox/issues/77
[#78]: https://github.com/musicacoustics/vox/issues/78
[#79]: https://github.com/musicacoustics/vox/issues/79
[#80]: https://github.com/musicacoustics/vox/issues/80
[#81]: https://github.com/musicacoustics/vox/issues/81
[#82]: https://github.com/musicacoustics/vox/issues/82
[#83]: https://github.com/musicacoustics/vox/issues/83
[#84]: https://github.com/musicacoustics/vox/issues/84
[#85]: https://github.com/musicacoustics/vox/issues/85
[#86]: https://github.com/musicacoustics/vox/issues/86
[#87]: https://github.com/musicacoustics/vox/issues/87
[#88]: https://github.com/musicacoustics/vox/issues/88
[#89]: https://github.com/musicacoustics/vox/issues/89
[#90]: https://github.com/musicacoustics/vox/issues/90
[#91]: https://github.com/musicacoustics/vox/issues/91
[#92]: https://github.com/musicacoustics/vox/issues/92
[#93]: https://github.com/musicacoustics/vox/issues/93
[#94]: https://github.com/musicacoustics/vox/issues/94
[#95]: https://github.com/musicacoustics/vox/issues/95
[#96]: https://github.com/musicacoustics/vox/issues/96
[#97]: https://github.com/musicacoustics/vox/issues/97
[#98]: https://github.com/musicacoustics/vox/issues/98
[#99]: https://github.com/musicacoustics/vox/issues/99
[#100]: https://github.com/musicacoustics/vox/issues/100
[#101]: https://github.com/musicacoustics/vox/issues/101
[#102]: https://github.com/musicacoustics/vox/issues/102
[#103]: https://github.com/musicacoustics/vox/issues/103
[#104]: https://github.com/musicacoustics/vox/issues/104
[#105]: https://github.com/musicacoustics/vox/issues/105
[#106]: https://github.com/musicacoustics/vox/issues/106
[#107]: https://github.com/musicacoustics/vox/issues/107
[#108]: https://github.com/musicacoustics/vox/issues/108
[#109]: https://github.com/musicacoustics/vox/issues/109
[#110]: https://github.com/musicacoustics/vox/issues/110
[#111]: https://github.com/musicacoustics/vox/issues/111
[#112]: https://github.com/musicacoustics/vox/issues/112
[#113]: https://github.com/musicacoustics/vox/issues/113
[#114]: https://github.com/musicacoustics/vox/issues/114
[#115]: https://github.com/musicacoustics/vox/issues/115
[#116]: https://github.com/musicacoustics/vox/issues/116
[#117]: https://github.com/musicacoustics/vox/issues/117
[#118]: https://github.com/musicacoustics/vox/issues/118
