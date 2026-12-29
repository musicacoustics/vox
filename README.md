# VOX – a physical model of the human voice

VOX simulates human voice production in MATLAB. It combines a multi-mass model of
the vocal folds with a model of the vocal tract and computes them separately,
convolved, or coupled in the time domain. A graphical user interface lets you set
the parameters, run the simulations, and look at and listen to the results.

VOX was developed from 1999 at RWTH Aachen University and is being revived and
modernised at the Detmold University of Music (Music Acoustics).

## Features

- **Vocal folds:** multi-mass model with modal, head and falsetto register;
  interactive editor for the fold configuration; subglottal pressure and vocalis
  stress as main parameters, with marked physiological ranges and negative
  pressure for flow into the lungs (`docs/fold-ranges.md`)
- **Vocal tract:** 24 area functions (vowels, overtone singing, Swedish /y/ from
  published MRI and X-ray data), computed as stair segments or conical tube
  segments; transfer function and input impedance
- **Tract editor:** change the area function and see the resonances at once,
  search for the strongest one, use a Helmholtz resonator as mouth cavity
  (`docs/tract-resonances.md`)
- **Coupling:** convolution of fold and tract signals, or simultaneous ("combi")
  calculation including trachea, glottal interaction and turbulence noise
- **Batch and parameter modes** for series of simulations; **control files**
  that vary subglottal pressure, vocal fold tension, mouth opening and the
  positions of the vocal folds over time (e.g. a vibrato), written by hand
  or by other programs (`VOX/matlab/examples/control/`)
- **Output:** time signal, spectrum, spectrogram, mass deflection,
  phonovibrogram, waves in the vocal tract beside the area function, WAV and
  movie export
- **Show:** `voxdemo` runs through the features by itself, with large captions
  in English or German

## Status

The code base dates from 1999–2023 and was cleaned up for current MATLAB releases
in November and December 2026. Removed MATLAB functions have been replaced, the
tube model of the vocal tract is stable, and the calculations take a fraction of
the former time with identical results.

[docs/STATUS.md](docs/STATUS.md) lists what works, which results differ from
older versions, the known limits and all issues with their meaning. Read it before you use
results of VOX in a publication. Problems are tracked in the
[issues](https://github.com/musicacoustics/vox/issues).

## Requirements

- MATLAB R2022b or newer. The changes of December 2026 were tested with R2026a
  only, earlier ones also with R2022b and R2025a
- Signal Processing Toolbox (`decimate`, `resample`, `fftfilt`)

## Getting started

```
git clone https://github.com/musicacoustics/vox.git
```

In MATLAB:

```matlab
cd vox/VOX/matlab
vox
```

VOX stays in this folder. Everything it writes (results, WAV exports, movies,
session files) goes into the subfolder `out/`, which git ignores; the save and
load dialogs start there. Results of older VOX versions that are still next to
`vox.m` are moved into `out/` at the start. Example results are in `examples/`.

1. Choose the operation mode in the **Input** menu (upper right): Folds, Tract,
   VF*VT or Combi. VOX shows a result of this mode that was calculated before, if
   there is one. It also sets **Duration of signal** (upper left) to the default
   of the mode: 200 ms for Folds and Combi, 20 ms for Tract
   (50 ms with tubes, which also get at most 10 segments). Loading files and
   changing the configuration (checkboxes, register, vowel) keep the duration.
2. Set the parameters and start the calculation:
   - Folds: **Calc** in the vocal fold panel
   - Tract: **Calc** in the vocal tract panel
   - VF*VT: both, then the convolution is shown
   - Combi: **Combicalc** (the Calc buttons are disabled in this mode)
3. **Quit** stops a calculation without saving, **Break** stops it and keeps the
   results.

More to try:

- **Compare vowels:** click the list of vowels, then step through it with the
  arrow keys up and down. The results that exist are shown at once.
- **Watch the waves:** choose *waterfall* instead of *no graphs* in the vocal
  tract panel and press **Calc**. The window shows the area function on the left
  and the pressures along the vocal tract over time.
- **Shift a resonance:** switch on *m.* next to the vowel to open the tract
  editor and press **Resonances**.
- **Vibrato:** choose Folds or Combi, switch on *Control* and choose
  `vibrato_ptg.txt` in the list below.
- **See everything run by itself:** `voxdemo`, or `voxdemo(Language="de")` with
  German captions. It works on a copy; your results do not change.

After an update of the files, type `clear functions` before `vox`, otherwise
MATLAB may use the old ones.

## Documentation

| Document | Content |
|---|---|
| [docs/STATUS.md](docs/STATUS.md) | state of the project: what works, changed results, known limits, all issues with their meaning |
| [docs/HISTORY.md](docs/HISTORY.md) | origin, earlier versions, what changed when |
| [docs/fold-ranges.md](docs/fold-ranges.md) | subglottal pressure and active stress: physiological ranges, flow into the lungs |
| [docs/tract-resonances.md](docs/tract-resonances.md) | resonances and Helmholtz resonator in the tract editor, data of the Swedish /y/ |
| [docs/conical-tubes.md](docs/conical-tubes.md) | tube model: theory, implementation, literature |
| [docs/parametermode.md](docs/parametermode.md) | parameter mode, control files and batch mode |
| [examples/control/README.md](VOX/matlab/examples/control/README.md) | format of the control files |
| [examples/README.md](VOX/matlab/examples/README.md) | example results and the names of the result files |
| [tests/README.md](tests/README.md) | the tests and how to run them |
| [tubes-m3](docs/tubes-m3-webster-lokshin.md), [tubes-m5](docs/tubes-m5-finite-differences.md) | plans for two further tube models |

## Contributing

Contributions are welcome, also from students.

- Start with an issue, work on a branch and open a pull request. The template
  asks for a test report. `main` accepts changes only through pull requests.
- Small, focused changes are easiest to review.
- Changes to numerical or physical behaviour must be checked against reference
  results.
- The test suite in [tests/](tests/README.md) runs hidden in the background:
  `matlab -noFigureWindows -batch "cd tests; runvoxtests"`. It compares a change
  with `main` (Code Analyzer, bit-identical regression runs, GUI sweep, tube model);
  22 further tests cover single features.

Recommended setup: VS Code with the MATLAB extension, connected to MATLAB, and
optionally an AI coding agent (Claude Code or GitHub Copilot) via the MATLAB
Agentic Toolkit. The rules for agents are in [CLAUDE.md](CLAUDE.md) and
[AGENTS.md](AGENTS.md).

## History

See [docs/HISTORY.md](docs/HISTORY.md) for the origin of VOX, earlier versions,
the Java port and the modernisation since November 2026.

## Citation

If you use VOX in your work, please cite it as described in
[CITATION.cff](CITATION.cff) (GitHub shows a "Cite this repository" button).

## License

VOX is free software under the GNU General Public License, version 3 or later;
see [LICENSE](LICENSE).

Copyright (c) 1999–2026 Malte Kob

## Contact

Malte Kob, Detmold University of Music (Music Acoustics),
[ORCID 0000-0002-9159-2712](https://orcid.org/0000-0002-9159-2712)
