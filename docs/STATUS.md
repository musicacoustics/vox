# State of the project

As of 29 December 2026, after pull request #110. This page says what works,
what differs from older versions, which limits are known and which tasks are
open. How it came to this state: [HISTORY.md](HISTORY.md). Update this page
when a task listed here is finished.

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
| Tract Calc and Combi with tubes | new, stable model instead of one that grew without limit after about 15 ms; the source is no longer about 10 times louder than with stairs | #65 |
| the same | up to 10 cones instead of 2, 50 ms instead of 20 ms. First resonance of /i/ (heed): 230 instead of 480 Hz; 225 Hz with all points of the area function | #98 |
| Combi with stairs, vowels 11 to 21 | VOX sets the nearest sample frequency that fits the segments of the vowel; with 22050 Hz these runs stopped with an error before | #80 |
| Batch mode, second and further runs | pressure and stress start from the set values again; they drifted from run to run | #75 |
| Fold Calc and Combi with negative pressure | flow into the lungs as the mirror image of the flow out of the lungs; the sign was wrong | #109 |
| Fold Calc and Combi with a rest width of about 250 µm or more | real instead of complex numbers; with 300 µm the mean flow rises by 2.5 %, the fundamental frequency from 251 to 266 Hz | #110 |

## Known limits

**Vocal folds**
- No regular ingressive voice: the suction closes the glottis, or the folds
  flutter irregularly (#108).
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
  of 768 Hz. The default "low f" is not affected (#113).
- Combi with stairs uses the default damping, not the value of the field
  "Damping" in the tract editor (#114).
- The tube model has no turbulence noise.
- Combi with stairs, vowels 15 to 21: the rate of the tract model is right only
  for vowel 16. The formants of 15, 17 and 18 are up to 3 % too low, those of
  19 (`/o_/`) 15 % too high, those of 20 (`/u_/`) and 21 (`/cy/`) about 3 times
  too high (#112). Tract Calc is not affected.

**Program**
- Combi with an imported area function (`.ror`) stops with an error (#58).
- After **Load** in the vocal fold panel, Combi calculates the folds again
  instead of using the loaded signal, unless the register button is switched
  off (#62).
- The arrow keys step through the vowels in the main window only.

## Open tasks

**Postponed by the maintainer** (label `postponed`; ask before starting):

| Issue | Topic | State |
|---|---|---|
| #58 | Combi with an imported area function | draft #61; to be decided: how far the glottis opens before and after the phonation |
| #62 | Fold Load: use the loaded signal or calculate again | proposal in draft #63; to be decided |
| #105 | ranges of the sliders in the vocal fold window | prepared, literature needed |
| #106 | ranges of the fields in the tract editor, noise and control files | prepared, literature needed |
| #108 | regular ingressive voice | measurements and ideas in the issue |

**Faults that wait for a decision,** because the correction changes results:
#112, #113 and #114 (see the known limits above).

**Long-term:**

| Issue | Topic |
|---|---|
| #81 | merge the scripts of the time loop into one function; halves the calculation time in an experiment (branch `experiment-core-loops`) |
| #16 | tests on GitHub after every change (CI); the regression runs exist |
| #18 | global variables, `try` without `catch`, calculation and windows interleaved |
| #66, #67 | two further tube models, as improvement and as independent reference |
| #4 | keep or remove the example results in `VOX/matlab/examples/` |

Not documented and only known to the authors of that time: the meaning of the
columns and the sign of the coordinates in the old `FE*.txt` files
([parametermode.md](parametermode.md), section 6).

## Tested

| State | MATLAB | Result |
|---|---|---|
| #110 | R2026a, Windows, hidden | 20 of 20 regression runs bit-identical, 105 controls of the main window without error, 11 further tests of the fold calculation passed |
| #109 | R2026a, Windows, hidden | 20 of 20 regression runs bit-identical, 105 controls without error, 17 further tests passed. `yydata` was stopped by its time limit in one run, before its first check, and passed when repeated; the cause is unknown |
| #99 | R2026a, Windows, hidden | 20 of 20 regression runs bit-identical, 105 controls without error, 12 further tests passed; `signals` and `tubestairs` passed for the last time shortly before |

Not tested with the changes of December 2026: R2022b, R2025a, Linux, macOS, the dark theme,
recording and playback, and movie export with a real file.
