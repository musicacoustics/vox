function out = voxhelmholtz(action, varargin)
%VOXHELMHOLTZ  Mouth cavity and lips as Helmholtz resonator (#84)
%   H = VOXHELMHOLTZ('fit', RADIUS, SPACING) takes the resonator from the
%   area function (cylinders from the glottis to the lips [m]):
%      H.back     last cylinder of the tract behind the mouth cavity
%      H.cavity   length of the cavity [m]
%      H.volume   volume of the cavity [m^3]
%      H.length   length of the lips [m] (neck of the resonator): the last 1 cm
%      H.area     equivalent vocal tract area at the lips [m^2]: a tube of
%                 this area and length has the acoustic mass of the lips
%   The cavity begins in front of the tongue constriction (smallest area
%   more than 3 cm above the glottis), where the area exceeds the geometric
%   mean of the constriction and the largest area in front of it.
%
%   F = VOXHELMHOLTZ('frequency', H, C, RADIMP) is the resonance frequency
%      F = C/(2*pi)*sqrt(A/(V*(l + D*r))),   r = sqrt(A/pi)
%   with the end correction D of the radiation model: 1 (RADIMP 1, low f) or
%   8/(3*pi) = 0.85 (RADIMP 2, piston in a wall).
%
%   H = VOXHELMHOLTZ('tune', H, F, C, RADIMP) changes the area of the neck so
%   that the resonance frequency is F.
%
%   RADIUS = VOXHELMHOLTZ('shape', H, RADIUS, SPACING) writes the resonator
%   into the area function: cavity and neck as cylinders with the same
%   volume and the same acoustic mass; the length of the tract stays.
%
%   See also voxtractvary, voxtracttransfer.

switch action
    case 'fit'
        [radius, spacing] = varargin{:};
        S     = pi*radius(:).^2;
        n     = numel(S);
        nneck = max(1, round(0.01/spacing));     % as the lip opening
        last  = n - nneck;                       % last cylinder of the cavity
        first = min(max(1, round(0.03/spacing)) + 1, last - 1);
        [Smin, k] = min(S(first:last-1));
        k     = k + first - 1;
        limit = sqrt(Smin*max(S(k:last)));
        front = k + find(S(k+1:last) >= limit, 1);
        out.back   = front - 1;
        out.cavity = (last - out.back)*spacing;
        out.volume = sum(S(front:last))*spacing;
        out.length = nneck*spacing;
        out.area   = nneck/sum(1./S(last+1:n));

    case 'frequency'
        [H, c, radimp] = varargin{:};
        out = c/(2*pi)*sqrt(H.area./(H.volume.*(H.length + endcorrection(radimp)*sqrt(H.area/pi))));

    case 'tune'
        [out, f, c, radimp] = varargin{:};
        K = out.volume*(2*pi*f/c)^2;             % A = K*(l + D*sqrt(A/pi))
        D = K*endcorrection(radimp)/sqrt(pi);
        out.area = ((D + sqrt(D^2 + 4*K*out.length))/2)^2;

    case 'shape'
        [H, out, spacing] = varargin{:};
        n     = numel(out);
        nneck = min(max(1, round(H.length/spacing)), n - H.back - 1);
        ncav  = n - H.back - nneck;
        out(H.back+1:n-nneck) = sqrt(H.volume/(ncav*spacing)/pi);
        out(n-nneck+1:n)      = sqrt(H.area*nneck*spacing/H.length/pi);
end
end

function D = endcorrection(radimp)
if radimp == 2, D = 8/(3*pi); else, D = 1; end
end
