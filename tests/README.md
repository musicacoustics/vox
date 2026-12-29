# VOX tests

Tests for VOX (`VOX/matlab`). They run **hidden and in the background** and do not change the repository.

## Requirements

- MATLAB **R2025a or newer** (`runvoxtests` stops on older releases)
- Signal Processing Toolbox (as VOX itself)
- `git` on the path (for the baseline; without it the comparisons are skipped)

## Running

From a shell, in the background, without any window:

```
matlab -noFigureWindows -batch "cd tests; runvoxtests"        % Windows
matlab -nodisplay -batch "cd tests; runvoxtests"              % Linux, macOS
```

or from MATLAB: `cd tests`, then `runvoxtests`. The MATLAB session that calls it waits, but every test runs in its own new MATLAB process of the same release, started with `-batch` and `-noFigureWindows` (Windows) or `-nodisplay` (Linux, macOS). VOX opens many windows and waitbars; without these options they appear on the screen and block the computer.

```matlab
runvoxtests                                   % all tests, baseline: git branch main
runvoxtests('Tests', {'regression'})          % only some tests
runvoxtests('Baseline', 'origin/main')        % other git ref
runvoxtests('Baseline', '')                   % no comparison
runvoxtests('Tests', {'regression'}, 'Groups', {'shapes'})   % some groups of the regression runs
r = runvoxtests;  [r.passed]                  % results as struct array
```

VOX saves its results into its own folder (`VOX/matlab/out/`), so every test works on a copy of `VOX/matlab` in `tempdir/voxtests/<date_time>/`. The logs are kept there too.

The tests are independent of each other. To save time, start several `runvoxtests` with different `Tests` (or `Groups`) at the same time, each with its own `WorkDir`; about three at once on a computer with 6 cores, because hidden figures also load the processor.

## Tests

