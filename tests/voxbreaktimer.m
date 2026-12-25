function t = voxbreaktimer(action, report)
%VOXBREAKTIMER  Press Break as soon as a calculation of VOX is running
%   T = voxbreaktimer starts a timer that looks at the progress bar twice per
%   second and calls vox('break') once, after 0.25 % of the calculation (110
%   samples of 2 s; the windows are open then). (A fixed delay is lost when
%   the computer is busy: the calculation resets BRK at its start.) Delete T
%   after the calculation.
%
%   T = voxbreaktimer(ACTION, REPORT) calls vox(ACTION), e.g. 'quit', and
%   before that REPORT(LAG): LAG is the time [s] that the calculation let the
%   timer wait, i.e. that a click on Break would have waited.
%
%   See also voxtest_break, voxtest_waterfall, voxtest_signals.

if nargin < 1
    action = 'break';
end
if nargin < 2
    report = @(lag) [];
end
t = timer('StartDelay', 1, 'Period', 0.5, 'ExecutionMode', 'fixedSpacing', ...
    'TimerFcn', @stopit);
last = tic;
start(t);

    function stopit(t, ~)
        lag  = max(0, toc(last) - 0.5);
        last = tic;
        bar  = findobj(allchild(0), 'flat', 'Tag', 'TMWWaitbar');
        if isempty(bar)
            return
        end
        x = get(findobj(bar(1), 'Type', 'patch'), 'XData');
        if max(x(:)) > 0.25   % [%]
            stop(t);
            report(lag);
            vox(action);
        end
    end
end
