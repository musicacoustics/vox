# History of VOX

This document records where VOX comes from, which earlier versions exist, the
state of the code when it was revived in November 2026, and what has changed since.
The present state is in [STATUS.md](STATUS.md).

## Timeline

| Period | What happened |
|---|---|
| 1999–2001 | VOX written by Malte Kob at RWTH Aachen University (Department of Phoniatrics, Pedaudiology and Communication Disorders) as part of the doctoral research on physical modelling of the singing voice (thesis 2002). Students contributed individual functions in their theses (student research projects and diploma theses). |
| 2005–2009 | Development in a Subversion repository at RWTH Aachen. |
| 2008–2009 | Java port "JVOX" started by a further staff member (see below). |
| 2010–2015 | Further development; a snapshot from 2010/2011 with 91 m-files exists. The installation notes (`readme.txt`) date from 2015, Detmold. |
| 2018–2023 | Changes to the vocal tract (tube model) in 2018, to the fold editor and the GUI in 2023. |
| March 2025 | Upload to github.com/voiceresearch/models (code state of May 2023), during the maintainer's time at the mdw – University of Music and Performing Arts Vienna. |
| July 2026 | An automated modernisation attempt on a local copy broke several files (see below). These changes were discarded. |
| November 2026 | Analysis of all known versions, import into github.com/musicacoustics/vox, working environment and issue list set up; clean-up for current MATLAB releases, stable tube model. |
| December 2026 | Faster calculations and displays, control files, resonances in the tract editor, Swedish /y/, physiological ranges, flow into the lungs. |

## Earlier versions

The following versions were found and compared in November 2026. They are kept in
the maintainer's archive and are not part of this repository.

- Subversion working copies from RWTH Aachen: an older trunk (2005–2008) and the
  last working copy (February 2009)
- A snapshot of 2010/2011 (91 m-files)
- The upload of March 2025 (92 m-files), which is the first commit of this repository
- A local working version of July 2026, damaged by the automated patch session

89 of the 92 m-files of the 2025 upload are identical to the latest local version.
The 2025 upload contains the only clean copy of `siggi.m` and is therefore the
baseline for all further work.

## The Java port (JVOX)

In 2008–2009 a Java port was started with a modular architecture: lung, glottis,
vocal tract and mouth as exchangeable sub-models with a common time-step interface,
and a Swing GUI. Only the vocal folds were implemented in substance, as a new
three-dimensional multi-mass model, with open points (glottal gap, intersections of
masses, signs of the tension forces). The vocal tract and the radiation at the mouth
remained empty stubs and the main solver loop was commented out. JVOX never became
a runnable complete model and was not compared with the MATLAB results. Its
architecture is a useful template for a future port; its code is not part of this
repository.

## The July 2026 patch session

An automated attempt to modernise a local copy changed `vox.m`, `combicalc.m`,
`siggi.m` and added `safe_contains.m`. It left `safe_contains.m` as a single line
with literal `\n` characters (a syntax error), removed an `end` in `combicalc.m`
(the coupled simulation no longer ran), replaced several removed MATLAB functions
only halfway and added colour overrides for the GUI. None of these changes affected
the physics. They were discarded; the modernisation is being redone step by step
through the issues of this repository.

## State of the code in November 2026

- About 92 m-files with about 14,400 lines (about 10,000 lines of code)
- Physical model (vocal folds, vocal tract, coupling, noise): about 3,000 lines of
  code in 51 files
- GUI and control (`vox.m`, `voxgui.m`, editors, batch and parameter modes): about
  5,900 lines of code in 21 files
- 84 global variables in 35 files; many `try` blocks without `catch`
- Several functions no longer exist in current MATLAB (`wavread`, `wavrecord`,
  `avifile`, `addframe`); since MATLAB R2025a figures follow the desktop theme,
  which mixes with the hard-coded colours of VOX
- Files are stored in Windows-1252 encoding