| test | checks | pass when |
|---|---|---|
| `codeanalyzer` | `checkcode` of the `.m` files in `VOX/matlab` that differ from the baseline (also uncommitted and new files) | no message ID occurs more often than on the baseline |
| `demo` | the self-running show `voxdemo` once, with short pauses (#95, `voxtest_demo`) | no error, pictures saved, files in the VOX folder unchanged |
| `regression` | runs with the default settings: fold 30 ms, tract (stairs) 20 ms, combi (stairs) 30 ms; short runs (#77): head and falsetto register, rest positions 1 to 7 with different widths at both ends, mass display, display of the signals (GRON), external force, combi with feedback of folds and tract, 1500 steps of `tractsig` with a changing area function; on the change and on the baseline (`voxtest_regression`) | `y`, `z`, `Fs`, `figdata` (contact forces, impulses, phonovibrogram), glottal area and combi signals bit-identical |
| `guisweep` | the callback of every control of the main window: popups with every entry, radio buttons on/off, push buttons, sliders, edits (`voxtest_guisweep`); file dialogs and message boxes are replaced by the stubs in `stubs/` (cancel); not: play, record | no error that does not also occur on the baseline |
| `vowelkeys` | arrow keys in the main window (#76): the `KeyPressFcn` of the vowel popup and the buttons, called as MATLAB does (`voxtest_vowelkeys`); the behaviour of MATLAB's own list needs a visible window and is not tested | every key chooses the next or previous vowel with its own area function and draws its result; nothing beyond the first and last vowel or during a calculation; fast keys: the last vowel is drawn |
| `tubes` | conical tube model (`ctim2`, `coneprepare`, `conestep`, #64): passivity of 300 random tubes; accuracy of 100 ms impulse responses against a frequency-domain reference (exact lossless cones, lossy cylinders, lossy cones as a fine staircase; radiation 1 and 2 of the stairs model); 2 s without wall losses (4 geometries); 20 ms with losses (40 random geometries); combi interface over 1 s (`voxtest_tubes`) | scattering matrix norm ≤ 1, formants within 1 % (lossy cones 1.5 %), median level < 0.5 dB, energy does not grow, last 2 ms at least 20 dB below the maximum, periodic steady state, source and `pin_gl_ac` as `tractsig` |
| `tubestairs` | GUI, vowel /a/, tubes through all points of the radius vector against stairs: tract without wall losses (200 ms) and with the default damping of each model (50 ms); tubes with the default of 2 cones; combi 30 ms with both (`voxtest_tubestairs`) | formants below 4 kHz within 4 %, levels within 3 dB without wall losses, combi peaks within a factor 2, `Infold.pin_gl_ac` set |
| `closededitor` | another vowel after the tract editor was closed with the X of its window, stairs and tubes (#88, `voxtest_closededitor`) | no error, the switch "m." is off, the stored result and the own area function are loaded; with the editor open the switch stays on |
| `tubes` | conical tube model (`ctim2`, `coneprepare`, `conestep`, #64): passivity of 300 random tubes; accuracy of 100 ms impulse responses against a frequency-domain reference (exact lossless cones, lossy cylinders, lossy cones as a fine staircase; radiation 1 and 2 of the stairs model); 2 s without wall losses (4 geometries); 50 ms with losses (40 random geometries); combi interface over 1 s (`voxtest_tubes`) | scattering matrix norm ≤ 1, formants within 1 % (lossy cones 1.5 %), median level < 0.5 dB, energy does not grow, last 2 ms at least 20 dB below the maximum, periodic steady state, source and `pin_gl_ac` as `tractsig` |
| `tubestairs` | GUI, vowel /a/, tubes through all points of the radius vector against stairs: tract without wall losses (200 ms) and with the default damping of each model (50 ms); tubes with the default of 2 cones; combi 30 ms with both (`voxtest_tubestairs`) | formants below 4 kHz within 4 %, levels within 3 dB without wall losses, combi peaks within a factor 2, `Infold.pin_gl_ac` set |
| `tubedefaults` | defaults of Tract Calc with tubes (#97, `voxtest_tubedefaults`): Tubes chosen, tract editor opened, button Defaults, old result loaded, values typed | 50 ms and 10 segments are proposed; a loaded result does not change them; typed values apply to the calculation and to other vowels; stairs 20 ms, Combi keeps its duration; Tract Calc with 10 segments for every vowel is finite and decays |
| `plotmass3d` | 3D view of the window "Deflection of masses" (`testfill`, #70): seven positions of mucosa and vocalis (open, closed, over the midline, sunk, beside, with offsets), drawn new and as update; Fold Calc 10 ms with graphics (`voxtest_plotmass3d`) | no vertex at x < 0, full medial faces, front faces without overlap, visible mucosa front = its box minus the vocalis box, no error |
| `outfolder` | output folder `out/` (#29): files of an older VOX next to `vox.m` (result, `last_filename`, `recorded`, WAV, CSV, an identical and a different copy of a file in `out/`) at the start; Fold Calc, Tract Calc, VF*VT, Combicalc, background, WAV export, movie dialog, Fold Load and Tract Load of `examples/`, `*.mat` input, LastRec, parameter mode (`voxtest_outfolder`) | old files moved (identical copy removed, different one kept, nothing overwritten); results written to and shown from `out/`; dialogs start in `out/`; no file outside `out/` new or changed |
| `control` | control files (#74): reading (column names, old FE file, broken files); Combi 30 ms with a constant file, with vibrato of pressure, tension and mouth opening, with `FE005…txt` and `adduction.txt`; mouth opening with tubes; checkbox *Control* and its list; Combi without control afterwards (`voxtest_control`) | constant file bit-identical, values per sample as interpolated from the file, result changes with a vibrato, pressure, tension, positions and area function back afterwards, FE time in s and mm → µm, clear errors, result without control bit-identical to the first |
| `paramode` | parameter mode (#74): two profiles (vowel /a/; vowel /aa/ with pressure vibrato and 1100 Pa), *save settings*, *start*, a profile of an older version with `parametermode('run', file)`, *refresh*, *load* with a `.txt` (`voxtest_paramode`) | *save* calculates nothing and later Combicalcs add no profile; every `out/para_<file>_<n>.mat` bit-identical to a Combicalc of its settings; old profile runs; refresh sets vowel, control file and pressure |
| `batch` | variation over time in Fold Calc and Combi (#74): batch window (periodic 50 Hz, 10 %, stress, pressure, tract) with Fold Calc 60 ms and Combi 30 ms, fold display (GRON), Fold Calc with a pressure vibrato file and a mouth file (`voxtest_batch`) | Fold Calc: pressure and tension vary within ±10 %, tract ignored with a message; Combi: pressure modulated; both: result changes, values back afterwards, second run bit-identical (no drift); control file followed, mouth ignored with a warning; without batch/control afterwards bit-identical to the first runs |
| `break` | Break in Fold Calc (with and without mass display), Combi and Tract Calc, Quit in Fold Calc, called by a timer during a long calculation (#77, `voxtest_break`) | stopped within 1 s; result = beginning of a complete calculation, matrices in `figdata` with one row per calculated sample; no new result after Quit; Combi: a Break directly before the fold step stops after this sample (#89) |
| `combirate` | Combi with stairs for vowels whose segments have another length (1, 11, 15, 1), `voxcombirate` alone (#79, `voxtest_combirate`) | no error; suitable sample frequency set and shown, the chosen one comes back; finite signals, vowel 1 unchanged |
| `tractvary` | resonances in the tract editor: `voxtracttransfer` against Tract Calc (stairs) and `ctim2` (tubes), estimated vowel /yy/, lip opening, search, original shape, Tract Calc and Combi with the open panel, layout of the window after opening and closing the panel (#82, #101, `voxtest_tractvary`) | same spectrum as Tract Calc; only the last 1 cm changes; no lip opening of a scan is better than the one found; resonances of /yy/ within 2 % of the published formants |
| `helmholtz` | mouth cavity as Helmholtz resonator in the tract editor: `voxhelmholtz`, resonator in `voxtracttransfer`, fields, search, "To shape", ranges beyond physiology and their marks (#84, #100, `voxtest_helmholtz`) | maximum of the transfer function at the calculated frequency; same resonances as cylinders within 8 %; no value of a scan is better than the one found; volume and acoustic mass kept |
| `ranges` | subglottal pressure and active stress in the main window (#104): scales, marks beyond physiology, typed numbers and text, values of control files, parameter profile; `voxflow`/`press` with negative pressure; Fold Calc and Combi 30 ms with -800 Pa (`voxtest_ranges`) | flow into the lungs is the mirror image of the flow out of the lungs (1e-9) and real; notes and colours as in `voxrange`; invalid text keeps the previous value; results real and finite |
| `wideglottis` | Fold Calc 20 ms with rest widths of 250 and 500 µm and 800 and -800 Pa, Combi 10 ms with 500 µm (#107, `voxtest_wideglottis`) | all samples real and finite, flow in the direction of the pressure |
| `yydata` | Swedish /yy/ from published MRI and X-ray data (vowels 23 and 24): menu, dimensions, resonances, Tract Calc, Combi, tract editor (#86, `voxtest_yydata`) | F2 within 3 % and F3 within 8 % of the formants of the MRI speaker; within 8 % of the values Fant calculated from the X-ray data |
| `waterfall` | waterfall plot during Tract Calc and Combi (stairs, tubes), `voxwaterfall` alone (#77, `voxtest_waterfall`); area function beside the curves (#87) | same results with and without the plot; each part normalized to its own maximum, axes with the right pressures (Pa), colours with the right levels (dB SPL); the plot after the calculation (also after Break) shows all samples and is drawn within 2 s; one window for the last result and the next calculation; every section of the area function has the area of the calculation and the height of its curves, also when the shape changes during the calculation |
| `wavevowel` | another vowel in the main window while the wave window is open (#87, `voxtest_wavevowel`): stairs, tubes; Tract, Fold, convolution, Combi | the window shows the area function of this vowel at once and its curves if there is a result (also of older versions), otherwise a note, never the curves of another vowel; the main window stays the current one; a closed window stays closed |
| `signals` | windows "Sound pressure during calculation" and "Vortex generation" (GRON) in Fold Calc and Combi, `voxsignals` and `voxvortexplot` alone (#77, `voxtest_signals`) | same results with and without GRON; values inside the axes and large enough to be seen; all samples after the calculation, also after Break |

Calculation times: `voxbenchmark(voxdir)` measures Fold Calc, Combi and Tract Calc, `voxbenchmark(voxdir, 'graphics')` Fold Calc with the mass display (in a MATLAB with visible windows), `voxbenchmark(voxdir, 'profile')` lists the functions with the largest self time. No pass/fail; compare two versions on the same computer.

Further tests of a change: a function `voxtest_<name>(voxdir)` in this folder that prints `RESULT PASS ...` or `RESULT FAIL ...` as its last line and exits with `exit(1)` on failure; run it with `runvoxtests('Tests', {'<name>'})`.

## Known results

- On `main` (November 2026) the GUI sweep finds one error: Combi with fold data from a file (register 0) uses `PARFOLD.var.flow` of an empty `PARFOLD` (`combicalc.m`).
- Not covered: real mouse actions in axes (tract and fold editors), audio devices, movie export with a real file name.
