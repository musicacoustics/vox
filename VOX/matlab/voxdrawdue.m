function due = voxdrawdue(action)
%VOXDRAWDUE  Limit a display in the time loop to about 25 updates per second
%   DUE = VOXDRAWDUE(FORCE) is true if FORCE is true or if the pause since
%   the last VOXDRAWDUE('done') is over: 40 ms, or twice the time of the
%   last drawing if that is longer (at most 0.2 s), so that a slow display
%   leaves time for the calculation and Break still reacts at once.
%
%   VOXDRAWDUE('done')  after drawing: the pause starts
%   VOXDRAWDUE('reset') the next question is answered with true
%
%   The time is kept between the calls: Combi calls siggi anew for every
%   sample (#77).
%
%   See also siggi, combicalc, plotmass, voxwaitbar.

persistent tstart tlast wait   % start of the last drawing, its end, pause [s]
if ~ischar(action)
    due = action || isempty(tlast) || toc(tlast) >= wait;
    if due
        tstart = tic;
    end
elseif strcmp(action, 'done')
    wait  = min(0.2, max(0.04, 2*toc(tstart)));
    tlast = tic;
elseif strcmp(action, 'reset')
    tlast = [];
else
    error('voxdrawdue:action', 'Unknown action ''%s''.', action);
end
end
