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
%   Names: 'lips' (lip opening), 'area', 'length', 'volume' (Helmholtz
%   resonator of the mouth, see voxhelmholtz).
%
%   Sources (details in docs/tract-resonances.md):
%      lip opening  0.1 cm^2: strongest lip rounding, l/A = 8/cm of Fant and
%                   Bavegard 1997 for lips of 1 cm; 30 cm^2: widest mouth of
%                   singers, 7 to 31 cm^2 in Titze, Worley and Story 2011
%      length       10 mm: lip section of Fant and Bavegard 1997; 5 mm for
%                   retracted and 25 mm for protruded lips are estimated
%      volume       vowels of VOX up to 62 cm^3; water held in the mouth
%                   71 +- 15 ml, Nascimento et al. 2012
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
    otherwise
        error('vox:range', 'voxrange: unknown parameter "%s"', name);
end
end

function R = range(physio, scale, unit, below, above)
R = struct('physio', physio, 'scale', scale, 'unit', unit, 'below', below, 'above', above);
end
