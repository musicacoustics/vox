# Subglottal pressure and active stress: ranges, ingressive flow (#104)

## Ranges in the main window

The sliders reach beyond what a human voice can do. Red bars below a slider
mark that part; there the label says "beyond physiology", and label and value
are red. The limits are in `voxrange.m`, the display in `voxrangemark.m`.

| Parameter | Physiological | Slider | Limit from |
|---|---|---|---|
| Subglottal pressure | -10000 to 10000 Pa | -15000 to 15000 Pa | see below |
| Active stress | 0 to 120 kPa | 0 to 1000 kPa | largest active stress of the thyroarytenoid muscle in models of the larynx: 105 kPa ([arXiv 2307.02463](https://arxiv.org/abs/2307.02463)), 120 kPa (Titze and Maxfield 2021) |

Orientation for the pressure: threshold of phonation about 200 Pa, speech 500
to 1000 Pa, shouting about 4000 Pa, singing 4000 to 7000 Pa.

- **Upper limit 10 kPa:** tenors on loud high notes reach 10 kPa or more
  (Schutte, cited in
  [Change in singing voice production, objectively measured](https://www.sciencedirect.com/science/article/abs/pii/S0892199703000092)).
- **Lower limit -10 kPa:** the strongest suction of the breathing muscles, not
  a measurement of phonation. The median of the maximal inspiratory pressure is
  112 cmH2O (11 kPa) for men and 83 cmH2O (8 kPa) for women
  ([Huang et al. 2025](https://doi.org/10.3390/muscles4040047)). We found no
  published limit for ingressive phonation; the threshold pressures were
  studied by [Fornhammar et al. 2022](https://doi.org/10.1016/j.jvoice.2020.07.023).

The physiological range is what is possible for the body, not what the model
turns into a voice: with the default folds, 10 kPa blows the glottis open
without vibration.

A number beyond the slider becomes the end of the slider; text or an empty
field restores the previous value. Control files and old results may have
values beyond the slider: they are used and shown, the slider stays at its
end. The arrows change the pressure by 10 Pa and the stress by 1 kPa.

## Negative pressure: flow into the lungs

A negative subglottal pressure draws air into the lungs (ingressive
phonation); the label says "ingressive".

`voxflow.m` had the wrong sign in this branch, and the root could become
complex. Now the flow is the mirror image of the flow out of the lungs: it
enters from the vocal tract, separates at the lower edge of the folds and
recovers pressure in the trachea. `press.m` uses the same picture: the
pressure of the trachea acts on the vocalis masses (exit), the Bernoulli
pressure on the mucosa masses (entrance). Results with flow out of the lungs
do not change.

**Limit of the model:** there is no regular ingressive voice yet. The suction
closes the glottis; with a wider rest position the folds stay open or flutter
irregularly (measurements in #108). The noise source produces no noise for
flow into the lungs.

## Wide glottis (#107)

With a rest width of about 250 µm or more, neighbouring masses are pushed
together and their tension becomes negative. `dampforc.m` took the root of it,
and all following samples were complex. Such a coupling is now not damped.
Results up to 175 µm did not change. For 300 µm (800 Pa, 40 kPa) the mean flow
rose from 56.2 to 57.6 cm³/s, the smallest flow from 13.9 to 35.9 cm³/s and the
fundamental frequency from 251 to 266 Hz.