All known problems are listed as
[issues](https://github.com/musicacoustics/vox/issues).

## Modernisation in November 2026

Pull requests #20–#71 (without #61 and #63, which are still open), each tested against the previous state:

- **Encoding:** files converted to UTF-8.
- **Removed functions replaced:** `wavread`, `wavrecord`, `avifile`/`addframe` (now
  `audioread`, `audiorecorder`, `VideoWriter`), `figflag`, `findstr`, `specgram` and
  others. Missing functions added.
- **GUI and files:** errors in GUI callbacks and file dialogs fixed; VOX stays in its
  folder. Combi results are loaded under the name they were saved with.
- **Tube model:** the tube model of the vocal tract is stable: first as a fine
  staircase (#45), then with true conical segments (#65), checked against a
  frequency-domain reference (`conical-tubes.md`).
- **Combi** with the fold signal from a file works again (#59).
- **Graphics:** readable in the light and the dark figure theme.
- **Duration:** a default signal duration for each mode.
- **Workflow:** a hidden test suite (`tests/`) and rules for working on several
  machines.

Except for the tube model, the results did not change. The regression runs of
fold, tract and combi with stair segments are bit-identical with the previous
state.

## Removed files (#19, November 2026)

33 m-files that VOX never called were removed: nothing in VOX, in its windows
(`.fig` callbacks) or in the tests referred to them. Their last version is in
commit `e35c2d0` (for example `git show e35c2d0:VOX/matlab/preparation.m`).

| Files | What they were |
|---|---|
| `preparation.m`, `propagator.m`, `inputconv.m`, `middleconv.m`, `outputconv.m`, `inputend.m`, `middleend.m`, `closedend.m`, `openend.m`, `closedhole.m`, `openhole.m`, `integralsigma.m`, `intsigma1.m`, `intsigma2.m`, `k10.m`, `k11.m`, `k20.m`, `k21.m`, `cosaexp.m` | the former multiconvolution formulation of the tube model (unstable after about 15 ms); replaced by `coneprepare.m` and `conestep.m` in #64, described in `docs/conical-tubes.md` |
| `gui.m` | an old copy of `voxgui.m` (it defined the function `voxgui`) |
| `install.m` | wrote `voxpath.mat`, which VOX no longer uses (#22) |
| `tractinit.m` | an old copy of `datainit.m` with a syntax error |
| `waitbar_vox.m` | a copy of the MATLAB `waitbar` of 2000; VOX uses `voxwaitbar.m` |
| `d2m.m`, `par.m`, `theta.m` | a two-mass model (equations, parameters, step function) |
| `dvp.m` | coupled van der Pol oscillators |
| `pistonfilt.m`, `pistonfilttest.m` | experiments with a filter for the piston radiation |
| `soundspass.m` | a sine test signal (it used an undefined variable) |
| `load_listbox.m` | a GUIDE example for a file list |
| `voxtabelle.m` | a table of harmonic-to-noise ratios of test persons |
| `Nachhall.m` | empty |

The unused branch `datadisplay` of `vox.m` (no control called it) was removed as
well.

## December 2026

Pull requests #72–#110. All but the last four came into `main` together with #99.

| PR | Change |
|---|---|
| #72 | 33 unused files removed (see above) |
| #73 | everything that VOX writes goes into `out/` |
| #75 | control files (vibrato of pressure, tension and mouth opening), working parameter mode, batch mode without drift |
| #78 | less work per sample in the time loops, displays that draw only what is new; waterfall plot in Pa and dB SPL |
| #80 | Combi with stairs sets a sample frequency that fits the vowel |
| #83, #85 | tract editor: resonances, search for the strongest one, Helmholtz resonator |
| #90 | Swedish /y/ from published MRI and X-ray data |
| #91 | area function beside the waterfall plot; the window follows the vowel of the main window |
| #92 | arrow keys step through the vowels |
| #93, #94 | errors after closing the tract editor and a lost Break in Combi corrected |
| #96 | self-running show `voxdemo` |
| #98 | tubes: 50 ms and at most 10 cones by default |
| #102, #103 | tract editor: layout corrected; ranges beyond physiology, marked in red |
| #109 | physiological ranges of pressure and stress in the main window; flow into the lungs corrected |
| #110 | wide glottis: real instead of complex results |

Which results changed: [STATUS.md](STATUS.md).

Calculation times before and after #78 (R2026a; the old and the new version ran
at the same time only in the first line, so take the others as a rough guide):

| Calculation | Before | After |
|---|---|---|
| Fold Calc, 200 ms | 230 s | 36 s |
| Combi with stairs, 200 ms | 411 s | 86 s |
| Tract Calc with stairs, 20 ms | 21 s | 4 s |
| Fold Calc, 20 ms, with the display of the masses | 120 s | 11 s |

The code at the end of December 2026: 96 m-files with about 15,650 lines, 80
global variables in 33 files, 70 `try` blocks and 33 `catch`, 26 tests. Since
12 November (`e35c2d0`), 34 files with 2,100 lines were removed and 27 files
with 2,900 lines added; the others have become a little shorter.

## Plans

1. Clean up the MATLAB code (largely done for current releases; the structure is
   still open, #18), protected by the regression runs
2. Port VOX to Python (NumPy/SciPy with a compiled time-step core), using the same
   reference tests as acceptance criteria, with computation and GUI separated

## Contributors

- Malte Kob – author and maintainer
- Students who contributed functions in their theses: *to be added*
- Author of the Java port JVOX: *to be added*
