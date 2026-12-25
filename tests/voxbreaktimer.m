function t = voxbreaktimer
%VOXBREAKTIMER  Press Break as soon as a calculation of VOX is running
%   T = voxbreaktimer starts a timer that looks at the progress bar twice per
%   second and calls vox('break') once, after the bar has moved. (A fixed
%   delay is lost when the computer is busy: the calculation resets BRK at
%   its start.) Delete T after the calculation.
%
%   See also voxtest_waterfall, voxtest_signals.

t = timer('StartDelay', 1, 'Period', 0.5, 'ExecutionMode', 'fixedSpacing', ...
    'TimerFcn', @stopit);
start(t);
end

function stopit(t, ~)
bar = findobj(allchild(0), 'flat', 'Tag', 'TMWWaitbar');
if isempty(bar)
    return
end
x = get(findobj(bar(1), 'Type', 'patch'), 'XData');
if max(x(:)) > 0
    stop(t);
    vox('break');
end
end
