function due = voxdrawdue(k, force)
%VOXDRAWDUE  Are the displays of the time loop drawn for sample K?
%   DUE = VOXDRAWDUE(K, FORCE) is true for every 5th sample, for the first
%   and the last one and if FORCE is true. The number of samples between two
%   pictures is constant, so the vibration runs evenly: 20 pictures per
%   period at 220 Hz and 22050 Hz sampling rate, 40 at 110 Hz. Pictures after
%   a constant time (as the progress bar has them) skip a changing number of
%   samples, up to a whole period (#77).
%
%   VOXDRAWDUE('last', N) before the time loop: N is the last sample
%
%   See also siggi, combicalc, noisesig, plotmass, voxsignals.

persistent last
if ischar(k)
    last = force;
    return
end
due = mod(k-1, 5) == 0 || isequal(k, last) || (nargin > 1 && force);
end
