function R = voxrange(name)
%VOXRANGE  Physiological and extended range of a parameter (#100)
%   R = VOXRANGE(NAME) returns the limits of the parameter NAME in the unit
%   of its slider:
%      R.physio   [lower upper] limit of what a human voice organ can do
%      R.scale    [lower upper] limit of the slider: far beyond physiology,
%                 to show what the parameter does
%      R.unit     unit as text
%      R.below    what values below and above the physiological range mean
%      R.above
%      R.negative what negative values mean, '' for most parameters
%   Names: 'lips' (lip opening), 'area', 'length', 'volume' (Helmholtz
%   resonator of the mouth, see voxhelmholtz), 'pressure' (subglottal
%   pressure, negative for ingressive phonation), 'stress' (active stress of
%   the vocalis; #104).
%
%   Sources (details in docs/tract-resonances.md):
%      lip opening  0.1 cm^2: strongest lip rounding, l/A = 8/cm of Fant and
%                   Bavegard 1997 for lips of 1 cm; 30 cm^2: widest mouth of
%                   singers, 7 to 31 cm^2 in Titze, Worley and Story 2011
%      length       10 mm: lip section of Fant and Bavegard 1997; 5 mm for
%                   retracted and 25 mm for protruded lips are estimated
%      volume       vowels of VOX up to 62 cm^3; water held in the mouth
%                   71 +- 15 ml, Nascimento et al. 2012
%   Sources (details in docs/fold-ranges.md):
%      pressure     10 kPa: loudest high notes of tenors (Schutte); -10 kPa:
%                   strongest inspiration, median of men 112 cmH2O = 11 kPa
%                   (Huang et al. 2025), not a measurement of phonation
%      stress       largest active stress of the thyroarytenoid muscle,
%                   105 to 120 kPa in models of the larynx
%   This is the only place for these limits; add further parameters here.
%
%   See also voxtractvary, voxoutside.

switch name
    case {'lips', 'area'}
        R = range([0.1 30], [0.01 50], 'cm²', 'lips nearly closed', 'wider than any mouth');
    case 'length'
        R = range([5 25], [1 100], 'mm', 'shorter than lips', 'only with a tube at the lips');
    case 'volume'                          % no lower limit: the tongue can close up to the lips
        R = range([0.1 100], [0.1 1000], 'cm³', '', 'larger than any mouth');
    case 'pressure'
        R = range([-10000 10000], [-15000 15000], 'Pa', ...
            'more suction than the breathing muscles can produce', 'more than the loudest singers use');
        R.negative = 'ingressive';
    case 'stress'
        R = range([0 120], [0 1000], 'kPa', '', 'more than the vocalis muscle can produce');
    otherwise
        error('vox:range', 'voxrange: unknown parameter "%s"', name);
end
end

function R = range(physio, scale, unit, below, above)
R = struct('physio', physio, 'scale', scale, 'unit', unit, 'below', below, 'above', above, ...
    'negative', '');
end
