function due = voxdrawdue(action, force)
%VOXDRAWDUE  Is the mass display drawn for this sample?
%   DUE = VOXDRAWDUE(K, FORCE) is true for every 5th sample K, for the first
%   one, if FORCE is true and after VOXDRAWDUE('reset'). The number of
%   samples between two pictures is constant, so the vibration runs evenly:
%   20 pictures per period at 220 Hz and 22050 Hz sampling rate, 40 at
%   110 Hz. Pictures after a constant time (as the progress bar has them)
%   skip a changing number of samples, up to a whole period (#77).
%
%   VOXDRAWDUE('reset') the next question is answered with true
%
%   See also siggi, combicalc, plotmass.

persistent next   % draw the next sample in any case
if ischar(action)
    next = true;
else
    due  = force || isequal(next, true) || mod(action-1, 5) == 0;
    next = false;
end
end
